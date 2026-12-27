package fr.florobart.anthos.platform

/**
 * The buttons of the widget. [sideButtonsLook] is their look on the layouts where "previous" and
 * "next" fill the sides of the widget, [look] is the one on every other layout.
 */
enum class WidgetButton(
    val command: WidgetCommand,
    val viewId: Int,
    private val look: WidgetButtonLook,
    private val sideButtonsLook: WidgetButtonLook = look,
) {
    PREVIOUS(
        command = WidgetCommand.PREVIOUS,
        viewId = R.id.anthos_widget_previous,
        look = WidgetButtonLook.NEUTRAL,
        sideButtonsLook = WidgetButtonLook.SIDE_PREVIOUS,
    ),
    PLAY_PAUSE(
        command = WidgetCommand.PLAY_PAUSE,
        viewId = R.id.anthos_widget_play_pause,
        look = WidgetButtonLook.PLAY,
        sideButtonsLook = WidgetButtonLook.ON_COVER,
    ),
    NEXT(
        command = WidgetCommand.NEXT,
        viewId = R.id.anthos_widget_next,
        look = WidgetButtonLook.NEUTRAL,
        sideButtonsLook = WidgetButtonLook.SIDE_NEXT,
    ),
    FREQUENCY_DOWN(
        command = WidgetCommand.FREQUENCY_DOWN,
        viewId = R.id.anthos_widget_frequency_down,
        look = WidgetButtonLook.FREQUENCY_DOWN,
    ),
    FREQUENCY_UP(
        command = WidgetCommand.FREQUENCY_UP,
        viewId = R.id.anthos_widget_frequency_up,
        look = WidgetButtonLook.FREQUENCY_UP,
    );

    fun findLook(layout: WidgetLayout): WidgetButtonLook {
        return if (layout.hasSideButtons) sideButtonsLook else look
    }
}
