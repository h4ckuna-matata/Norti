package com.github.h4ckuna_matata.artapp

import android.opengl.GLES11Ext.GL_TEXTURE_EXTERNAL_OES
import android.opengl.GLES20.*
import com.google.ar.core.Coordinates2d
import com.google.ar.core.Frame

/** Draws the camera image full screen. ARCore writes each camera frame into [textureId]. */
class BackgroundQuad {
    val textureId: Int
    private val program = buildProgram(VERTEX, FRAGMENT)
    private val positions = floatBuffer(floatArrayOf(-1f, -1f, 1f, -1f, -1f, 1f, 1f, 1f))
    private val uvs = floatBuffer(FloatArray(8))

    init {
        val ids = IntArray(1)
        glGenTextures(1, ids, 0)
        textureId = ids[0]
        glBindTexture(GL_TEXTURE_EXTERNAL_OES, textureId)
        glTexParameteri(GL_TEXTURE_EXTERNAL_OES, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE)
        glTexParameteri(GL_TEXTURE_EXTERNAL_OES, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE)
        glTexParameteri(GL_TEXTURE_EXTERNAL_OES, GL_TEXTURE_MIN_FILTER, GL_LINEAR)
        glTexParameteri(GL_TEXTURE_EXTERNAL_OES, GL_TEXTURE_MAG_FILTER, GL_LINEAR)
    }

    fun draw(frame: Frame) {
        if (frame.hasDisplayGeometryChanged()) {
            positions.position(0)
            uvs.position(0)
            frame.transformCoordinates2d(
                Coordinates2d.OPENGL_NORMALIZED_DEVICE_COORDINATES, positions,
                Coordinates2d.TEXTURE_NORMALIZED, uvs,
            )
        }
        if (frame.timestamp == 0L) return
        positions.position(0)
        uvs.position(0)
        glDisable(GL_DEPTH_TEST)
        glDepthMask(false)
        glUseProgram(program)
        glActiveTexture(GL_TEXTURE0)
        glBindTexture(GL_TEXTURE_EXTERNAL_OES, textureId)
        val pos = glGetAttribLocation(program, "a_Pos")
        val uv = glGetAttribLocation(program, "a_Uv")
        glVertexAttribPointer(pos, 2, GL_FLOAT, false, 0, positions)
        glVertexAttribPointer(uv, 2, GL_FLOAT, false, 0, uvs)
        glEnableVertexAttribArray(pos)
        glEnableVertexAttribArray(uv)
        glDrawArrays(GL_TRIANGLE_STRIP, 0, 4)
        glDisableVertexAttribArray(pos)
        glDisableVertexAttribArray(uv)
        glDepthMask(true)
        glEnable(GL_DEPTH_TEST)
    }

    private companion object {
        const val VERTEX = """
            attribute vec2 a_Pos;
            attribute vec2 a_Uv;
            varying vec2 v_Uv;
            void main() { v_Uv = a_Uv; gl_Position = vec4(a_Pos, 0.0, 1.0); }
        """
        const val FRAGMENT = """
            #extension GL_OES_EGL_image_external : require
            precision mediump float;
            uniform samplerExternalOES u_Tex;
            varying vec2 v_Uv;
            void main() { gl_FragColor = texture2D(u_Tex, v_Uv); }
        """
    }
}
