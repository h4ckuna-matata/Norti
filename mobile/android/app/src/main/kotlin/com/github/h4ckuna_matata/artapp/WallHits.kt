package com.github.h4ckuna_matata.artapp

import com.google.ar.core.Frame
import com.google.ar.core.Plane
import com.google.ar.core.Session
import com.google.ar.core.Trackable
import com.google.ar.core.TrackingState

/** Which source found a wall: a vertical ARCore plane, or two marks on the floor line. */
enum class WallSource { PLANE, FLOOR }

/** A wall under a screen point: where the ray meets it, its horizontal normal, what an anchor should follow, and its source. */
class WallHit(val point: FloatArray, val normal: FloatArray, val follow: Trackable?, val source: WallSource)

// >------------------------------------------------------------------- Constants
private const val MIN_FLOOR_DROP = 0.8f // a horizontal plane this far under the phone is floor, not a table
private const val GUESSED_FLOOR_DROP = 1.35f // phone height above the floor while no floor is seen
private const val MIN_T = 0.3f
private const val MAX_T = 6f
private const val MIN_DOWN = 0.35f // a floor point needs the ray ~20° down, else it lands far away and shakes

/**
 * Finds walls only where ARCore has really seen a vertical plane: depth and feature points give tilted
 * walls and hits in front of the wall (the artwork then looks too big). Also tracks the floor, for the floor-line marks.
 * In: session and frame each update, screen points with their rays. Out: [WallHit], floor point, or null.
 */
class WallFinder {
    var floor: Plane? = null
        private set
    var floorY = 0f
        private set
    val floorSeen get() = floor != null

    /** Call once per tracked frame. */
    fun update(session: Session, frame: Frame) {
        val camera = frame.camera.pose.translation
        floor = session.getAllTrackables(Plane::class.java)
            .filter { it.trackingState == TrackingState.TRACKING && it.subsumedBy == null }
            .filter { it.type == Plane.Type.HORIZONTAL_UPWARD_FACING && camera[1] - it.centerPose.ty() > MIN_FLOOR_DROP }
            .minByOrNull { it.centerPose.ty() }
        floorY = floor?.centerPose?.ty() ?: (camera[1] - GUESSED_FLOOR_DROP)
    }

    /** The nearest vertical plane under the screen point, inside the part ARCore has seen, or null. */
    fun find(frame: Frame, x: Float, y: Float): WallHit? {
        val hit = frame.hitTest(x, y).firstOrNull {
            val t = it.trackable
            t is Plane && t.type == Plane.Type.VERTICAL && t.subsumedBy == null && t.isPoseInPolygon(it.hitPose)
        } ?: return null
        val plane = hit.trackable as Plane
        val normal = flat(plane.centerPose.yAxis) ?: return null
        return WallHit(hit.hitPose.translation, normal, plane, WallSource.PLANE)
    }

    /** Where [ray] meets a really seen floor, or null (no floor, or the ray too flat for a steady point). */
    fun floorPoint(ray: Ray): FloatArray? {
        if (floor == null || ray.dir[1] > -MIN_DOWN) return null
        val t = (floorY - ray.origin[1]) / ray.dir[1]
        return if (t in MIN_T..MAX_T) ray.at(t) else null
    }
}
