package com.github.h4ckuna_matata.artapp

import android.Manifest
import android.animation.ObjectAnimator
import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Typeface
import android.opengl.GLSurfaceView
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.GestureDetector
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import android.widget.TextView
import android.widget.Toast
import androidx.core.content.FileProvider
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Session
import com.google.ar.core.TrackingFailureReason
import com.google.ar.core.exceptions.CameraNotAvailableException
import com.google.ar.core.exceptions.UnavailableException
import java.io.File

/**
 * Full-screen AR view: hangs one artwork at its true size on the user's wall.
 * In (intent extras): image file path, width and height in cm, title. Out: nothing; closes back to Flutter.
 */
class WallArActivity : Activity(), WallRenderer.Listener {
    companion object {
        const val EXTRA_PATH = "path"
        const val EXTRA_WIDTH_CM = "widthCm"
        const val EXTRA_HEIGHT_CM = "heightCm"
        const val EXTRA_TITLE = "title"
        private const val CALM_MS = 3000L
        private const val FADE_MS = 400L
    }

    private lateinit var surface: GLSurfaceView
    private lateinit var close: View
    private lateinit var hint: TextView
    private lateinit var controls: View
    private lateinit var framePill: TextView
    private lateinit var undo: View
    private lateinit var flash: View
    private lateinit var debugText: TextView
    private lateinit var mono: Typeface
    private lateinit var renderer: WallRenderer

