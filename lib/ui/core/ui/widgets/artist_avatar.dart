import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:flutter/material.dart';

/// The round picture of an artist: its initial on the gradient of the charter.
class ArtistAvatar extends StatelessWidget {
  const ArtistAvatar({super.key, required this.name, required this.dimension});

  final String? name;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    final initial = name == null || name.isEmpty
        ? '?'
        : name.characters.first.toUpperCase();

    return Container(
      width: dimension,
      height: dimension,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AnthosColors.lilac, AnthosColors.magenta],
        ),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: AnthosColors.white,
          fontWeight: FontWeight.w600,
          fontSize: dimension * 0.42,
        ),
      ),
    );
  }
}
