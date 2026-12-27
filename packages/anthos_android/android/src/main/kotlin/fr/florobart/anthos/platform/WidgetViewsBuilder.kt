package fr.florobart.anthos.platform

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews

/**
 * Builds the views of the widget for its size: from a few buttons to the cover, the texts and the
 * frequency of the track. The button of [litCommand] is lit: the user has just pressed it.
 *
 * The launcher applies these views on those it already shows: each property is set in every case,
 * otherwise the former value would stay.
 */
class WidgetViewsBuilder(
    private val context: Context,
    private val state: WidgetState,
    private val cover: Bitmap?,
    private val litCommand: WidgetCommand?,
) {
    private val layouts = WidgetLayouts(context.resources.configuration.fontScale)

    /* Each intent is a call to Android: built once, they are shared by all the looks of the widget */
    private val openApplicationIntent = buildOpenApplicationIntent()
    private val commandIntents = WidgetCommand.entries.associateWith { buildCommandIntent(it) }

    fun build(options: Bundle): RemoteViews {
        /* Android 12 and later choose by themselves the layout that fits, even while resizing */
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(layouts.all.associate { SizeF(it.minWidth, it.minHeight) to buildViews(it) })
        }

        return buildViewsForEachOrientation(options)
    }

    /** Android 11 and older only choose between two layouts: for a phone on its side, and for a phone upright. */
    private fun buildViewsForEachOrientation(options: Bundle): RemoteViews {
        val landscapeLayout = layouts.findClosest(
            width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, DEFAULT_WIDTH_DP),
            height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, DEFAULT_HEIGHT_DP),
        )
        val portraitLayout = layouts.findClosest(
            width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, DEFAULT_WIDTH_DP),
            height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, DEFAULT_HEIGHT_DP),
        )
        return RemoteViews(buildViews(landscapeLayout), buildViews(portraitLayout))
    }

    /** RemoteViews ignores the views that a layout does not have. */
    private fun buildViews(layout: WidgetLayout): RemoteViews {
        val views = RemoteViews(context.packageName, layout.layoutId)
        hideViewsWithoutRoom(views, layout)
        bindTrack(views)
        bindFrequency(views)
        bindPlayPauseIcon(views)
        WidgetButton.entries.forEach { bindButton(views, it, it.findLook(layout)) }
        return views
    }

    private fun hideViewsWithoutRoom(views: RemoteViews, layout: WidgetLayout) {
        for (viewId in OPTIONAL_VIEW_IDS) {
            views.setViewVisibility(viewId, if (viewId in layout.hiddenViewIds) View.GONE else View.VISIBLE)
        }

        /* Without any track, this line would only take the room of the other views */
        if (!state.hasTrack) views.setViewVisibility(R.id.anthos_widget_frequency_line, View.GONE)
    }

    private fun bindTrack(views: RemoteViews) {
        val title = if (state.hasTrack) state.title else context.getString(R.string.anthos_widget_default_title)
        val subtitle = if (state.hasTrack) state.artist else context.getString(R.string.anthos_widget_default_subtitle)
        views.setTextViewText(R.id.anthos_widget_title, title)
        views.setTextViewText(R.id.anthos_widget_artist, subtitle)
        views.setInt(R.id.anthos_widget_artist, "setMaxLines", if (state.hasTrack) 1 else DEFAULT_SUBTITLE_LINES)
        views.setOnClickPendingIntent(R.id.anthos_widget_open_app, openApplicationIntent)

        if (cover == null) {
            views.setImageViewResource(R.id.anthos_widget_cover, R.drawable.anthos_widget_cover_placeholder)
            return
        }

        views.setImageViewBitmap(R.id.anthos_widget_cover, cover)
    }

    /** Just after a press on "−" or "+", the level takes the color of the button: the eye finds what changed. */
    private fun bindFrequency(views: RemoteViews) {
        val levelColorId = when (litCommand) {
            WidgetCommand.FREQUENCY_DOWN -> R.color.anthos_widget_cyan
            WidgetCommand.FREQUENCY_UP -> R.color.anthos_widget_magenta
            else -> R.color.anthos_widget_white
        }
        views.setTextViewText(R.id.anthos_widget_frequency_level, state.frequencyLevel)
        views.setTextColor(R.id.anthos_widget_frequency_level, context.getColor(levelColorId))
        views.setTextViewText(R.id.anthos_widget_probability, state.probability)
        views.setViewVisibility(
            R.id.anthos_widget_probability,
            if (state.probability.isEmpty()) View.GONE else View.VISIBLE,
        )
    }

    private fun bindPlayPauseIcon(views: RemoteViews) {
        val icon = if (state.isPlaying) R.drawable.anthos_widget_ic_pause else R.drawable.anthos_widget_ic_play
        val label = if (state.isPlaying) R.string.anthos_widget_pause else R.string.anthos_widget_play
        views.setImageViewResource(R.id.anthos_widget_play_pause, icon)
        views.setContentDescription(R.id.anthos_widget_play_pause, context.getString(label))
    }

    /** A button that has nothing to do is faded and ignores the presses, once its light is over. */
    private fun bindButton(views: RemoteViews, button: WidgetButton, look: WidgetButtonLook) {
        val isLit = button.command == litCommand
        val isEnabled = isEnabled(button.command)
        val iconColorId = if (isLit) look.litIconColorId else look.iconColorId
        val iconAlpha = if (isLit || isEnabled) ENABLED_ALPHA else DISABLED_ALPHA

        views.setInt(button.viewId, "setBackgroundResource", if (isLit) look.litBackgroundId else look.backgroundId)
        views.setInt(button.viewId, "setColorFilter", context.getColor(iconColorId))
        views.setInt(button.viewId, "setImageAlpha", iconAlpha)
        views.setBoolean(button.viewId, "setEnabled", isEnabled)
        views.setOnClickPendingIntent(button.viewId, commandIntents[button.command])
    }

    private fun isEnabled(command: WidgetCommand): Boolean {
        return when (command) {
            WidgetCommand.PREVIOUS -> state.hasPrevious
            WidgetCommand.FREQUENCY_DOWN -> state.hasTrack && !state.isMinimumFrequency
            WidgetCommand.FREQUENCY_UP -> state.hasTrack && !state.isMaximumFrequency
            WidgetCommand.PLAY_PAUSE, WidgetCommand.NEXT -> true
        }
    }

    /** The user waits for the answer: Android delivers the press before the broadcasts of the background. */
    private fun buildCommandIntent(command: WidgetCommand): PendingIntent {
        val intent = Intent(context, WidgetActionReceiver::class.java)
            .setAction(command.action)
            .addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
        return PendingIntent.getBroadcast(context, command.requestCode, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private fun buildOpenApplicationIntent(): PendingIntent? {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        return PendingIntent.getActivity(context, OPEN_APPLICATION_REQUEST_CODE, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private companion object {
        /* The views that some sizes have no room for */
        val OPTIONAL_VIEW_IDS = setOf(
            R.id.anthos_widget_open_app,
            R.id.anthos_widget_cover,
            R.id.anthos_widget_artist,
            R.id.anthos_widget_frequency_line,
        )

        /* About four cells by one, the size of a new widget: some launchers do not tell its size at once */
        const val DEFAULT_WIDTH_DP = 276
        const val DEFAULT_HEIGHT_DP = 102

        /* The sentence that tells how to start is longer than most of the names of artists */
        const val DEFAULT_SUBTITLE_LINES = 2

        const val ENABLED_ALPHA = 255
        const val DISABLED_ALPHA = 80

        const val OPEN_APPLICATION_REQUEST_CODE = 100
    }
}
