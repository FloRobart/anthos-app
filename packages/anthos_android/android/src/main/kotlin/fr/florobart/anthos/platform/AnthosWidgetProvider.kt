package fr.florobart.anthos.platform

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle

/**
 * The resizable home screen widget: the current track with its cover, previous, play and pause, next,
 * and the frequency of the track. Its buttons act on the playback without opening the application.
 */
class AnthosWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        drawWidgets(context, appWidgetManager, appWidgetIds)
    }

    /** The user resized the widget: on Android 11 and older, the layout that fits is chosen here. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        drawWidgets(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    companion object {
        /**
         * Draws every widget of Anthos again, with the last state and the last cover sent by Flutter.
         * While a cover is being prepared, nothing is drawn: it calls this function once it is ready,
         * a few milliseconds later.
         */
        fun updateAllWidgets(context: Context) {
            if (WidgetCoverStore.isPreparingCover) return

            val appWidgetManager = AppWidgetManager.getInstance(context)
            val provider = ComponentName(context, AnthosWidgetProvider::class.java)
            drawWidgets(context, appWidgetManager, appWidgetManager.getAppWidgetIds(provider))
        }

        private fun drawWidgets(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
            if (appWidgetIds.isEmpty()) return

            val state = WidgetStateStore.read(context)
            val viewsBuilder = WidgetViewsBuilder(
                context = context,
                state = state,
                cover = WidgetCoverStore.read(context, state.trackKey),
                litCommand = WidgetPressFeedback.litCommand,
            )
            for (appWidgetId in appWidgetIds) {
                val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
                appWidgetManager.updateAppWidget(appWidgetId, viewsBuilder.build(options))
            }
        }
    }
}
