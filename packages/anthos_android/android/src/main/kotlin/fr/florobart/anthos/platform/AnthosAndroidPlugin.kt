package fr.florobart.anthos.platform

import android.content.Context
import android.net.ConnectivityManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Entry point of the Android features of Anthos. Flutter registers it in every engine, including
 * the one audio_service starts without any screen when the widget or Android Auto starts the playback.
 */
class AnthosAndroidPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    /* The reads of the MediaStore and of the covers take time: threads of their own, so that the
       screens of the application never wait for them. Two threads, so that a long read of the
       MediaStore does not delay the covers of the screen */
    private val backgroundExecutor: ExecutorService = Executors.newFixedThreadPool(BACKGROUND_THREAD_COUNT)
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        backgroundExecutor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "readAudioFiles" -> runInBackground(result) { MediaStoreReader(context).readAudioFilesAsJson() }
            "readCover" -> readCover(call, result)
            "updateWidget" -> updateWidget(call, result)
            "isActiveNetworkMetered" -> result.success(isActiveNetworkMetered())
            else -> result.notImplemented()
        }
    }

    private fun readCover(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val maxSize = call.argument<Int>("maxSize")
        if (path == null || maxSize == null) {
            result.error("invalid_arguments", "path and maxSize are required", null)
            return
        }

        runInBackground(result) { CoverReader.readCover(path, maxSize) }
    }

    private fun updateWidget(call: MethodCall, result: MethodChannel.Result) {
        WidgetStateStore.save(context, WidgetState.fromArguments(call))
        AnthosWidgetProvider.updateAllWidgets(context)
        result.success(null)
    }

    /**
     * Whether the current network is paid by the amount of data, like the mobile data: the transfers
     * of music files wait for a Wi-Fi network then, unless the user allows them. Without any
     * network, it counts as metered.
     */
    private fun isActiveNetworkMetered(): Boolean {
        val connectivityManager = context.getSystemService(ConnectivityManager::class.java)
        return connectivityManager?.isActiveNetworkMetered ?: true
    }

    /** Runs [work] on a background thread, then gives its value or its error to Flutter on the main thread. */
    private fun runInBackground(result: MethodChannel.Result, work: () -> Any?) {
        backgroundExecutor.execute {
            try {
                val value = work()
                mainHandler.post { result.success(value) }
            } catch (error: Exception) {
                mainHandler.post { result.error("platform_error", error.message, null) }
            }
        }
    }

    private companion object {
        const val CHANNEL_NAME = "fr.florobart.anthos/android"
        const val BACKGROUND_THREAD_COUNT = 2
    }
}
