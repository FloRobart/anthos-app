package fr.florobart.anthos.platform

import android.content.Context
import android.database.Cursor
import android.os.Build
import android.provider.MediaStore
import org.json.JSONArray
import org.json.JSONObject

/**
 * Reads the music files the MediaStore of the device knows, with their tags. The MediaStore keeps
 * them in a database: reading it is much faster than opening every file.
 */
class MediaStoreReader(private val context: Context) {

    /** Returns the music files as a JSON array encoded in UTF-8, decoded by Flutter out of its main isolate. */
    fun readAudioFilesAsJson(): ByteArray {
        val files = JSONArray()
        val cursor = context.contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            buildProjection().toTypedArray(),
            // Music only: neither the ringtones, nor the notifications, nor the voice messages
            "${MediaStore.Audio.Media.IS_MUSIC} != 0",
            null,
            null,
        ) ?: return files.toString().toByteArray(Charsets.UTF_8)

        cursor.use { readRows(it, files) }
        return files.toString().toByteArray(Charsets.UTF_8)
    }

    private fun buildProjection(): List<String> {
        val columns = mutableListOf(
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_MODIFIED,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.YEAR,
            MediaStore.Audio.Media.TRACK,
            MediaStore.Audio.Media.DURATION,
        )

        /* Public columns since Android 11 only */
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            columns.add(MediaStore.Audio.Media.ALBUM_ARTIST)
            columns.add(MediaStore.Audio.Media.GENRE)
        }

        return columns
    }

    private fun readRows(cursor: Cursor, files: JSONArray) {
        while (cursor.moveToNext()) {
            val file = readRow(cursor) ?: continue
            files.put(file)
        }
    }

    /** Reads one file of the cursor, or null when the MediaStore does not know where it is. */
    private fun readRow(cursor: Cursor): JSONObject? {
        val path = cursor.readText(MediaStore.Audio.Media.DATA) ?: return null
        val file = JSONObject()
        file.put("path", path)
        file.put("size", cursor.readLong(MediaStore.Audio.Media.SIZE) ?: 0L)
        file.put("modifiedAtSeconds", cursor.readLong(MediaStore.Audio.Media.DATE_MODIFIED) ?: 0L)
        file.put("durationMs", cursor.readLong(MediaStore.Audio.Media.DURATION) ?: 0L)
        file.putIfPresent("title", cursor.readTag(MediaStore.Audio.Media.TITLE))
        file.putIfPresent("artist", cursor.readTag(MediaStore.Audio.Media.ARTIST))
        file.putIfPresent("album", cursor.readTag(MediaStore.Audio.Media.ALBUM))
        file.putIfPresent("albumArtist", cursor.readTag(MediaStore.Audio.Media.ALBUM_ARTIST))
        file.putIfPresent("genre", cursor.readTag(MediaStore.Audio.Media.GENRE))
        file.putIfPresent("year", cursor.readLong(MediaStore.Audio.Media.YEAR))

        /* The MediaStore merges the disc and the track: 2005 is the fifth track of the second disc */
        val discAndTrack = cursor.readLong(MediaStore.Audio.Media.TRACK) ?: 0L
        file.putIfPresent("trackNumber", positiveOrNull(discAndTrack % DISC_FACTOR))
        file.putIfPresent("discNumber", positiveOrNull(discAndTrack / DISC_FACTOR))
        return file
    }

    private fun positiveOrNull(value: Long): Long? = value.takeIf { it > 0 }

    private fun JSONObject.putIfPresent(key: String, value: Any?) {
        if (value == null) return
        put(key, value)
    }

    private fun Cursor.readText(column: String): String? {
        val index = getColumnIndex(column)
        if (index < 0 || isNull(index)) return null
        return getString(index)
    }

    /** A tag of the file: null when it is blank or when the MediaStore does not know it. */
    private fun Cursor.readTag(column: String): String? {
        val text = readText(column)?.trim() ?: return null
        if (text.isEmpty() || text == MediaStore.UNKNOWN_STRING) return null
        return text
    }

    private fun Cursor.readLong(column: String): Long? {
        val index = getColumnIndex(column)
        if (index < 0 || isNull(index)) return null
        return getLong(index)
    }

    private companion object {
        const val DISC_FACTOR = 1000L
    }
}
