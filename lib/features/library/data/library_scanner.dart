import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/song.dart';
import 'metadata_reader.dart';

/// Result of one scan pass.
class ScanResult {
  const ScanResult({
    required this.songs,
    required this.added,
    required this.removed,
  });

  final List<Song> songs;
  final int added;
  final int removed;
}

/// Recursively indexes audio files under the selected folders.
///
/// Deduplicates by resolved absolute path, drops entries for files that no
/// longer exist, and never throws for a single unreadable file.
class LibraryScanner {
  LibraryScanner({required this.artworkDir});

  /// Where extracted cover art is cached (app support directory).
  final Directory artworkDir;

  static const audioExtensions = {
    'mp3',
    'flac',
    'wav',
    'm4a',
    'aac',
    'ogg',
    'opus',
    'wma',
    'aiff',
    'aif',
  };

  /// Scans [folders] and reconciles against [previous].
  Future<ScanResult> scan(
    List<String> folders,
    List<Song> previous, {
    void Function(int found)? onProgress,
  }) async {
    final prevByPath = {for (final s in previous) s.path: s};
    final found = <String, Song>{};
    var visited = 0;

    for (final folder in folders) {
      final root = Directory(folder);
      if (!await root.exists()) continue;
      // Skip unreadable subdirectories instead of aborting the scan.
      final stream = root
          .list(recursive: true, followLinks: false)
          .handleError((Object _) {});
      await for (final entity in stream) {
        if (entity is! File) continue;
        final ext =
            p.extension(entity.path).replaceFirst('.', '').toLowerCase();
        if (!audioExtensions.contains(ext)) continue;
        final path = p.canonicalize(entity.path);
        if (found.containsKey(path)) continue; // duplicate across folders

        final cached = prevByPath[path];
        if (cached != null && await _stillValid(entity, cached)) {
          found[path] = cached;
        } else {
          found[path] = await _index(entity);
        }
        visited++;
        onProgress?.call(visited);
      }
    }

    final removed = prevByPath.keys.where((k) => !found.containsKey(k)).length;
    final songs = found.values.toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return ScanResult(
      songs: songs,
      added: songs.where((s) => !prevByPath.containsKey(s.path)).length,
      removed: removed,
    );
  }

  Future<bool> _stillValid(File file, Song cached) async {
    try {
      final modified = await file.lastModified();
      final added = cached.dateAdded;
      return added != null && !modified.isAfter(added);
    } on FileSystemException {
      return false;
    }
  }

  /// Indexes one file (used when the user picks individual files, which is
  /// the reliable path on Android where SAF folders are not dart:io paths).
  Future<Song> indexFile(String path) => _index(File(path));

  Future<Song> _index(File file) async {
    final tags = MetadataReader.read(file.path);
    final stat = await file.stat();
    String? artworkPath;
    final artwork = tags.artwork;
    if (artwork != null && artwork.isNotEmpty) {
      final ext = tags.artworkMime?.contains('png') == true ? 'png' : 'jpg';
      final out = File(p.join(
        artworkDir.path,
        'art_${file.path.hashCode.toUnsigned(32)}.$ext',
      ));
      try {
        await out.writeAsBytes(artwork, flush: true);
        artworkPath = out.path;
      } on FileSystemException {
        // Artwork is optional; keep going.
      }
    }

    final fallbackTitle = p.basenameWithoutExtension(file.path);
    return Song(
      id: p.canonicalize(file.path),
      path: file.path,
      title: tags.title ?? fallbackTitle,
      artist: tags.artist,
      album: tags.album,
      durationMs: tags.durationMs,
      artworkPath: artworkPath,
      format: p.extension(file.path).replaceFirst('.', '').toUpperCase(),
      dateAdded: stat.modified,
    );
  }
}
