package com.github.h4ckuna_matata.artapp

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.Shader
import android.graphics.Typeface
import android.opengl.GLES20.*
import android.opengl.Matrix
import com.google.ar.core.PointCloud

// >------------------------------------------------------------------- Constants
private const val RETICLE_SCREEN = 0.12f // of the screen width
private const val GRID_M = 1.6f
private const val RIPPLE_M = 2.4f
private const val LINE_M = 0.006f
private const val FLOOR_RING_M = 0.22f
private const val FLOOR_LINE_M = 0.03f
private const val FLOOR_LIFT = 0.003f
private val WHITE = floatArrayOf(1f, 1f, 1f)
private val X_AXIS = floatArrayOf(1f, 0f, 0f)
private val Z_AXIS = floatArrayOf(0f, 0f, 1f)

/**
 * Hints drawn into the camera view: reticle, floor marks, faint dot grid, ripple, the 145 cm guide, the size label
 * and the scan sparks. Create and call on the GL thread.
 * In: the view-projection matrix and world positions. Out: draws only.
 */
class WallOverlay(private val typeface: Typeface) {
    private val ringDashed = ArtQuad().apply { setBitmap(dashedRing()) }
    private val ripple = ArtQuad().apply { setBitmap(thinRing()) }
    private val grid = ArtQuad().apply { setBitmap(dotGrid()) }
    private val line = ArtQuad().apply { setBitmap(bar()) }
    private val floorRing = ArtQuad().apply { setBitmap(outlinedRing()) }
    private val floorLine = ArtQuad().apply { setBitmap(outlinedBar()) }
    private val label = ArtQuad().apply { setBitmap(text("145 cm", typeface)) }
    private val points = Sparks()
    private var size: ArtQuad? = null
    private var sizeText = ""
    private val mvp = FloatArray(16)

    /** Reticle with no wall behind it: a dashed ring flat on the screen centre. */
    fun reticleOnScreen(w: Int, h: Int) {
        val m = screenMatrix(w / 2f, h / 2f, RETICLE_SCREEN * w, w, h)
        noDepth { ringDashed.draw(m, 0.55f, WHITE) }
    }

    /** Very faint dot grid around [point]; shows the wall is known before anything hangs. */
    fun gridOnWall(viewProj: FloatArray, point: FloatArray, normal: FloatArray) =
        onWall(grid, viewProj, point, normal, GRID_M, GRID_M, 0.001f, 0.5f)

    /** Ring spreading over the wall from the tap; [t] runs 0..1 over 0.9 s. */
    fun rippleOnWall(viewProj: FloatArray, point: FloatArray, normal: FloatArray, t: Float) {
        val size = RIPPLE_M * (0.04f + 0.96f * t)
        onWall(ripple, viewProj, point, normal, size, size, 0.003f, 0.95f * (1 - t))
    }

    /** Vertical measure from the floor up to the artwork centre, with "145 cm" half way. */
    fun guide(viewProj: FloatArray, bottom: FloatArray, top: FloatArray, normal: FloatArray, alpha: Float) {
        val height = top[1] - bottom[1]
        val mid = add(bottom, scale(UP, height / 2))
        onWall(line, viewProj, mid, normal, LINE_M, height, 0.004f, alpha)
        val right = cross(UP, normal)
        onWall(label, viewProj, add(mid, scale(right, -0.09f)), normal, 0.14f, 0.035f, 0.004f, alpha)
    }

    /** [value] (like "50 × 35 cm") centred at [point] on the wall, under the previewed artwork. */
    fun sizeLabel(viewProj: FloatArray, point: FloatArray, normal: FloatArray, value: String) {
        if (value != sizeText) {
            sizeText = value
            size = ArtQuad().apply { setBitmap(text(value, typeface)) }
        }
        onWall(size ?: return, viewProj, point, normal, 0.2f, 0.05f, 0.004f, 0.9f)
    }

    /** Ring lying flat on the floor at [point]: the aim, or a mark where the wall meets the floor. */
    fun ringOnFloor(viewProj: FloatArray, point: FloatArray, alpha: Float) {
        val model = quadMatrix(add(point, scale(UP, FLOOR_LIFT)), X_AXIS, Z_AXIS, FLOOR_RING_M, FLOOR_RING_M)
        Matrix.multiplyMM(mvp, 0, viewProj, 0, model, 0)
        noDepth { floorRing.draw(mvp, alpha, WHITE) }
    }

    /** Line on the floor from [a] to [b]: the foot of the wall being marked; faint while still too short. */
    fun lineOnFloor(viewProj: FloatArray, a: FloatArray, b: FloatArray, alpha: Float) {
        val d = sub(b, a)
        val length = kotlin.math.sqrt(dot(d, d))
        if (length < 1e-3f) return
        val dir = scale(d, 1 / length)
        val mid = add(scale(add(a, b), 0.5f), scale(UP, FLOOR_LIFT))
        Matrix.multiplyMM(mvp, 0, viewProj, 0, quadMatrix(mid, dir, cross(UP, dir), length, FLOOR_LINE_M), 0)
        noDepth { floorLine.draw(mvp, alpha, WHITE) }
    }

    /** ARCore's feature points while scanning, so the user sees the phone learning the room. */
    fun sparks(viewProj: FloatArray, cloud: PointCloud) = noDepth { points.draw(viewProj, cloud) }

