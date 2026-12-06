package com.github.h4ckuna_matata.artapp

import android.graphics.Bitmap
import android.graphics.Typeface
import android.opengl.GLES20.*
import android.opengl.GLSurfaceView
import android.opengl.Matrix
import android.view.Surface
import com.google.ar.core.Anchor
import com.google.ar.core.Frame
import com.google.ar.core.LightEstimate
import com.google.ar.core.Pose
import com.google.ar.core.Session
import com.google.ar.core.Trackable
import com.google.ar.core.TrackingFailureReason
import com.google.ar.core.TrackingState
import java.nio.ByteBuffer
import java.nio.ByteOrder
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10
import kotlin.math.abs

enum class WallPhase { SCANNING, AIMING, PLACED }

/**
 * What the screen centre is on while aiming: nothing, a found wall, the floor (first floor-line mark next),
 * or the floor with the first mark set (second mark next).
 */
enum class WallAim { NONE, WALL, FLOOR, LINE }

// >------------------------------------------------------------------- Constants
private const val SCAN_MS = 1500L
private const val SCAN_MAX_MS = 6000L // without a floor by then, aim anyway
private const val RIPPLE_MS = 900f
private const val GUIDE_MS = 1300f
private const val HANG_M = 1.45f // centre of the artwork above the floor, gallery standard
private const val SNAP_M = 0.05f // closer than this to 145 cm snaps to it
private const val ART_LIFT = 0.012f // the artwork stands 1.2 cm off the wall, like a real stretcher
private const val SHADOW_LIFT = 0.001f
private const val SHADOW_DROP = 0.015f
private const val GRAB_MARGIN = 0.05f
private const val PREVIEW_ALPHA = 0.6f
private const val MIN_LINE_M = 0.8f // a few cm off on each mark turns a shorter line's wall visibly
private const val MAX_ALONG_VIEW = 0.64f // cos 50°: a floor line closer than that to the view direction points at the wall
private const val GUIDE_HALF_M = 1.2f
private const val DEBUG_MS = 250L

/**
 * Draws the camera, finds walls and hangs the artwork on them. Runs on the GL thread.
 * While aiming, the wall is marked by two taps on the line where it meets the floor. Only while no floor
 * is seen, the artwork follows the screen centre over an ARCore wall plane instead; a tap hangs it there.
 * In: the ARCore session (set once it exists), the framed artwork, its size in metres and label, taps and drags.
 * Out: phase and aim changes, "no wall here", tracking problems and snapshots through [listener], on the GL thread.
 */
class WallRenderer(private val listener: Listener, private val typeface: Typeface) : GLSurfaceView.Renderer {
    interface Listener {
        fun onPhase(phase: WallPhase)
        fun onDebug(text: String)
        fun onAim(aim: WallAim)
        fun onNoWall()
        fun onTracking(problem: TrackingFailureReason?)
        fun onShot(bitmap: Bitmap)
    }

    private class Hung(val anchor: Anchor, val follow: Trackable?)

    private lateinit var background: BackgroundQuad
    private lateinit var art: ArtQuad
    private lateinit var shadow: ArtQuad
    private lateinit var overlay: WallOverlay
    private var pendingArt: Bitmap? = null
    private var sizeM = floatArrayOf(0f, 0f)
    private var sizeLabel = ""
    private var viewW = 0
    private var viewH = 0
    private var geometryChanged = true

    /** Set from the UI thread once the camera permission and ARCore are ready. */
    @Volatile var session: Session? = null
    private var boundSession: Session? = null

    private val finder = WallFinder()
    private val wallSeen = Debounce()
    private var phase = WallPhase.SCANNING
    private var aimState = WallAim.NONE
    private var frame: Frame? = null
    private var trackingSince = 0L
    private var problem: TrackingFailureReason? = null
    private var aim: WallHit? = null // the wall under the screen centre, smoothed, or the one the floor marks give
    private var floorAt: FloatArray? = null // where the screen centre meets the floor
    private var lineStart: FloatArray? = null // the first floor-line mark
    private var hung: Hung? = null
    private var dragPose: Pose? = null // the artwork while a finger moves it
    private var grabOffset: FloatArray? = null
    private var lastArt: Pose? = null // shown while the anchor is not tracking
    private var hungAt = 0L
    private var guideAt = 0L
    private var rippleAt: WallHit? = null
    private var shotRequested = false
    private var hungSource: WallSource? = null
    private var debugAt = 0L

