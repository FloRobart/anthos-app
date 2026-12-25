package fr.florobart.anthos.platform

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle

/**
 * The resizable home screen widget: play and pause, next track, and the frequency of the current
 * track. Its buttons act on the playback without opening the application.
 */
class AnthosWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        val state = WidgetStateStore.read(context)
        for (appWidgetId in appWidgetIds) {
            drawWidget(context, appWidgetManager, appWidgetId, state)
        }
    }

    /** The user resized the widget: on Android 11 and older, the layout that fits is chosen here. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        drawWidget(context, appWidgetManager, appWidgetId, WidgetStateStore.read(context))
    }

    companion object {
        /** Draws every widget of Anthos again, with the last state sent by Flutter. */
        fun updateAllWidgets(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val provider = ComponentName(context, AnthosWidgetProvider::class.java)
            val state = WidgetStateStore.read(context)
            for (appWidgetId in appWidgetManager.getAppWidgetIds(provider)) {
                drawWidget(context, appWidgetManager, appWidgetId, state)
            }
        }

        private fun drawWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            state: WidgetState,
        ) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val views = WidgetViewsBuilder(context, state).build(options)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
