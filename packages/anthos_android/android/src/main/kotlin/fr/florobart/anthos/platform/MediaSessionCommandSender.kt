package fr.florobart.anthos.platform

import android.content.ComponentName
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat

/**
 * A press on a button of the widget. [onFinished] is called once the application is ready to execute
 * its command, or when it cannot do it.
 */
class WidgetPress(val command: WidgetCommand, val onFinished: () -> Unit)

/**
 * Sends the presses on the widget to the media session of audio_service. When the application is not
 * running, connecting to the session starts the playback service and its Flutter engine, without any
 * screen: the widget never opens the application. To be used on the main thread.
 */
object MediaSessionCommandSender {
    private const val AUDIO_SERVICE_CLASS_NAME = "com.ryanheise.audioservice.AudioService"

    /* Names of the custom actions of the audio handler of the application */
    private const val CUSTOM_ACTION_FREQUENCY_UP = "frequency_up"
    private const val CUSTOM_ACTION_FREQUENCY_DOWN = "frequency_down"

    /* A broadcast receiver has about ten seconds before Android stops it */
    private const val MAXIMUM_WAIT_MILLISECONDS = 8000L

    /* Without music, the end of the connection stops the application: it has the time to execute the
       command and to save its result. The presses that follow each other share the connection: opening
       one for each would make them wait for each other */
    private const val CONNECTION_DURATION_MILLISECONDS = 1500L

    private val handler = Handler(Looper.getMainLooper())
    private val unfinishedPresses = mutableListOf<WidgetPress>()
    private var mediaBrowser: MediaBrowserCompat? = null
    private var controller: MediaControllerCompat? = null

    fun send(context: Context, press: WidgetPress) {
        unfinishedPresses.add(press)
        disconnectAfter(MAXIMUM_WAIT_MILLISECONDS)

        val openController = controller
        if (openController != null) {
            execute(press, openController)
            return
        }

        if (mediaBrowser == null) connect(context)
    }

    private fun connect(context: Context) {
        val connectionCallback = object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() = onSessionConnected(context)
            override fun onConnectionFailed() = disconnect()
            override fun onConnectionSuspended() = disconnect()
        }
        val audioService = ComponentName(context, AUDIO_SERVICE_CLASS_NAME)
        val newMediaBrowser = MediaBrowserCompat(context, audioService, connectionCallback, null)

        mediaBrowser = newMediaBrowser
        newMediaBrowser.connect()
    }

    private fun onSessionConnected(context: Context) {
        val sessionToken = mediaBrowser?.sessionToken ?: return
        val newController = MediaControllerCompat(context, sessionToken)

        controller = newController
        unfinishedPresses.toList().forEach { press -> execute(press, newController) }
    }

    private fun execute(press: WidgetPress, controller: MediaControllerCompat) {
        val controls = controller.transportControls
        when (press.command) {
            WidgetCommand.PLAY_PAUSE -> togglePlayback(controller)
            WidgetCommand.PREVIOUS -> controls.skipToPrevious()
            WidgetCommand.NEXT -> controls.skipToNext()
            WidgetCommand.FREQUENCY_UP -> controls.sendCustomAction(CUSTOM_ACTION_FREQUENCY_UP, null)
            WidgetCommand.FREQUENCY_DOWN -> controls.sendCustomAction(CUSTOM_ACTION_FREQUENCY_DOWN, null)
        }

        /* An application that is still starting executes the command once it is ready */
        ApplicationReadiness.runWhenReady {
            finish(press)
            disconnectAfter(CONNECTION_DURATION_MILLISECONDS)
        }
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

    /** Replaces the end planned before. */
    private fun disconnectAfter(delay: Long) {
        handler.removeCallbacksAndMessages(null)
        handler.postDelayed(::disconnect, delay)
    }

    private fun disconnect() {
        handler.removeCallbacksAndMessages(null)
        mediaBrowser?.disconnect()
        mediaBrowser = null
        controller = null
        unfinishedPresses.toList().forEach(::finish)
    }

    /** Finishes [press] only once: the application may become ready after the end of the connection. */
    private fun finish(press: WidgetPress) {
        if (unfinishedPresses.remove(press)) press.onFinished()
    }
}
