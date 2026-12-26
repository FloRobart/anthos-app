package fr.florobart.anthos.platform

import android.graphics.Bitmap
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import kotlin.math.min

/**
 * Draws a cover as the widget shows it: a square with rounded corners. The launcher can round the
 * corners of an image by itself, but only from Android 12.
 */
object WidgetCoverDrawer {
    /* Sharp on the largest widget, and light enough for the memory Android gives to a widget */
    private const val MAXIMUM_SIDE = 640

    /* The same roundness as the image of the tracks without cover */
    private const val CORNER_RATIO = 0.125f

    /** Returns null when [image] is not an image that Android can read. */
    fun draw(image: ByteArray): Bitmap? {
        val source = CoverReader.decodeScaledDown(image, MAXIMUM_SIDE) ?: return null
        val side = min(source.width, source.height)
        val centering = Matrix().apply {
            setTranslate((side - source.width) / 2f, (side - source.height) / 2f)
        }
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP).apply {
                setLocalMatrix(centering)
            }
        }

        val cover = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        val radius = side * CORNER_RATIO
        Canvas(cover).drawRoundRect(RectF(0f, 0f, side.toFloat(), side.toFloat()), radius, radius, paint)
        source.recycle()
        return cover
    }
}