    private val handler = Handler(Looper.getMainLooper())
    private val calm = Runnable { showChrome(false) }
    private var problem: TrackingFailureReason? = null
    private var session: Session? = null
    private var installRequested = false
    private var phase = WallPhase.SCANNING
    private var aim = WallAim.NONE
    private var frame = WallFrame.NONE
    private lateinit var artwork: Bitmap
    private var widthCm = 0f
    private var heightCm = 0f

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_wall_ar)
        surface = findViewById(R.id.surface)
        close = findViewById(R.id.close)
        hint = findViewById(R.id.hint)
        controls = findViewById(R.id.controls)
        framePill = findViewById(R.id.frame_pill)
        undo = findViewById(R.id.undo)
        flash = findViewById(R.id.flash)
        debugText = findViewById(R.id.debug)
        // Reuse the font Flutter already ships inside the APK.
        mono = runCatching { Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/IBMPlexMono-Regular.ttf") }
            .getOrDefault(Typeface.MONOSPACE)
        for (id in listOf(R.id.hint, R.id.frame_pill, R.id.debug, R.id.undo, R.id.rehang)) {
            findViewById<TextView>(id).typeface = mono
        }
        renderer = WallRenderer(this, mono)
        if (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0) {
            renderer.debug = true
            debugText.visibility = View.VISIBLE
        }

        artwork = decodeArtwork(intent.getStringExtra(EXTRA_PATH) ?: return finish())
        val size = fitToImage(intent.getFloatExtra(EXTRA_WIDTH_CM, 0f), intent.getFloatExtra(EXTRA_HEIGHT_CM, 0f), artwork)
        widthCm = size[0]
        heightCm = size[1]

        surface.preserveEGLContextOnPause = true
        surface.setEGLContextClientVersion(3) // ES 3 guarantees mipmaps on non-power-of-two textures
        surface.setEGLConfigChooser(8, 8, 8, 8, 16, 0)
        surface.setRenderer(renderer)
        surface.renderMode = GLSurfaceView.RENDERMODE_CONTINUOUSLY
        listenToGestures()

        close.setOnClickListener { finish() }
        findViewById<View>(R.id.shutter).setOnClickListener { shoot() }
        framePill.setOnClickListener { nextFrame() }
        undo.setOnClickListener { surface.queueEvent { renderer.undoMark() } }
        findViewById<View>(R.id.rehang).setOnClickListener { surface.queueEvent { renderer.rehang() } }
        updateFramePill()
        pushArtwork()
        showPhase(WallPhase.SCANNING)
    }

    override fun onResume() {
        super.onResume()
        if (isFinishing) return
        if (session == null && !startSession()) return
        try {
            session?.resume()
        } catch (e: CameraNotAvailableException) {
            return fail("Kamera jest teraz zajęta")
        }
        surface.onResume()
    }

    override fun onPause() {
        super.onPause()
        surface.onPause()
        session?.pause()
    }

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacksAndMessages(null)
        session?.close()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, results)
        if (results.firstOrNull() != PackageManager.PERMISSION_GRANTED) fail("Bez dostępu do kamery nie pokażemy pracy na ścianie")
    }

    // Returns false while waiting for the camera permission or the ARCore install.
    private fun startSession(): Boolean {
        if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.CAMERA), 1)
            return false
        }
        return try {
            if (ArCoreApk.getInstance().requestInstall(this, !installRequested) == ArCoreApk.InstallStatus.INSTALL_REQUESTED) {
                installRequested = true
                return false
            }
            val s = Session(this)
            s.configure(Config(s).apply {
                // Floor too: it gives the hanging height and the base line for plain walls.
                planeFindingMode = Config.PlaneFindingMode.HORIZONTAL_AND_VERTICAL
                lightEstimationMode = Config.LightEstimationMode.AMBIENT_INTENSITY
                focusMode = Config.FocusMode.AUTO
                updateMode = Config.UpdateMode.LATEST_CAMERA_IMAGE
            })
            session = s
            renderer.session = s
            true
        } catch (e: UnavailableException) {
            fail("Ten telefon nie obsługuje AR")
            false
        }
    }

    private fun fail(message: String) {
        Toast.makeText(this, message, Toast.LENGTH_LONG).show()
        finish()
    }

    private fun listenToGestures() {
        val detector = GestureDetector(this, object : GestureDetector.SimpleOnGestureListener() {
            override fun onDown(e: MotionEvent): Boolean {
                val x = e.x
                val y = e.y
                surface.queueEvent { renderer.onDragStart(x, y) }
                return true
            }

            override fun onSingleTapUp(e: MotionEvent): Boolean {
                val x = e.x
                val y = e.y
                surface.queueEvent { renderer.onTap(x, y) }
                return true
            }

            override fun onScroll(e1: MotionEvent?, e2: MotionEvent, dx: Float, dy: Float): Boolean {
                val x = e2.x
                val y = e2.y
                surface.queueEvent { renderer.onDragMove(x, y) }
                return true
            }
        })
        surface.setOnTouchListener { _, e ->
            detector.onTouchEvent(e)
            if (e.actionMasked == MotionEvent.ACTION_UP || e.actionMasked == MotionEvent.ACTION_CANCEL) {
                surface.queueEvent { renderer.onDragEnd() }
            }
            wake()
            true
        }
    }

    override fun onPhase(phase: WallPhase) = runOnUiThread { showPhase(phase) }

    override fun onNoWall() = runOnUiThread { shake(hint) }

    override fun onDebug(text: String) = runOnUiThread { debugText.text = text }

    override fun onAim(aim: WallAim) = runOnUiThread {
        // The first floor mark was just set: a light tick, like the confirm on hanging.
        if (aim == WallAim.LINE && this.aim != WallAim.LINE) surface.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
        this.aim = aim
        undo.visibility = if (aim == WallAim.LINE && phase == WallPhase.AIMING) View.VISIBLE else View.GONE
        showHint()
    }

    override fun onTracking(problem: TrackingFailureReason?) = runOnUiThread {
        this.problem = problem
        showHint()
    }

    private fun showPhase(next: WallPhase) {
        val placedNow = next == WallPhase.PLACED && phase != WallPhase.PLACED
        val leftPlaced = next != WallPhase.PLACED && phase == WallPhase.PLACED
        phase = next
        showHint()
        undo.visibility = View.GONE
        if (leftPlaced) {
            handler.removeCallbacks(calm)
            controls.visibility = View.INVISIBLE
            close.animate().cancel()
            close.visibility = View.VISIBLE
            close.alpha = 1f
        }
        if (placedNow) {
            surface.performHapticFeedback(
                if (Build.VERSION.SDK_INT >= 30) HapticFeedbackConstants.CONFIRM else HapticFeedbackConstants.VIRTUAL_KEY,
            )
            controls.visibility = View.VISIBLE
            controls.alpha = 0f
            wake()
        }
    }

    // One sentence at a time: a tracking problem first, then the step we are in.
    private fun showHint() {
        val text = problemText(problem) ?: when (phase) {
            WallPhase.SCANNING -> "Powoli przesuń telefon w bok, pokazując podłogę i ścianę"
            WallPhase.AIMING -> when (aim) {
                WallAim.NONE -> "Celuj w podłogę tuż przy ścianie"
                WallAim.WALL -> "Stuknij, aby powiesić. Potem możesz przesunąć palcem"
                WallAim.FLOOR -> "Ustaw kółko tam, gdzie ściana styka się z podłogą, i stuknij · 1 z 2"
                WallAim.LINE -> "Obróć telefon w bok i przesuń kółko po linii wzdłuż ściany, min. 80 cm. Stuknij · 2 z 2"
            }
            WallPhase.PLACED -> null
        }
        hint.visibility = if (text != null) View.VISIBLE else View.GONE
        hint.text = text
    }

    private fun problemText(reason: TrackingFailureReason?) = when (reason) {
        TrackingFailureReason.INSUFFICIENT_LIGHT -> "Za ciemno. Zapal światło"
        TrackingFailureReason.EXCESSIVE_MOTION -> "Wolniej. Ruszaj telefonem spokojnie"
        TrackingFailureReason.INSUFFICIENT_FEATURES -> "Za mało szczegółów. Pokaż też podłogę albo meble"
        TrackingFailureReason.CAMERA_UNAVAILABLE -> "Kamera jest teraz zajęta"
        TrackingFailureReason.BAD_STATE -> "Coś poszło nie tak. Zamknij i otwórz ponownie"
        else -> null
    }

    private fun shake(v: View) {
        ObjectAnimator.ofFloat(v, View.TRANSLATION_X, 0f, -12f, 12f, -6f, 0f).setDuration(320).start()
    }

    // Any touch brings the controls back; after 3 s without one only the artwork stays.
    private fun wake() {
        if (phase != WallPhase.PLACED) return
        handler.removeCallbacks(calm)
        showChrome(true)
        handler.postDelayed(calm, CALM_MS)
    }

    private fun showChrome(visible: Boolean) {
        val alpha = if (visible) 1f else 0f
        for (v in listOf(close, controls)) {
            if (visible) v.visibility = View.VISIBLE
            v.animate().alpha(alpha).setDuration(FADE_MS).withEndAction {
                if (!visible) v.visibility = View.INVISIBLE
            }
        }
    }

    private fun nextFrame() {
        frame = WallFrame.entries[(frame.ordinal + 1) % WallFrame.entries.size]
        updateFramePill()
        pushArtwork()
        wake()
    }

    private fun updateFramePill() {
        framePill.text = "rama · ${frame.label}"
    }

    private fun pushArtwork() {
        val framed = framedArtwork(artwork, widthCm, heightCm, frame)
        val widthM = (widthCm + 2 * frame.padCm) / 100f
        val heightM = (heightCm + 2 * frame.padCm) / 100f
        val label = "${cm(widthCm)} × ${cm(heightCm)} cm"
        surface.queueEvent { renderer.setArtwork(framed, widthM, heightM, label) }
    }

    private fun cm(value: Float): String {
        val rounded = Math.round(value * 10) / 10f
        return if (rounded % 1f == 0f) rounded.toInt().toString() else rounded.toString().replace('.', ',')
    }

    private fun shoot() {
        surface.queueEvent { renderer.requestShot() }
        flash.visibility = View.VISIBLE
        flash.alpha = 1f
        flash.animate().alpha(0f).setDuration(340).withEndAction { flash.visibility = View.GONE }
    }

    // Called on the GL thread with the camera image and artwork only; the controls are separate views.
    override fun onShot(bitmap: Bitmap) {
        Thread {
            val dir = File(cacheDir, "wall_shots").apply { mkdirs() }
            val file = File(dir, "na-scianie.jpg")
            file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 92, it) }
            runOnUiThread { share(file) }
        }.start()
    }

    private fun share(file: File) {
        val uri = FileProvider.getUriForFile(this, "$packageName.wallshots", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = "image/jpeg"
            putExtra(Intent.EXTRA_STREAM, uri)
            putExtra(Intent.EXTRA_TEXT, intent.getStringExtra(EXTRA_TITLE) ?: "")
            clipData = ClipData.newRawUri("", uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(Intent.createChooser(send, null))
    }
}
