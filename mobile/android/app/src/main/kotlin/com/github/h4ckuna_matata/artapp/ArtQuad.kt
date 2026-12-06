package com.github.h4ckuna_matata.artapp

import android.graphics.Bitmap
import android.opengl.GLES20.*
import android.opengl.GLUtils
import com.google.ar.core.Pose

/** A flat textured rectangle, 1 × 1 m before scaling. Used for the artwork and its shadow. */
class ArtQuad {
    private val program = buildProgram(VERTEX, FRAGMENT)
    private val positions = floatBuffer(floatArrayOf(-0.5f, -0.5f, 0.5f, -0.5f, -0.5f, 0.5f, 0.5f, 0.5f))
    private val uvs = floatBuffer(floatArrayOf(0f, 1f, 1f, 1f, 0f, 0f, 1f, 0f))
    private var textureId = 0

    /** Uploads the bitmap as this quad's texture; call on the GL thread. */
    fun setBitmap(bitmap: Bitmap) {
        if (textureId == 0) {
            val ids = IntArray(1)
            glGenTextures(1, ids, 0)
            textureId = ids[0]
        }
        glBindTexture(GL_TEXTURE_2D, textureId)
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE)
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE)
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR)
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR)
        GLUtils.texImage2D(GL_TEXTURE_2D, 0, bitmap, 0)
        glGenerateMipmap(GL_TEXTURE_2D)
    }

    fun draw(mvp: FloatArray, alpha: Float, light: FloatArray) {
        if (textureId == 0) return
        positions.position(0)
        uvs.position(0)
        glEnable(GL_BLEND)
        glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA)
        glUseProgram(program)
        glActiveTexture(GL_TEXTURE0)
        glBindTexture(GL_TEXTURE_2D, textureId)
        glUniformMatrix4fv(glGetUniformLocation(program, "u_Mvp"), 1, false, mvp, 0)
        glUniform1f(glGetUniformLocation(program, "u_Alpha"), alpha)
        glUniform3fv(glGetUniformLocation(program, "u_Light"), 1, light, 0)
        val pos = glGetAttribLocation(program, "a_Pos")
        val uv = glGetAttribLocation(program, "a_Uv")
        glVertexAttribPointer(pos, 2, GL_FLOAT, false, 0, positions)
        glVertexAttribPointer(uv, 2, GL_FLOAT, false, 0, uvs)
        glEnableVertexAttribArray(pos)
        glEnableVertexAttribArray(uv)
        glDrawArrays(GL_TRIANGLE_STRIP, 0, 4)
        glDisableVertexAttribArray(pos)
        glDisableVertexAttribArray(uv)
        glDisable(GL_BLEND)
    }

    private companion object {
        const val VERTEX = """
            uniform mat4 u_Mvp;
            attribute vec2 a_Pos;
            attribute vec2 a_Uv;
            varying vec2 v_Uv;
            void main() { v_Uv = a_Uv; gl_Position = u_Mvp * vec4(a_Pos, 0.0, 1.0); }
        """
        const val FRAGMENT = """
            precision mediump float;
            uniform sampler2D u_Tex;
            uniform float u_Alpha;
            uniform vec3 u_Light;
            varying vec2 v_Uv;
            void main() {
                vec4 c = texture2D(u_Tex, v_Uv);
                gl_FragColor = vec4(c.rgb * u_Light, c.a * u_Alpha);
            }
        """
    }
}

/**
 * Model matrix that hangs a quad upright on the wall at [pose].
 * In: wall pose (Y axis = wall normal), size in metres, distance off the wall, camera position, drop down.
 * Out: column-major 4×4 matrix; local X runs along the wall, Y points up, Z out of the wall.
 */
fun wallMatrix(pose: Pose, width: Float, height: Float, lift: Float, camera: FloatArray, down: Float = 0f): FloatArray {
    val t = pose.translation
    var n = flat(pose.yAxis) ?: floatArrayOf(0f, 0f, 1f)
    // Keep the front side towards the viewer.
    if (dot(n, sub(camera, t)) < 0) n = scale(n, -1f)
    val c = add(add(t, scale(n, lift)), scale(UP, -down))
    return quadMatrix(c, cross(UP, n), UP, width, height)
}
