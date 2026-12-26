package fr.florobart.anthos.platform

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Receives the taps on the buttons of the widget: shows them at once, then sends them to the playback. */
class WidgetActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val command = WidgetCommand.fromAction(intent.action) ?: return
        val applicationContext = context.applicationContext
        WidgetPressFeedback.show(applicationContext, command)

        /* The command is executed later: until then, the receiver keeps the application alive. Android
           delivers the next press once this one is finished */
        val pendingResult = goAsync()
        MediaSessionCommandSender.send(applicationContext, WidgetPress(command) { pendingResult.finish() })
    }
}