    private var hasView = false
    private val proj = FloatArray(16)
    private val view = FloatArray(16)
    private val viewProj = FloatArray(16)
    private val mvp = FloatArray(16)
    private var eye = FloatArray(3)

    /** New framed artwork texture, its outer size in metres and its size label. Call from the GL thread (queueEvent). */
    fun setArtwork(bitmap: Bitmap, widthM: Float, heightM: Float, label: String) {
        pendingArt = bitmap
        sizeM = floatArrayOf(widthM, heightM)
        sizeLabel = label
    }

    fun requestShot() { shotRequested = true }

    override fun onSurfaceCreated(gl: GL10?, config: EGLConfig?) {
        glClearColor(0f, 0f, 0f, 1f)
        background = BackgroundQuad()
        art = ArtQuad()
        shadow = ArtQuad().apply { setBitmap(shadowBitmap()) }
        overlay = WallOverlay(typeface)
        boundSession = null
    }

    override fun onSurfaceChanged(gl: GL10?, width: Int, height: Int) {
        viewW = width
        viewH = height
        glViewport(0, 0, width, height)
        geometryChanged = true
    }

    override fun onDrawFrame(gl: GL10?) {
        glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT)
        pendingArt?.let { art.setBitmap(it); pendingArt = null }
        val session = session ?: return
        if (boundSession !== session) {
            session.setCameraTextureName(background.textureId)
            boundSession = session
        }
        if (geometryChanged) {
            session.setDisplayGeometry(Surface.ROTATION_0, viewW, viewH)
            geometryChanged = false
        }
        val frame = runCatching { session.update() }.getOrNull() ?: return
        this.frame = frame
        background.draw(frame)
        val tracking = track(session, frame)
        // While tracking is lost the last view is kept, so the artwork stays put on screen instead of drifting.
        if (!hasView) return
        if (tracking) drawHints(frame)
        drawArtwork(frame)
        reportDebug()
        if (shotRequested) {
            shotRequested = false
            listener.onShot(readPixels())
        }
    }

    // Updates camera matrices and the wall finder; reports why tracking is lost. Returns true while tracking.
    private fun track(session: Session, frame: Frame): Boolean {
        val camera = frame.camera
        val tracking = camera.trackingState == TrackingState.TRACKING
        val reason = if (tracking) null else camera.trackingFailureReason.takeIf { it != TrackingFailureReason.NONE }
        if (reason != problem) {
            problem = reason
            listener.onTracking(reason)
        }
        if (!tracking) {
            trackingSince = 0L
            return false
        }
        camera.getProjectionMatrix(proj, 0, 0.05f, 50f)
        camera.getViewMatrix(view, 0)
        Matrix.multiplyMM(viewProj, 0, proj, 0, view, 0)
        eye = camera.pose.translation
        hasView = true
        val now = System.currentTimeMillis()
        finder.update(session, frame)
        if (trackingSince == 0L) trackingSince = now
        // The floor gives the hanging height and the floor line for plain walls, so scanning waits for it a while.
        val scanned = now - trackingSince > if (finder.floorSeen) SCAN_MS else SCAN_MAX_MS
        if (phase == WallPhase.SCANNING && scanned) setPhase(WallPhase.AIMING)
        return true
    }

    private fun drawHints(frame: Frame) {
        when (phase) {
            WallPhase.SCANNING -> frame.acquirePointCloud().use { overlay.sparks(viewProj, it) }
            WallPhase.AIMING -> {
                followAim(frame)
                drawAim(frame)
            }
            WallPhase.PLACED -> {}
        }
    }

    // What the screen centre is on. With a seen floor, only the floor line: it hangs straighter than ARCore's wall planes.
    // Without one, a vertical plane under the centre.
    private fun followAim(frame: Frame) {
        val ray = ray(viewW / 2f, viewH / 2f)
        floorAt = finder.floorPoint(ray)
        lineStart?.let { start ->
            aim = floorAt?.let { lineWall(start, it) }
            return setAim(WallAim.LINE)
        }
        if (finder.floorSeen) {
            aim = null
            return setAim(if (floorAt != null) WallAim.FLOOR else WallAim.NONE)
        }
        val hit = finder.find(frame, viewW / 2f, viewH / 2f)
        if (!wallSeen.update(hit != null)) {
            aim = null
            return setAim(if (floorAt != null) WallAim.FLOOR else WallAim.NONE)
        }
        // A frame or two without the plane (its edge flickers) keeps the last wall under the centre.
        val wall = hit ?: aim ?: return
        val t = rayPlane(ray, wall.point, wall.normal) ?: return
        aim = WallHit(ray.at(t), wall.normal, wall.follow, wall.source)
        setAim(WallAim.WALL)
    }

    // The wall standing on the floor line a-b, facing the phone; the artwork hangs over the middle, 145 cm up.
    // Null while the line is too short, or runs away from the phone: that is a line towards the wall, not along it.
    private fun lineWall(a: FloatArray, b: FloatArray): WallHit? {
        val d = sub(b, a)
        if (dot(d, d) < MIN_LINE_M * MIN_LINE_M) return null
        val mid = scale(add(a, b), 0.5f)
        val view = flat(sub(mid, eye)) ?: return null
        if (abs(dot(normalize(d), view)) > MAX_ALONG_VIEW) return null
        val n = flat(cross(UP, d)) ?: return null
        val facing = if (dot(n, sub(eye, mid)) < 0) scale(n, -1f) else n
        return WallHit(floatArrayOf(mid[0], finder.floorY + HANG_M, mid[2]), facing, finder.floor, WallSource.FLOOR)
    }

    private fun drawAim(frame: Frame) {
        val a = aim
        val start = lineStart
        val floor = floorAt
        if (start != null) {
            overlay.ringOnFloor(viewProj, start, 1f)
            if (a == null) sideGuide(start)
            if (floor != null) {
                overlay.lineOnFloor(viewProj, start, floor, if (a == null) 0.55f else 1f)
                overlay.ringOnFloor(viewProj, floor, 1f)
            }
            if (a == null) return
            drawPreview(frame, a)
            overlay.guide(viewProj, floatArrayOf(a.point[0], finder.floorY, a.point[2]), a.point, a.normal, 1f)
            return
        }
        when {
            a != null -> {
                overlay.gridOnWall(viewProj, a.point, a.normal)
                drawPreview(frame, a)
            }
            floor != null -> overlay.ringOnFloor(viewProj, floor, 1f)
            else -> overlay.reticleOnScreen(viewW, viewH)
        }
    }

    // Faint line through the first mark, across the view: where the second mark should go.
    private fun sideGuide(start: FloatArray) {
        val view = flat(sub(start, eye)) ?: return
        val side = scale(cross(UP, view), GUIDE_HALF_M)
        overlay.lineOnFloor(viewProj, sub(start, side), add(start, side), 0.45f)
    }

    // The artwork, see-through, where it would hang, with its size under it.
    private fun drawPreview(frame: Frame, a: WallHit) {
        val center = wallPose(a.point, a.normal)
        Matrix.multiplyMM(mvp, 0, viewProj, 0, wallMatrix(center, sizeM[0], sizeM[1], ART_LIFT, eye), 0)
        art.draw(mvp, PREVIEW_ALPHA, lightOf(frame.lightEstimate))
        overlay.sizeLabel(viewProj, add(a.point, scale(UP, -(sizeM[1] / 2 + 0.05f))), a.normal, sizeLabel)
    }

    private fun drawArtwork(frame: Frame) {
        val center = artPose() ?: return
        val now = System.currentTimeMillis()
        rippleAt?.let { r ->
            val t = (now - hungAt) / RIPPLE_MS
            if (t < 1) overlay.rippleOnWall(viewProj, r.point, r.normal, t) else rippleAt = null
        }
        val model = wallMatrix(center, sizeM[0] / SHADOW_CORE, sizeM[1] / SHADOW_CORE, SHADOW_LIFT, eye, SHADOW_DROP)
        Matrix.multiplyMM(mvp, 0, viewProj, 0, model, 0)
        shadow.draw(mvp, 1f, floatArrayOf(1f, 1f, 1f))
        Matrix.multiplyMM(mvp, 0, viewProj, 0, wallMatrix(center, sizeM[0], sizeM[1], ART_LIFT, eye), 0)
        art.draw(mvp, 1f, lightOf(frame.lightEstimate))
        drawGuide(center, if (dragPose != null) 0.5f else (now - guideAt) / GUIDE_MS)
    }

    // The 145 cm measure, only when the artwork sits at 145 cm over a really seen floor.
    private fun drawGuide(center: Pose, t: Float) {
        if (t >= 1 || !finder.floorSeen || abs(center.ty() - (finder.floorY + HANG_M)) > 0.01f) return
        val alpha = when {
            t < 0.2f -> t / 0.2f
            t > 0.75f -> (1 - t) / 0.25f
            else -> 1f
        }
        val n = flat(center.yAxis) ?: return
        val side = scale(cross(UP, n), -(sizeM[0] / 2 + 0.06f))
        val top = add(center.translation, side)
        val bottom = floatArrayOf(top[0], finder.floorY, top[2])
        overlay.guide(viewProj, bottom, top, n, alpha)
    }

    private fun artPose(): Pose? {
        val anchor = hung?.anchor ?: return null
        val at = dragPose ?: anchor.pose.takeIf { anchor.trackingState == TrackingState.TRACKING } ?: return lastArt
        val n = flat(at.yAxis) ?: return lastArt
        return wallPose(at.translation, n).also { lastArt = it }
    }

    // Near 145 cm over a really seen floor, the height snaps to it.
    private fun snapHeight(p: FloatArray): FloatArray {
        val target = finder.floorY + HANG_M
        if (!finder.floorSeen || abs(p[1] - target) > SNAP_M) return p
        return floatArrayOf(p[0], target, p[2])
    }

    /** Tap: while aiming hangs the artwork where it is shown; once hung, rehangs it on the wall under the finger. */
    fun onTap(x: Float, y: Float) {
        when (phase) {
            WallPhase.SCANNING -> {}
            WallPhase.AIMING -> aimTap()
            WallPhase.PLACED -> {
                if (onArtwork(x, y) != null) return
                val frame = frame ?: return
                hang(finder.find(frame, x, y) ?: return listener.onNoWall())
            }
        }
    }

    // Hangs on the wall or the marked floor line; on the floor, sets the first mark; else shakes the hint.
    private fun aimTap() {
        val a = aim
        val floor = floorAt
        when {
            a != null -> hang(a)
            lineStart == null && floor != null -> lineStart = floor
            else -> listener.onNoWall()
        }
    }

    /** Drops the first floor-line mark, back to aiming. */
    fun undoMark() {
        lineStart = null
        aim = null
    }

    /** Takes the artwork off the wall and goes back to aiming. */
    fun rehang() {
        if (phase != WallPhase.PLACED) return
        hung?.anchor?.detach()
        hung = null
        lastArt = null
        dragPose = null
        grabOffset = null
        rippleAt = null
        wallSeen.reset()
        setPhase(WallPhase.AIMING)
    }

    private fun hang(hit: WallHit) {
        val session = session ?: return
        val pose = wallPose(snapHeight(hit.point), hit.normal)
        hung?.anchor?.detach()
        // Anchoring to the plane lets ARCore carry the artwork along as it refines the room.
        val anchor = runCatching { hit.follow?.createAnchor(pose) }.getOrNull() ?: session.createAnchor(pose)
        hung = Hung(anchor, hit.follow)
        hungAt = System.currentTimeMillis()
        guideAt = hungAt
        rippleAt = WallHit(pose.translation, hit.normal, hit.follow, hit.source)
        hungSource = hit.source
        aim = null
        lineStart = null
        setPhase(WallPhase.PLACED)
    }

    /** Finger down: starts a drag if it landed on the hung artwork. */
    fun onDragStart(x: Float, y: Float) {
        val center = artPose() ?: return
        val p = onArtwork(x, y) ?: return
        grabOffset = sub(center.translation, p)
        dragPose = center
    }

    /** Finger moves: slides the artwork over its wall, any direction. */
    fun onDragMove(x: Float, y: Float) {
        val offset = grabOffset ?: return
        val drag = dragPose ?: return
        val n = flat(drag.yAxis) ?: return
        val t = rayPlane(ray(x, y), drag.translation, n) ?: return
        dragPose = wallPose(snapHeight(add(ray(x, y).at(t), offset)), n)
    }

    /** Finger up: anchors the artwork at its new place. */
    fun onDragEnd() {
        val pose = dragPose ?: return
        val session = session ?: return
        grabOffset = null
        dragPose = null
        guideAt = System.currentTimeMillis()
        val old = hung ?: return
        old.anchor.detach()
        val anchor = runCatching { old.follow?.createAnchor(pose) }.getOrNull() ?: session.createAnchor(pose)
        hung = Hung(anchor, old.follow)
    }

    // Where the finger's ray meets the artwork's wall, if that point is on the artwork (in wall axes).
    private fun onArtwork(x: Float, y: Float): FloatArray? {
        val center = artPose() ?: return null
        val n = flat(center.yAxis) ?: return null
        val c = center.translation
        val ray = ray(x, y)
        val p = ray.at(rayPlane(ray, c, n) ?: return null)
        val d = sub(p, c)
        val inside = abs(dot(d, cross(UP, n))) < sizeM[0] / 2 + GRAB_MARGIN && abs(d[1]) < sizeM[1] / 2 + GRAB_MARGIN
        return if (inside) p else null
    }

    private fun ray(x: Float, y: Float) = screenRay(x, y, viewW, viewH, viewProj)

    private fun setPhase(next: WallPhase) {
        if (phase == next) return
        phase = next
        listener.onPhase(next)
    }

    private fun setAim(next: WallAim) {
        if (aimState == next) return
        aimState = next
        listener.onAim(next)
    }

    private fun reportDebug() {
        val now = System.currentTimeMillis()
        if (now - debugAt < DEBUG_MS) return
        debugAt = now
        val wall = when (phase) {
            WallPhase.SCANNING -> "skanuję"
            WallPhase.AIMING -> aim?.let { a -> "ściana ${sourceText(a.source)} · ${distance(a.point)}" }
                ?: if (lineStart != null) "zaznaczam linię podłogi" else "brak ściany"
            WallPhase.PLACED -> "powieszone ${hungSource?.let(::sourceText) ?: ""} · ${artPose()?.let { distance(it.translation) } ?: "-"}"
        }
        val floor = if (finder.floorSeen) "widoczna, telefon %.2f m nad nią".format(eye[1] - finder.floorY) else "szacowana"
        listener.onDebug("$wall\npodłoga $floor")
    }

    private fun sourceText(source: WallSource) = when (source) {
        WallSource.PLANE -> "z płaszczyzny"
        WallSource.FLOOR -> "z linii podłogi"
    }

    // Metres from the phone, to check the scale against a tape measure.
    private fun distance(p: FloatArray) = sub(p, eye).let { "%.2f m".format(kotlin.math.sqrt(dot(it, it))) }

    private fun readPixels(): Bitmap {
        val buffer = ByteBuffer.allocateDirect(viewW * viewH * 4).order(ByteOrder.nativeOrder())
        glReadPixels(0, 0, viewW, viewH, GL_RGBA, GL_UNSIGNED_BYTE, buffer)
        val raw = Bitmap.createBitmap(viewW, viewH, Bitmap.Config.ARGB_8888).apply { copyPixelsFromBuffer(buffer) }
        val flip = android.graphics.Matrix().apply { preScale(1f, -1f) }
        return Bitmap.createBitmap(raw, 0, 0, viewW, viewH, flip, false)
    }
}

// Mostly unlit so the artwork keeps its true colours, with a little of the room's light and tint.
private fun lightOf(estimate: LightEstimate): FloatArray {
    if (estimate.state != LightEstimate.State.VALID) return floatArrayOf(1f, 1f, 1f)
    val c = FloatArray(4)
    estimate.getColorCorrection(c, 0)
    return FloatArray(3) { (0.65f + 0.35f * c[it] * c[3] / 0.466f).coerceIn(0.6f, 1.15f) }
}
