import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:flutter/material.dart';

/* The fonts of the charter: Inter for the texts, and for the titles until Outfit is added */
const String _bodyFontFamily = 'Inter';
const FontWeight _titleWeight = FontWeight.w600;

/* The same light on every kind of button during a press */
const WidgetStateProperty<Color?> _pressOverlay = WidgetStateProperty.fromMap({
  WidgetState.pressed: AnthosColors.pressHighlight,
});

/// The theme of the application: dark, on the midnight blue of the charter.
abstract final class AppTheme {
  static ThemeData build() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AnthosColors.magenta,
      onPrimary: AnthosColors.white,
      primaryContainer: Color(0xFF5C1236),
      onPrimaryContainer: Color(0xFFFFD9E2),
      secondary: AnthosColors.cyan,
      onSecondary: AnthosColors.midnight,
      secondaryContainer: Color(0xFF0E4A55),
      onSecondaryContainer: Color(0xFFB8F5FF),
      tertiary: AnthosColors.lilac,
      onTertiary: AnthosColors.midnight,
      error: AnthosColors.coral,
      onError: AnthosColors.midnight,
      surface: AnthosColors.midnight,
      onSurface: AnthosColors.white,
      onSurfaceVariant: AnthosColors.mutedText,
      surfaceContainerLowest: AnthosColors.surfaceLowest,
      surfaceContainerLow: AnthosColors.surfaceLow,
      surfaceContainer: AnthosColors.surface,
      surfaceContainerHigh: AnthosColors.surfaceHigh,
      surfaceContainerHighest: AnthosColors.surfaceHighest,
      outline: AnthosColors.outline,
      outlineVariant: AnthosColors.outlineVariant,
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: _bodyFontFamily,
      scaffoldBackgroundColor: AnthosColors.midnight,
    );

    return baseTheme.copyWith(
      textTheme: _buildTextTheme(baseTheme.textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: AnthosColors.midnight,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _bodyFontFamily,
          fontWeight: _titleWeight,
          fontSize: 22,
          color: AnthosColors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AnthosColors.surfaceLow,
        indicatorColor: AnthosColors.magenta.withValues(alpha: 0.22),
        height: 68,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: _titleWeight),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AnthosColors.surfaceLow,
        indicatorColor: AnthosColors.magenta.withValues(alpha: 0.22),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AnthosColors.magenta,
        inactiveTrackColor: AnthosColors.outlineVariant,
        thumbColor: AnthosColors.white,
        overlayColor: Color(0x33FF2E74),
        trackHeight: 4,
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(overlayColor: _pressOverlay),
      ),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(overlayColor: _pressOverlay),
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        style: ButtonStyle(overlayColor: _pressOverlay),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: _titleWeight, fontSize: 15),
        ).copyWith(overlayColor: _pressOverlay),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AnthosColors.magenta,
          foregroundColor: AnthosColors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: _titleWeight, fontSize: 15),
        ).copyWith(overlayColor: _pressOverlay),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AnthosColors.surfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        color: AnthosColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AnthosColors.surfaceLow,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AnthosColors.surfaceHigh,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AnthosColors.surfaceHighest,
        contentTextStyle: TextStyle(color: AnthosColors.white),
      ),
      popupMenuTheme: const PopupMenuThemeData(color: AnthosColors.surfaceHigh),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AnthosColors.magenta,
        linearTrackColor: AnthosColors.outlineVariant,
      ),
      listTileTheme: const ListTileThemeData(iconColor: AnthosColors.mutedText),
      dividerTheme: const DividerThemeData(color: AnthosColors.outlineVariant),
    );
  }

  static TextTheme _buildTextTheme(TextTheme textTheme) {
    const titleStyle = TextStyle(fontWeight: _titleWeight, letterSpacing: -0.2);

    return textTheme.copyWith(
      displaySmall: textTheme.displaySmall?.merge(titleStyle),
      headlineLarge: textTheme.headlineLarge?.merge(titleStyle),
      headlineMedium: textTheme.headlineMedium?.merge(titleStyle),
      headlineSmall: textTheme.headlineSmall?.merge(titleStyle),
      titleLarge: textTheme.titleLarge?.merge(titleStyle),
      titleMedium: textTheme.titleMedium?.merge(titleStyle),
    );
  }
}
