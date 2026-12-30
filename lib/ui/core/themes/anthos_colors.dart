import 'package:flutter/material.dart';

/// The colors of the graphic charter of Anthos, and the surfaces made from them.
abstract final class AnthosColors {
  /* Charter */
  static const Color midnight = Color(0xFF120B24);
  static const Color magenta = Color(0xFFFF2E74);
  static const Color coral = Color(0xFFFF6A3D);
  static const Color cyan = Color(0xFF22E8FF);
  static const Color lilac = Color(0xFFA378FF);
  static const Color white = Color(0xFFFFFFFF);

  /* Surfaces: the midnight blue, lighter and lighter */
  static const Color surfaceLowest = Color(0xFF0C0719);
  static const Color surfaceLow = Color(0xFF170F2E);
  static const Color surface = Color(0xFF1C1336);
  static const Color surfaceHigh = Color(0xFF241940);
  static const Color surfaceHighest = Color(0xFF2D204D);

  /* Texts and lines on the surfaces */
  static const Color mutedText = Color(0xFFBDB3DB);
  static const Color outline = Color(0xFF4A3D74);
  static const Color outlineVariant = Color(0xFF2E2350);

  /// The light on a button during a press. The one of Material, three times weaker, hardly shows
  /// on the midnight blue: the user would not know whether their press counted.
  static const Color pressHighlight = Color(0x4DFFFFFF);

  /// Behind a selected track: the lilac, translucent.
  static const Color selectedTrack = Color(0x33A378FF);

  /// The gradient of the logo, on the main buttons.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [magenta, coral],
  );

  /// The gradient of the covers that are missing.
  static const LinearGradient coverPlaceholderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceHighest, surfaceLow],
  );

  /// More frequent: never the magenta, a red that would make the "+" look like a negative action.
  static const Color frequencyUp = cyan;

  /// Less frequent: the opposite of the "+".
  static const Color frequencyDown = magenta;
}
