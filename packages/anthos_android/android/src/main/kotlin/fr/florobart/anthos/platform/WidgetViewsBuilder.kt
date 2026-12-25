package fr.florobart.anthos.platform

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews

/**
 * Builds the views of the widget for its size: three buttons when it is small, the title of the
 * track when it is wide, and its frequency as well when it is tall.
 */
class WidgetViewsBuilder(private val context: Context, private val state: WidgetState) {

    fun build(options: Bundle): RemoteViews {
        /* Android 12 and later choose by themselves the layout that fits, even while resizing */
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(
                mapOf(
                    SizeF(COMPACT_MIN_WIDTH_DP, COMPACT_MIN_HEIGHT_DP) to buildViews(R.layout.anthos_widget_compact),
                    SizeF(WIDE_MIN_WIDTH_DP, COMPACT_MIN_HEIGHT_DP) to buildViews(R.layout.anthos_widget_wide),
                    SizeF(WIDE_MIN_WIDTH_DP, TALL_MIN_HEIGHT_DP) to buildViews(R.layout.anthos_widget_large),
                ),
            )
        }

        return buildViews(chooseLayoutForSize(options))
    }

    private fun chooseLayoutForSize(options: Bundle): Int {
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        if (width < WIDE_MIN_WIDTH_DP) return R.layout.anthos_widget_compact
        if (height < TALL_MIN_HEIGHT_DP) return R.layout.anthos_widget_wide
        return R.layout.anthos_widget_large
    }

    private fun buildViews(layoutId: Int): RemoteViews {
        val views = RemoteViews(context.packageName, layoutId)
        bindPlaybackButtons(views)
        bindFrequencyButtons(views)
        bindTrackTexts(views)
        return views
    }

    private fun bindPlaybackButtons(views: RemoteViews) {
        val playPauseIcon = if (state.isPlaying) R.drawable.anthos_widget_ic_pause else R.drawable.anthos_widget_ic_play
        val playPauseLabel = if (state.isPlaying) R.string.anthos_widget_pause else R.string.anthos_widget_play
        views.setImageViewResource(R.id.anthos_widget_play_pause, playPauseIcon)
        views.setContentDescription(R.id.anthos_widget_play_pause, context.getString(playPauseLabel))
        views.setOnClickPendingIntent(R.id.anthos_widget_play_pause, buildCommandIntent(WidgetCommand.PLAY_PAUSE))
        views.setOnClickPendingIntent(R.id.anthos_widget_next, buildCommandIntent(WidgetCommand.NEXT))
    }

    private fun bindFrequencyButtons(views: RemoteViews) {
        views.setOnClickPendingIntent(R.id.anthos_widget_frequency_up, buildCommandIntent(WidgetCommand.FREQUENCY_UP))
        views.setOnClickPendingIntent(R.id.anthos_widget_frequency_down, buildCommandIntent(WidgetCommand.FREQUENCY_DOWN))

        /* A bound reached is shown faded: the button does nothing more */
        views.setInt(R.id.anthos_widget_frequency_up, "setImageAlpha", buttonAlpha(!state.isMaximumFrequency))
        views.setInt(R.id.anthos_widget_frequency_down, "setImageAlpha", buttonAlpha(!state.isMinimumFrequency))
    }

    /** The texts of the wide and tall layouts. The compact layout has none of these views, which RemoteViews ignores. */
    private fun bindTrackTexts(views: RemoteViews) {
        val title = if (state.hasTrack) state.title else context.getString(R.string.anthos_widget_default_title)
        val subtitle = if (state.hasTrack) state.artist else context.getString(R.string.anthos_widget_default_subtitle)
        views.setTextViewText(R.id.anthos_widget_title, title)
        views.setTextViewText(R.id.anthos_widget_artist, subtitle)
        views.setTextViewText(R.id.anthos_widget_frequency, state.frequencyText)
        views.setViewVisibility(R.id.anthos_widget_frequency, if (state.hasTrack) View.VISIBLE else View.GONE)
        views.setImageViewResource(R.id.anthos_widget_app_icon, context.applicationInfo.icon)
        views.setOnClickPendingIntent(R.id.anthos_widget_open_app, buildOpenApplicationIntent())
    }

    private fun buttonAlpha(isEnabled: Boolean): Int = if (isEnabled) ENABLED_ALPHA else DISABLED_ALPHA

    private fun buildCommandIntent(command: WidgetCommand): PendingIntent {
        val intent = Intent(context, WidgetActionReceiver::class.java).setAction(command.action)
        return PendingIntent.getBroadcast(context, command.requestCode, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private fun buildOpenApplicationIntent(): PendingIntent? {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        return PendingIntent.getActivity(context, OPEN_APPLICATION_REQUEST_CODE, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private companion object {
        /* Sizes in dp from which a layout is used: about two cells wide, four cells wide, two cells
           tall. The tall layout needs about 145 dp: a widget one cell tall, up to about 110 dp on
           large phones, keeps the wide layout instead of cutting the buttons */
        const val COMPACT_MIN_WIDTH_DP = 100f
        const val COMPACT_MIN_HEIGHT_DP = 40f
        const val WIDE_MIN_WIDTH_DP = 250f
        const val TALL_MIN_HEIGHT_DP = 150f

        const val ENABLED_ALPHA = 255
        const val DISABLED_ALPHA = 80

        const val OPEN_APPLICATION_REQUEST_CODE = 100
    }
}

/** The commands of the buttons of the widget. */
enum class WidgetCommand(val action: String, val requestCode: Int) {
    PLAY_PAUSE("fr.florobart.anthos.widget.PLAY_PAUSE", 1),
    NEXT("fr.florobart.anthos.widget.NEXT", 2),
    FREQUENCY_UP("fr.florobart.anthos.widget.FREQUENCY_UP", 3),
    FREQUENCY_DOWN("fr.florobart.anthos.widget.FREQUENCY_DOWN", 4);

    companion object {
        fun fromAction(action: String?): WidgetCommand? = entries.firstOrNull { it.action == action }
    }
}
