import 'package:flutter/material.dart';

import 'song_art_stub.dart'
    if (dart.library.io) 'song_art_io.dart'
    if (dart.library.html) 'song_art_stub.dart';

/// Album artwork from a cached file path, with a branded placeholder.
///
/// Uses a conditional import: file-based images on io platforms, a
/// placeholder on web (where there is no local file system).
class SongArt extends StatelessWidget {
  const SongArt({
    super.key,
    required this.artworkPath,
    this.size = 44,
    this.radius = 8,
  });

  final String? artworkPath;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = artworkPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: path == null ? const ArtPlaceholder() : artworkImage(path),
      ),
    );
  }
}
