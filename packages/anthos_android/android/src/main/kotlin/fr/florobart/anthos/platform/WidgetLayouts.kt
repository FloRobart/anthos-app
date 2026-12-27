package fr.florobart.anthos.platform

/**
 * One of the looks of the widget, used from [minWidth] × [minHeight] dp. The views of [hiddenViewIds]
 * have no room at this size. With [hasSideButtons], "previous" and "next" fill the sides of the widget,
 * and "play" is on the cover.
 */
class WidgetLayout(
    val minWidth: Float,
    val minHeight: Float,
    val layoutId: Int,
    val hiddenViewIds: Set<Int> = emptySet(),
    val hasSideButtons: Boolean = false,
)

/**
 * The looks of the widget, from a single line of buttons to the large cover. [fontScale] is the size
 * of the texts chosen in the settings of Android: with large texts, a layout needs more height.
 */
class WidgetLayouts(fontScale: Float) {

    /* Each height is the one of the buttons and of the margins, plus the one of the texts */
    private val compactWithFrequencyHeight = 40f + 20f * fontScale
    private val narrowHeight = 54f + 30f * fontScale
    private val narrowWithCoverHeight = 110f + 58f * fontScale
    private val wideWithTitleHeight = 10f + 48f * fontScale
    private val wideHeight = 10f + 64f * fontScale
    private val largeHeight = 126f + 56f * fontScale
    private val extraLargeHeight = 244f + 46f * fontScale

    /** At most 16 looks: Android refuses more. */
    val all: List<WidgetLayout> = listOf(
        /* About two cells wide on a small phone: "−", play and "+" */
        WidgetLayout(
            minWidth = COMPACT_WIDTH,
            minHeight = LOWEST_HEIGHT,
            layoutId = R.layout.anthos_widget_compact,
            hiddenViewIds = setOf(R.id.anthos_widget_frequency_line),
        ),
        WidgetLayout(COMPACT_WIDTH, compactWithFrequencyHeight, R.layout.anthos_widget_compact),

        /* Two or three cells wide: the five buttons on two lines */
        WidgetLayout(
            minWidth = NARROW_WIDTH,
            minHeight = narrowHeight,
            layoutId = R.layout.anthos_widget_narrow,
            hiddenViewIds = setOf(R.id.anthos_widget_open_app),
        ),
        WidgetLayout(NARROW_WIDTH, narrowWithCoverHeight, R.layout.anthos_widget_narrow),

        /* Four cells wide: "previous" and "next" on the sides of the track */
        WidgetLayout(
            minWidth = WIDE_WIDTH,
            minHeight = LOWEST_HEIGHT,
            layoutId = R.layout.anthos_widget_bar,
            hiddenViewIds = setOf(R.id.anthos_widget_open_app),
            hasSideButtons = true,
        ),
        WidgetLayout(
            minWidth = WIDE_WIDTH,
            minHeight = wideWithTitleHeight,
            layoutId = R.layout.anthos_widget_wide,
            hiddenViewIds = setOf(R.id.anthos_widget_artist),
            hasSideButtons = true,
        ),
        WidgetLayout(WIDE_WIDTH, wideHeight, R.layout.anthos_widget_wide, hasSideButtons = true),
        WidgetLayout(WIDE_WIDTH, largeHeight, R.layout.anthos_widget_large),
        WidgetLayout(WIDE_WIDTH, extraLargeHeight, R.layout.anthos_widget_extra_large),

        /* Five cells wide: a low widget has room for the texts beside the frequency */
        WidgetLayout(WIDEST_WIDTH, LOWEST_HEIGHT, R.layout.anthos_widget_bar, hasSideButtons = true),
        WidgetLayout(WIDEST_WIDTH, wideHeight, R.layout.anthos_widget_extra_wide, hasSideButtons = true),
        WidgetLayout(WIDEST_WIDTH, largeHeight, R.layout.anthos_widget_large),
        WidgetLayout(WIDEST_WIDTH, extraLargeHeight, R.layout.anthos_widget_extra_large),
    )

    /** The look that Android 12 would choose by itself: the closest to the size, among those that fit in it. */
    fun findClosest(width: Int, height: Int): WidgetLayout {
        val fittingLayouts = all.filter { it.minWidth <= width && it.minHeight <= height }
        return fittingLayouts.minByOrNull { computeSquaredDistance(it, width, height) } ?: all.first()
    }

    private fun computeSquaredDistance(layout: WidgetLayout, width: Int, height: Int): Float {
        val widthGap = width - layout.minWidth
        val heightGap = height - layout.minHeight
        return widthGap * widthGap + heightGap * heightGap
    }

    private companion object {
        const val COMPACT_WIDTH = 100f
        const val NARROW_WIDTH = 118f
        const val WIDE_WIDTH = 240f
        const val WIDEST_WIDTH = 340f

        const val LOWEST_HEIGHT = 40f
    }
}
