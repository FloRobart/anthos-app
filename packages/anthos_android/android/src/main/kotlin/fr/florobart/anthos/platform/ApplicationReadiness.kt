package fr.florobart.anthos.platform

/**
 * Tells when the application executes the commands of the widget. When it is not running, a press
 * first starts its Flutter engine and reads the library, which takes a few seconds. To be used on the
 * main thread.
 */
object ApplicationReadiness {
    private val waitingActions = mutableListOf<() -> Unit>()
    private var isReady = false

    /** Runs [action] at once when the application is ready, otherwise as soon as it is. */
    fun runWhenReady(action: () -> Unit) {
        if (isReady) {
            action()
            return
        }

        waitingActions.add(action)
    }

    fun onReady() {
        isReady = true

        val actions = waitingActions.toList()
        waitingActions.clear()
        actions.forEach { action -> action() }
    }

    fun onStopped() {
        isReady = false
    }
}
