package fr.florobart.anthos.platform

import android.content.Context
import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.util.Log
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.File
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Keeps the cover of the current track, in memory and in a file: the launcher asks the widget to draw
 * itself again at any time, also when the application is not running. To be used on the main thread.
 */
object WidgetCoverStore {
    private const val LOG_TAG = "WidgetCoverStore"
    private const val FILE_NAME = "anthos_widget_cover"
    private const val TEMPORARY_FILE_NAME = "anthos_widget_cover.tmp"

    /* One thread: the covers of tracks skipped quickly are written one after the other */
    private val backgroundExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private var loadedTrackKey: String? = null
    private var loadedCover: Bitmap? = null
    private var pendingCoverCount = 0

    /** Whether a new cover is about to be ready: the widget waits for it, to change only once. */
    val isPreparingCover: Boolean
        get() = pendingCoverCount > 0

    /** Keeps [image], an image file, as the cover of the track [trackKey]. Calls [onReady] once it can be shown. */
    fun save(context: Context, trackKey: String, image: ByteArray, onReady: () -> Unit) {
        pendingCoverCount++

        backgroundExecutor.execute {
            val cover = WidgetCoverDrawer.draw(image)
            mainHandler.post {
                pendingCoverCount--
                loadedTrackKey = trackKey
                loadedCover = cover
                onReady()
            }

            writeFile(context, trackKey, image)
        }
    }

    /** The cover of the track [trackKey], null when it has none or when Flutter has not sent it yet. */
    fun read(context: Context, trackKey: String?): Bitmap? {
        if (trackKey == null) return null
        if (trackKey == loadedTrackKey) return loadedCover

        loadedTrackKey = trackKey
        loadedCover = readFile(context, trackKey)?.let(WidgetCoverDrawer::draw)
        return loadedCover
    }

    /** The file holds the key of its track before the image: a cover never shows for another track. */
    private fun writeFile(context: Context, trackKey: String, image: ByteArray) {
        val temporaryFile = File(context.noBackupFilesDir, TEMPORARY_FILE_NAME)
        try {
            DataOutputStream(temporaryFile.outputStream()).use { output ->
                output.writeUTF(trackKey)
                output.write(image)
            }
            temporaryFile.renameTo(File(context.noBackupFilesDir, FILE_NAME))
        } catch (error: IOException) {
            Log.w(LOG_TAG, "Failed to keep the cover of the widget", error)
        }
    }

    private fun readFile(context: Context, trackKey: String): ByteArray? {
        val file = File(context.noBackupFilesDir, FILE_NAME)
        if (!file.exists()) return null

        try {
            return DataInputStream(file.inputStream()).use { input ->
                if (input.readUTF() == trackKey) input.readBytes() else null
            }
        } catch (error: IOException) {
            Log.w(LOG_TAG, "Failed to read the cover of the widget", error)
            return null
        }
    }
}
