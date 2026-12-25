package fr.florobart.anthos.platform

import android.content.Context
import io.flutter.plugin.common.MethodCall

/** What the home screen widget shows: the current track and its frequency. */
data class WidgetState(
    val hasTrack: Boolean,
    val isPlaying: Boolean,
    val title: String,
    val artist: String,
    val frequencyText: String,
    val isMinimumFrequency: Boolean,
    val isMaximumFrequency: Boolean,
) {
    companion object {
        fun fromArguments(call: MethodCall): WidgetState {
            return WidgetState(
                hasTrack = call.argument<Boolean>("hasTrack") ?: false,
                isPlaying = call.argument<Boolean>("isPlaying") ?: false,
                title = call.argument<String>("title") ?: "",
                artist = call.argument<String>("artist") ?: "",
                frequencyText = call.argument<String>("frequencyText") ?: "",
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
            .putBoolean("hasTrack", state.hasTrack)
            .putString("title", state.title)
            .putString("artist", state.artist)
            .putString("frequencyText", state.frequencyText)
            .putBoolean("isMinimumFrequency", state.isMinimumFrequency)
            .putBoolean("isMaximumFrequency", state.isMaximumFrequency)
            .apply()
    }

    fun read(context: Context): WidgetState {
        val preferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)
        return WidgetState(
            hasTrack = preferences.getBoolean("hasTrack", false),
            isPlaying = isPlaying,
            title = preferences.getString("title", null) ?: "",
            artist = preferences.getString("artist", null) ?: "",
            frequencyText = preferences.getString("frequencyText", null) ?: "",
            isMinimumFrequency = preferences.getBoolean("isMinimumFrequency", false),
            isMaximumFrequency = preferences.getBoolean("isMaximumFrequency", false),
        )
    }
}
