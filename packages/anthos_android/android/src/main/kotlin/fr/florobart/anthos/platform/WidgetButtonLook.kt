package fr.florobart.anthos.platform

/** The background and the color of the icon of a button, at rest and when it is lit by a press. */
enum class WidgetButtonLook(
    val backgroundId: Int,
    val iconColorId: Int,
    val litBackgroundId: Int,
    val litIconColorId: Int,
) {
    /** A discreet disc. */
    NEUTRAL(
        backgroundId = R.drawable.anthos_widget_button_neutral,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_white_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),

    /** The disc that stands out from the others: "play" and "pause". */
    PLAY(
        backgroundId = R.drawable.anthos_widget_button_play,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_white_lit,
        litIconColorId = R.color.anthos_widget_magenta,
    ),

    FREQUENCY_DOWN(
        backgroundId = R.drawable.anthos_widget_button_down,
        iconColorId = R.color.anthos_widget_magenta,
        litBackgroundId = R.drawable.anthos_widget_button_down_lit,
        litIconColorId = R.color.anthos_widget_white,
    ),

    FREQUENCY_UP(
        backgroundId = R.drawable.anthos_widget_button_up,
        iconColorId = R.color.anthos_widget_cyan,
        litBackgroundId = R.drawable.anthos_widget_button_up_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),

    /** The whole left side of the widget. */
    SIDE_PREVIOUS(
        backgroundId = R.drawable.anthos_widget_button_side_previous,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_side_previous_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),

    /** The whole right side of the widget. */
    SIDE_NEXT(
        backgroundId = R.drawable.anthos_widget_button_side_next,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_side_next_lit,
        litIconColorId = R.color.anthos_widget_midnight,
    ),

    /** A disc on the cover. */
    ON_COVER(
        backgroundId = R.drawable.anthos_widget_button_cover,
        iconColorId = R.color.anthos_widget_white,
        litBackgroundId = R.drawable.anthos_widget_button_cover_lit,
        litIconColorId = R.color.anthos_widget_magenta,
    ),
}
