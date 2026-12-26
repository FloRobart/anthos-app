package fr.florobart.anthos.platform

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import java.io.ByteArrayOutputStream
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Reads the cover embedded in a music file. The cover is scaled down here, in native code: a cover
 * of several megabytes never crosses to Flutter, only a small JPEG image.
 */
object CoverReader {
    private const val JPEG_QUALITY = 85

    /** Returns the cover of the file at [path] as a JPEG image whose sides are at most [maxSize] pixels, or null. */
    fun readCover(path: String, maxSize: Int): ByteArray? {
        val picture = readEmbeddedPicture(path) ?: return null
        val bitmap = decodeScaledDown(picture, maxSize) ?: return null

        val output = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, output)
        bitmap.recycle()
        return output.toByteArray()
    }

    private fun readEmbeddedPicture(path: String): ByteArray? {
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(path)
            return retriever.embeddedPicture
        } catch (error: RuntimeException) {
            /* A file the device cannot read, or one deleted since the last scan: no cover */
            return null
        } finally {
            releaseQuietly(retriever)
        }
    }

    private fun releaseQuietly(retriever: MediaMetadataRetriever) {
        try {
            retriever.release()
        } catch (error: Exception) {
            /* Nothing more to free */
        }
    }

    /** Decodes the image file [picture], its sides at most [maxSize] pixels. Null when it cannot be read. */
    fun decodeScaledDown(picture: ByteArray, maxSize: Int): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(picture, 0, picture.size, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        /* Decodes directly at a reduced size, so that a large cover never fills the memory */
        val options = BitmapFactory.Options().apply {
            inSampleSize = computeSampleSize(bounds.outWidth, bounds.outHeight, maxSize)
        }
        val decoded = BitmapFactory.decodeByteArray(picture, 0, picture.size, options) ?: return null
        return scaleDown(decoded, maxSize)
    }

    /** The largest power of two that keeps the decoded image at least [maxSize] pixels wide. */
    private fun computeSampleSize(width: Int, height: Int, maxSize: Int): Int {
        val largestSide = max(width, height)
        var sampleSize = 1
        while (largestSide / (sampleSize * 2) >= maxSize) {
            sampleSize *= 2
        }
        return sampleSize
    }

    private fun scaleDown(bitmap: Bitmap, maxSize: Int): Bitmap {
        val largestSide = max(bitmap.width, bitmap.height)
        if (largestSide <= maxSize) return bitmap

        val ratio = maxSize.toFloat() / largestSide
        val width = (bitmap.width * ratio).roundToInt().coerceAtLeast(1)
        val height = (bitmap.height * ratio).roundToInt().coerceAtLeast(1)
        val scaled = Bitmap.createScaledBitmap(bitmap, width, height, true)
        if (scaled !== bitmap) bitmap.recycle()
        return scaled
    }
}
