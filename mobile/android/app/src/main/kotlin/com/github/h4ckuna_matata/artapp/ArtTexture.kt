package com.github.h4ckuna_matata.artapp

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import kotlin.math.min

/** A frame around the artwork; widths in cm. The frame grows outwards, the artwork keeps its true size. */
enum class WallFrame(val label: String, val frameCm: Float, val matCm: Float, val color: Int) {
    NONE("brak", 0f, 0f, Color.TRANSPARENT),
    BLACK("czarna", 2f, 0f, 0xFF151515.toInt()),
    WHITE("biała", 2f, 0f, 0xFFFAF9F6.toInt()),
    OAK("dąb", 3f, 0f, 0xFFA87B4F.toInt()),
    WALNUT("orzech", 3f, 0f, 0xFF5A3B26.toInt()),
    GOLD("złota", 4f, 0f, 0xFFB8963E.toInt()),
    METAL("metal", 1f, 0f, 0xFFA7A9AC.toInt()),
    MAT("passe-partout", 1.5f, 6f, 0xFF151515.toInt()),
    WHITE_MAT("biała z passe-partout", 1.5f, 6f, 0xFFFAF9F6.toInt());

    val padCm get() = frameCm + matCm
}

// >------------------------------------------------------------------- Constants
private const val MAX_TEXTURE = 4096
private const val MAT_COLOR = 0xFFF4F1EA.toInt()

/** Decodes the image file, downscaled so its longer side fits a GL texture. */
fun decodeArtwork(path: String): Bitmap {
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path, bounds)
    var sample = 1
    while (maxOf(bounds.outWidth, bounds.outHeight) / sample > MAX_TEXTURE) sample *= 2
    return BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = sample })
        ?: error("Cannot decode artwork image")
}

/**
 * Size that keeps the image's own proportions, so a stated size that disagrees with the image never stretches it.
 * In: stated width and height in cm, the image. Out: [width, height] in cm; the longer side keeps the longer stated size.
 */
fun fitToImage(widthCm: Float, heightCm: Float, art: Bitmap): FloatArray {
    val longCm = maxOf(widthCm, heightCm)
    return if (art.width >= art.height) floatArrayOf(longCm, longCm * art.height / art.width)
    else floatArrayOf(longCm * art.width / art.height, longCm)
}

/**
 * Draws the artwork inside its frame and mat.
 * In: artwork bitmap, its real size in cm, the frame. Out: bitmap of the whole framed piece, at most 4096 px.
 */
fun framedArtwork(art: Bitmap, widthCm: Float, heightCm: Float, frame: WallFrame): Bitmap {
    val outW = widthCm + 2 * frame.padCm
    val outH = heightCm + 2 * frame.padCm
    val pxPerCm = min(art.width / widthCm, MAX_TEXTURE / maxOf(outW, outH))
    val out = Bitmap.createBitmap((outW * pxPerCm).toInt(), (outH * pxPerCm).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(out)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    canvas.drawColor(frame.color)
    if (frame.frameCm > 0) {
        // A thin darker line on the inner edge gives the frame some depth.
        val f = frame.frameCm * pxPerCm
        paint.color = 0x55000000
        canvas.drawRect(f - 0.25f * pxPerCm, f - 0.25f * pxPerCm, out.width - f + 0.25f * pxPerCm, out.height - f + 0.25f * pxPerCm, paint)
        paint.color = MAT_COLOR
        if (frame.matCm > 0) canvas.drawRect(f, f, out.width - f, out.height - f, paint)
    }
    val pad = frame.padCm * pxPerCm
    canvas.drawBitmap(art, null, RectF(pad, pad, out.width - pad, out.height - pad), paint)
    return out
}

/** Share of the shadow texture covered by the solid rectangle; the rest is blur. */
const val SHADOW_CORE = 0.625f

/** Soft black rectangle used as the drop shadow behind the artwork. */
fun shadowBitmap(): Bitmap {
    val size = 256
    val inset = size * (1 - SHADOW_CORE) / 2
    val out = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.argb(150, 0, 0, 0)
        maskFilter = BlurMaskFilter(inset * 0.7f, BlurMaskFilter.Blur.NORMAL)
    }
    Canvas(out).drawRect(inset, inset, size - inset, size - inset, paint)
    return out
}
