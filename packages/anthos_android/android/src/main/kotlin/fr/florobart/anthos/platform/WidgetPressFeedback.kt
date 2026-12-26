package fr.florobart.anthos.platform

import android.content.Context
import android.os.Handler
import android.os.Looper

/**
 * Lights the button of the widget that the user has just pressed, until the application has done what
 * it asks. Android only shows the press itself, and the application may need seconds to start: without
 * the light, nothing would tell the user that their press counted. To be used on the main thread.
 */
object WidgetPressFeedback {
    /* Long enough to see it once the finger is lifted, and the new frequency with it */
    private const val LIT_DURATION_MILLISECONDS = 900L

    /* The light never stays on when the application does not start */
    private const val MAXIMUM_LIT_DURATION_MILLISECONDS = 8000L

    private val handler = Handler(Looper.getMainLooper())

    /** The command whose button is lit, null when none is. */
    var litCommand: WidgetCommand? = null
        private set

    fun show(context: Context, command: WidgetCommand) {
        if (command != litCommand) {
            litCommand = command
            AnthosWidgetProvider.updateAllWidgets(context)
        }

        hideAfter(context, MAXIMUM_LIT_DURATION_MILLISECONDS)
        ApplicationReadiness.runWhenReady { hideAfter(context, LIT_DURATION_MILLISECONDS) }
    }

    /** Replaces the end planned before: pressed several times in a row, the button stays lit. */
    private fun hideAfter(context: Context, delay: Long) {
        handler.removeCallbacksAndMessages(null)
        handler.postDelayed({ hide(context) }, delay)
    }

    private fun hide(context: Context) {
        litCommand = null
        AnthosWidgetProvider.updateAllWidgets(context)
    }
}
