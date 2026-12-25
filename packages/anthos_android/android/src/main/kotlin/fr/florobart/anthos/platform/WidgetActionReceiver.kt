package fr.florobart.anthos.platform

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat

/**
 * Receives the taps on the buttons of the widget and sends them to the media session of
 * audio_service. When the application is not running, connecting to the session starts the
 * playback service and its Flutter engine, without any screen: the widget never opens the application.
 */
class WidgetActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val command = WidgetCommand.fromAction(intent.action) ?: return

        /* The connection to the session is asynchronous: the receiver stays alive until it ends */
        val pendingResult = goAsync()
        MediaSessionCommandSender(context.applicationContext, command) { pendingResult.finish() }.send()
    }
}

/** Connects to the media session of audio_service, sends one command to it, then disconnects. */
private class MediaSessionCommandSender(
    private val context: Context,
    private val command: WidgetCommand,
    private val onFinished: () -> Unit,
) {
    private val handler = Handler(Looper.getMainLooper())
    private var isFinished = false

    private val mediaBrowser = MediaBrowserCompat(
        context,
        ComponentName(context, AUDIO_SERVICE_CLASS_NAME),
        object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() = sendCommandToSession()
            override fun onConnectionFailed() = finish()
            override fun onConnectionSuspended() = finish()
        },
        null,
    )

    fun send() {
        mediaBrowser.connect()
        handler.postDelayed(::finish, CONNECTION_TIMEOUT_MILLISECONDS)
    }

    private fun sendCommandToSession() {
        val controller = MediaControllerCompat(context, mediaBrowser.sessionToken)
        val controls = controller.transportControls
        when (command) {
            WidgetCommand.PLAY_PAUSE -> togglePlayback(controller)
            WidgetCommand.NEXT -> controls.skipToNext()
            WidgetCommand.FREQUENCY_UP -> controls.sendCustomAction(CUSTOM_ACTION_FREQUENCY_UP, null)
            WidgetCommand.FREQUENCY_DOWN -> controls.sendCustomAction(CUSTOM_ACTION_FREQUENCY_DOWN, null)
        }

        /* The connection stays open a moment: a service that has just started still runs the
           Flutter engine that will execute the command */
        handler.removeCallbacksAndMessages(null)
        handler.postDelayed(::finish, DISCONNECTION_DELAY_MILLISECONDS)
    }

    private fun togglePlayback(controller: MediaControllerCompat) {
        val playbackState = controller.playbackState?.state
        val isPlaying = playbackState == PlaybackStateCompat.STATE_PLAYING ||
            playbackState == PlaybackStateCompat.STATE_BUFFERING
        if (isPlaying) {
            controller.transportControls.pause()
            return
        }

        controller.transportControls.play()
    }

    private fun finish() {
        if (isFinished) return
        isFinished = true

        handler.removeCallbacksAndMessages(null)
        mediaBrowser.disconnect()
        onFinished()
    }

    private companion object {
        const val AUDIO_SERVICE_CLASS_NAME = "com.ryanheise.audioservice.AudioService"

        /* Names of the custom actions of the audio handler of the application */
        const val CUSTOM_ACTION_FREQUENCY_UP = "frequency_up"
        const val CUSTOM_ACTION_FREQUENCY_DOWN = "frequency_down"

        /* A broadcast receiver has about ten seconds before Android stops it */
        const val CONNECTION_TIMEOUT_MILLISECONDS = 8000L
        const val DISCONNECTION_DELAY_MILLISECONDS = 1500L
    }
}
