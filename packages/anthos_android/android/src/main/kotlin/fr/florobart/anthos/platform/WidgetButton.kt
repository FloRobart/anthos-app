package fr.florobart.anthos.platform

/** The buttons of the widget, with their look at rest and their look when they are lit by a press. */
enum class WidgetButton(
    val command: WidgetCommand,
    val viewId: Int,
    val backgroundId: Int,
    val iconColorId: Int,
    val litBackgroundId: Int,
    val litIconColorId: Int,
) {
    PREVIOUS(
        command = WidgetCommand.PREVIOUS,
        viewId = R.id.anthos_widget_previous,
        backgroundId = R.drawable.anthos_widget_button_neutral,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_white_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),
    PLAY_PAUSE(
        command = WidgetCommand.PLAY_PAUSE,
        viewId = R.id.anthos_widget_play_pause,
        backgroundId = R.drawable.anthos_widget_button_play,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_white_lit,
        litIconColorId = R.color.anthos_widget_magenta,
    ),
    NEXT(
        command = WidgetCommand.NEXT,
        viewId = R.id.anthos_widget_next,
        backgroundId = R.drawable.anthos_widget_button_neutral,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_white_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),
    FREQUENCY_DOWN(
        command = WidgetCommand.FREQUENCY_DOWN,
        viewId = R.id.anthos_widget_frequency_down,
        backgroundId = R.drawable.anthos_widget_button_down,
        iconColorId = R.color.anthos_widget_cyan,
        litBackgroundId = R.drawable.anthos_widget_button_down_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),
    FREQUENCY_UP(
        command = WidgetCommand.FREQUENCY_UP,
        viewId = R.id.anthos_widget_frequency_up,
        backgroundId = R.drawable.anthos_widget_button_up,
        iconColorId = R.color.anthos_widget_magenta,
        litBackgroundId = R.drawable.anthos_widget_button_up_lit,
        litIconColorId = R.color.anthos_widget_white,
    ),
}
