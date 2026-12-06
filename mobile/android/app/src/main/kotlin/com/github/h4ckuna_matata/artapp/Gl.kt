package com.github.h4ckuna_matata.artapp

import android.opengl.GLES20.*
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer

/** Compiles and links a GL program from vertex and fragment shader sources. */
fun buildProgram(vertex: String, fragment: String): Int {
    val program = glCreateProgram()
    glAttachShader(program, compile(GL_VERTEX_SHADER, vertex))
    glAttachShader(program, compile(GL_FRAGMENT_SHADER, fragment))
    glLinkProgram(program)
    return program
}

private fun compile(type: Int, source: String): Int {
    val shader = glCreateShader(type)
    glShaderSource(shader, source)
    glCompileShader(shader)
    val ok = IntArray(1)
    glGetShaderiv(shader, GL_COMPILE_STATUS, ok, 0)
    check(ok[0] != 0) { glGetShaderInfoLog(shader) }
    return shader
}

fun floatBuffer(values: FloatArray): FloatBuffer =
    ByteBuffer.allocateDirect(values.size * 4).order(ByteOrder.nativeOrder()).asFloatBuffer().apply {
        put(values)
        position(0)
    }
