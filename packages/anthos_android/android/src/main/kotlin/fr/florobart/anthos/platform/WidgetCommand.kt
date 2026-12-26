package fr.florobart.anthos.platform

/** The commands of the buttons of the widget. */
enum class WidgetCommand(val action: String, val requestCode: Int) {
    PLAY_PAUSE("fr.florobart.anthos.widget.PLAY_PAUSE", 1),
    NEXT("fr.florobart.anthos.widget.NEXT", 2),
    FREQUENCY_UP("fr.florobart.anthos.widget.FREQUENCY_UP", 3),
    FREQUENCY_DOWN("fr.florobart.anthos.widget.FREQUENCY_DOWN", 4),
    PREVIOUS("fr.florobart.anthos.widget.PREVIOUS", 5);

    companion object {
        fun fromAction(action: String?): WidgetCommand? = entries.firstOrNull { it.action == action }
    }
}