    private fun onWall(
        quad: ArtQuad, viewProj: FloatArray, point: FloatArray, normal: FloatArray,
        w: Float, h: Float, lift: Float, alpha: Float,
    ) {
        val c = add(point, scale(normal, lift))
        Matrix.multiplyMM(mvp, 0, viewProj, 0, quadMatrix(c, cross(UP, normal), UP, w, h), 0)
        noDepth { quad.draw(mvp, alpha, WHITE) }
    }
}

private inline fun noDepth(draw: () -> Unit) {
    glDisable(GL_DEPTH_TEST)
    draw()
    glEnable(GL_DEPTH_TEST)
}

/** Feature points as small dots. */
private class Sparks {
    private val program = buildProgram(
        """
        uniform mat4 u_Mvp;
        attribute vec4 a_Pos;
        varying float v_C;
        void main() { v_C = a_Pos.w; gl_Position = u_Mvp * vec4(a_Pos.xyz, 1.0); gl_PointSize = 9.0; }
        """,
        """
        precision mediump float;
        varying float v_C;
        void main() {
            float d = length(gl_PointCoord - vec2(0.5));
            gl_FragColor = vec4(1.0, 1.0, 1.0, smoothstep(0.5, 0.3, d) * min(1.0, v_C + 0.3) * 0.9);
        }
        """,
    )

    fun draw(viewProj: FloatArray, cloud: PointCloud) {
        val buffer = cloud.points // x, y, z, confidence per point
        val count = buffer.remaining() / 4
        if (count == 0) return
        glEnable(GL_BLEND)
        glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA)
        glUseProgram(program)
        glUniformMatrix4fv(glGetUniformLocation(program, "u_Mvp"), 1, false, viewProj, 0)
        val pos = glGetAttribLocation(program, "a_Pos")
        glVertexAttribPointer(pos, 4, GL_FLOAT, false, 0, buffer)
        glEnableVertexAttribArray(pos)
        glDrawArrays(GL_POINTS, 0, count)
        glDisableVertexAttribArray(pos)
        glDisable(GL_BLEND)
    }
}

// >------------------------------------------------------------------- Textures

private fun dashedRing(): Bitmap {
    val s = 256
    val out = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
    val c = Canvas(out)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        style = Paint.Style.STROKE
        strokeWidth = 12f
        pathEffect = DashPathEffect(floatArrayOf(28f, 20f), 0f)
    }
    c.drawCircle(s / 2f, s / 2f, s / 2f - 14, paint)
    return out
}

private fun thinRing(): Bitmap {
    val s = 512
    val out = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        style = Paint.Style.STROKE
        strokeWidth = 6f
    }
    Canvas(out).drawCircle(s / 2f, s / 2f, s / 2f - 6, paint)
    return out
}

// Dots every 10 cm over 1.6 m, fading out from the centre.
private fun dotGrid(): Bitmap {
    val s = 512
    val step = s / 16f
    val out = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
    val c = Canvas(out)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        shader = RadialGradient(s / 2f, s / 2f, s / 2f, Color.argb(150, 255, 255, 255), Color.TRANSPARENT, Shader.TileMode.CLAMP)
    }
    var y = step / 2
    while (y < s) {
        var x = step / 2
        while (x < s) {
            c.drawCircle(x, y, 2.5f, paint)
            x += step
        }
        y += step
    }
    return out
}

// White ring and centre dot with a dark edge, so they stay visible on light and dark floors alike.
private fun outlinedRing(): Bitmap {
    val s = 256
    val out = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
    val c = Canvas(out)
    val dark = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb(140, 0, 0, 0); style = Paint.Style.STROKE; strokeWidth = 30f }
    val light = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE; style = Paint.Style.STROKE; strokeWidth = 16f }
    c.drawCircle(s / 2f, s / 2f, s / 2f - 18, dark)
    c.drawCircle(s / 2f, s / 2f, s / 2f - 18, light)
    dark.style = Paint.Style.FILL
    light.style = Paint.Style.FILL
    c.drawCircle(s / 2f, s / 2f, 18f, dark)
    c.drawCircle(s / 2f, s / 2f, 11f, light)
    return out
}

// Across its height: dark edge, white core, dark edge (the floor line's width runs along the texture's v).
private fun outlinedBar(): Bitmap {
    val out = Bitmap.createBitmap(4, 16, Bitmap.Config.ARGB_8888)
    out.eraseColor(Color.WHITE)
    for (y in listOf(0, 1, 2, 3, 12, 13, 14, 15)) for (x in 0 until 4) out.setPixel(x, y, Color.argb(140, 0, 0, 0))
    return out
}

private fun bar(): Bitmap {
    val out = Bitmap.createBitmap(4, 4, Bitmap.Config.ARGB_8888)
    out.eraseColor(Color.argb(230, 255, 255, 255))
    return out
}

private fun text(value: String, typeface: Typeface): Bitmap {
    val out = Bitmap.createBitmap(320, 80, Bitmap.Config.ARGB_8888)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 44f
        this.typeface = typeface
        textAlign = Paint.Align.CENTER
        setShadowLayer(6f, 0f, 2f, Color.argb(160, 0, 0, 0))
    }
    Canvas(out).drawText(value, 160f, 56f, paint)
    return out
}
