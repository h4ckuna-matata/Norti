package com.github.h4ckuna_matata.artapp

import android.opengl.Matrix
import com.google.ar.core.Pose
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

// Small 3D vector helpers on FloatArray(3); world Y is up (gravity-aligned in ARCore).
fun add(a: FloatArray, b: FloatArray) = floatArrayOf(a[0] + b[0], a[1] + b[1], a[2] + b[2])
fun sub(a: FloatArray, b: FloatArray) = floatArrayOf(a[0] - b[0], a[1] - b[1], a[2] - b[2])
fun scale(a: FloatArray, s: Float) = floatArrayOf(a[0] * s, a[1] * s, a[2] * s)
fun dot(a: FloatArray, b: FloatArray) = a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
fun cross(a: FloatArray, b: FloatArray) =
    floatArrayOf(a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])

fun normalize(v: FloatArray): FloatArray {
    val l = sqrt(dot(v, v))
    return if (l < 1e-6f) v else scale(v, 1 / l)
}

val UP = floatArrayOf(0f, 1f, 0f)

/** Horizontal unit vector of [v] (y dropped), or null when [v] is nearly vertical. */
fun flat(v: FloatArray): FloatArray? {
    val l = sqrt(v[0] * v[0] + v[2] * v[2])
    return if (l < 0.1f) null else floatArrayOf(v[0] / l, 0f, v[2] / l)
}

/** A ray from [origin] along unit [dir], in world space. */
class Ray(val origin: FloatArray, val dir: FloatArray) {
    fun at(t: Float) = add(origin, scale(dir, t))
}

/**
 * World ray through a screen pixel.
 * In: pixel (x, y), view size, the camera's view-projection matrix. Out: ray from the near plane.
 */
fun screenRay(x: Float, y: Float, w: Int, h: Int, viewProj: FloatArray): Ray {
    val inv = FloatArray(16)
    Matrix.invertM(inv, 0, viewProj, 0)
    val nx = 2 * x / w - 1
    val ny = 1 - 2 * y / h
    val near = unproject(inv, nx, ny, -1f)
    val far = unproject(inv, nx, ny, 1f)
    return Ray(near, normalize(sub(far, near)))
}

private fun unproject(inv: FloatArray, x: Float, y: Float, z: Float): FloatArray {
    val out = FloatArray(4)
    Matrix.multiplyMV(out, 0, inv, 0, floatArrayOf(x, y, z, 1f), 0)
    return floatArrayOf(out[0] / out[3], out[1] / out[3], out[2] / out[3])
}

/** Distance along [ray] to the plane through [point] with [normal], or null when parallel or behind. */
fun rayPlane(ray: Ray, point: FloatArray, normal: FloatArray): Float? {
    val d = dot(ray.dir, normal)
    if (abs(d) < 1e-4f) return null
    val t = dot(sub(point, ray.origin), normal) / d
    return if (t > 0) t else null
}

/** Pose at [point] whose Y axis is the horizontal wall [normal]: the convention the quads draw with. */
fun wallPose(point: FloatArray, normal: FloatArray): Pose {
    // Rotating +Y by 90° around (nz, 0, -nx) lands it on (nx, 0, nz).
    val s = sin(PI / 4).toFloat()
    return Pose(point, floatArrayOf(normal[2] * s, 0f, -normal[0] * s, cos(PI / 4).toFloat()))
}

/**
 * Column-major model matrix for a unit quad (−0.5..0.5) spanned by [right] × [width] and [up] × [height].
 * In: centre, two perpendicular unit axes, size in metres. Out: 4×4 matrix.
 */
fun quadMatrix(center: FloatArray, right: FloatArray, up: FloatArray, width: Float, height: Float): FloatArray {
    val n = cross(right, up)
    return floatArrayOf(
        right[0] * width, right[1] * width, right[2] * width, 0f,
        up[0] * height, up[1] * height, up[2] * height, 0f,
        n[0], n[1], n[2], 0f,
        center[0], center[1], center[2], 1f,
    )
}

/** Matrix for a quad drawn flat on screen: centre and size in pixels, no 3D. */
fun screenMatrix(x: Float, y: Float, sizePx: Float, w: Int, h: Int) = floatArrayOf(
    2 * sizePx / w, 0f, 0f, 0f,
    0f, 2 * sizePx / h, 0f, 0f,
    0f, 0f, 1f, 0f,
    2 * x / w - 1, 1 - 2 * y / h, 0f, 1f,
)
