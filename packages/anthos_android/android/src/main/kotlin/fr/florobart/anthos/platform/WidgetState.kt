package fr.florobart.anthos.platform

import android.content.Context
import io.flutter.plugin.common.MethodCall

/**
 * What the home screen widget shows: the current track and its frequency. [trackKey] tells the track
 * from the others, null when nothing was ever played.
 */
data class WidgetState(
    val trackKey: String?,
    val isPlaying: Boolean,
    val hasPrevious: Boolean,
    val title: String,
    val artist: String,
    val frequencyLevel: String,
    val probability: String,
    val isMinimumFrequency: Boolean,
    val isMaximumFrequency: Boolean,
) {
    val hasTrack: Boolean
        get() = trackKey != null

    companion object {
        fun fromArguments(call: MethodCall): WidgetState {
            return WidgetState(
                trackKey = call.argument<String>("trackKey"),
                isPlaying = call.argument<Boolean>("isPlaying") ?: false,
                hasPrevious = call.argument<Boolean>("hasPrevious") ?: false,
                title = call.argument<String>("title") ?: "",
                artist = call.argument<String>("artist") ?: "",
                frequencyLevel = call.argument<String>("frequencyLevel") ?: "",
                probability = call.argument<String>("probability") ?: "",
                isMinimumFrequency = call.argument<Boolean>("isMinimumFrequency") ?: false,
                isMaximumFrequency = call.argument<Boolean>("isMaximumFrequency") ?: false,
            )
        }
    }
}

/**
 * Keeps the last state sent by Flutter: the launcher asks the widget to draw itself again at any
 * time, also when the application is not running.
 */
object WidgetStateStore {
    private const val PREFERENCES_NAME = "anthos_widget_state"

    /* Kept in memory only: the music plays in the process of the application, so a new process,
       after an update or the end of the former one, never shows a pause button for nothing */
    @Volatile
    private var isPlaying = false

    fun save(context: Context, state: WidgetState) {
        isPlaying = state.isPlaying

        context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("trackKey", state.trackKey)
            .putBoolean("hasPrevious", state.hasPrevious)
            .putString("title", state.title)
            .putString("artist", state.artist)
            .putString("frequencyLevel", state.frequencyLevel)
            .putString("probability", state.probability)
            .putBoolean("isMinimumFrequency", state.isMinimumFrequency)
            .putBoolean("isMaximumFrequency", state.isMaximumFrequency)
            .apply()
    }

    fun read(context: Context): WidgetState {
        val preferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)
        return WidgetState(
            trackKey = preferences.getString("trackKey", null),
            isPlaying = isPlaying,
            hasPrevious = preferences.getBoolean("hasPrevious", false),
            title = preferences.getString("title", null) ?: "",
            artist = preferences.getString("artist", null) ?: "",
            frequencyLevel = preferences.getString("frequencyLevel", null) ?: "",
            probability = preferences.getString("probability", null) ?: "",
            isMinimumFrequency = preferences.getBoolean("isMinimumFrequency", false),
            isMaximumFrequency = preferences.getBoolean("isMaximumFrequency", false),
        )
    }
}
