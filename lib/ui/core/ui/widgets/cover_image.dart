import 'dart:typed_data';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The cover of a track, square. A cover already in memory shows at once; the others show a
/// vinyl until they are read, so that a list never waits for its covers.
class CoverImage extends ConsumerStatefulWidget {
  const CoverImage({
    super.key,
    required this.track,
    required this.dimension,
    this.size = CoverSize.small,
    this.borderRadius = 10,
  });

  final Track? track;
  final double dimension;
  final CoverSize size;
  final double borderRadius;

  @override
  ConsumerState<CoverImage> createState() => _CoverImageState();
}

class _CoverImageState extends ConsumerState<CoverImage> {
  Uint8List? _cover;
  String? _loadedFingerprint;

  @override
  void initState() {
    super.initState();
    _readCover();
  }

  @override
  void didUpdateWidget(CoverImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    final hasChanged =
        oldWidget.track?.fingerprint != widget.track?.fingerprint ||
        oldWidget.size != widget.size;
    if (hasChanged) _readCover();
  }

  /// Reads the cover from memory at once, or loads it.
  void _readCover() {
    final track = widget.track;
    _loadedFingerprint = track?.fingerprint;
    if (track == null) {
      _cover = null;
      return;
    }

    final coverRepository = ref.read(coverRepositoryProvider);
    final cachedCover = coverRepository.readCachedCover(track, widget.size);
    _cover = cachedCover == null || cachedCover.isEmpty ? null : cachedCover;
    if (cachedCover != null) return;

    _loadCover(coverRepository, track);
  }

  Future<void> _loadCover(CoverRepository coverRepository, Track track) async {
    final canStream = ref.read(playableLibraryProvider).canStream;
    final cover = await coverRepository.loadCover(
      track,
      widget.size,
      canStream: canStream,
    );
    if (!mounted || _loadedFingerprint != track.fingerprint) return;

    setState(() => _cover = cover);
  }

  @override
  Widget build(BuildContext context) {
    final cover = _cover;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox.square(
        dimension: widget.dimension,
        child: cover == null
            ? _CoverPlaceholder(dimension: widget.dimension)
            : Image.memory(
                cover,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                cacheWidth: (widget.dimension * pixelRatio).round(),
                errorBuilder: (_, _, _) =>
                    _CoverPlaceholder(dimension: widget.dimension),
              ),
      ),
    );
  }
}

/// A vinyl on the colors of the charter, for the tracks without cover.
class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.dimension});

  final double dimension;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AnthosColors.coverPlaceholderGradient,
      ),
      child: Icon(
        Icons.album_rounded,
        size: dimension * 0.5,
        color: AnthosColors.lilac.withValues(alpha: 0.7),
      ),
    );
  }
}
