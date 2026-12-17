import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/utils/app_logger.dart';
import '../../player/domain/playback_controller.dart';
import '../domain/song.dart';
import '../data/library_scanner.dart';
import '../data/library_store.dart';

final libraryStoreProvider = Provider<LibraryStore>((ref) => LibraryStore());

final playbackControllerProvider = Provider<PlaybackController>((ref) {
  final controller = PlaybackController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// Scan progress: null when idle, otherwise the number of files indexed.
final scanProgressProvider = StateProvider<int?>((ref) => null);

class LibraryState {
  const LibraryState({
    this.songs = const [],
    this.folders = const [],
    this.scanning = false,
    this.lastMessage,
  });

  final List<Song> songs;
  final List<String> folders;
  final bool scanning;
  final String? lastMessage;

  LibraryState copyWith({
    List<Song>? songs,
    List<String>? folders,
    bool? scanning,
    String? lastMessage,
  }) =>
      LibraryState(
        songs: songs ?? this.songs,
        folders: folders ?? this.folders,
        scanning: scanning ?? this.scanning,
        lastMessage: lastMessage ?? this.lastMessage,
      );
}

class LibraryNotifier extends Notifier<LibraryState> {
  @override
  LibraryState build() {
    Future.microtask(_load);
    return const LibraryState();
  }

  Future<void> _load() async {
    final store = ref.read(libraryStoreProvider);
    state = state.copyWith(
      songs: await store.loadSongs(),
      folders: await store.loadFolders(),
    );
  }

  Future<void> addFolder(String folder) async {
    if (state.folders.contains(folder)) return;
    final folders = [...state.folders, folder];
    await ref.read(libraryStoreProvider).saveFolders(folders);
    state = state.copyWith(folders: folders);
    await rescan();
  }

  /// Indexes specific audio files the user picked.
  ///
  /// This is the reliable path on Android: the SAF picker returns files, not
  /// dart:io directory paths, so recursive folder scanning can come back
  /// empty there. Known paths are skipped, so re-picking never duplicates.
  Future<void> addFiles(List<String> paths) async {
    if (paths.isEmpty) return;
    state = state.copyWith(scanning: true, lastMessage: null);
    try {
      final support = await getApplicationSupportDirectory();
      final artworkDir = Directory(support.path)..createSync(recursive: true);
      final scanner = LibraryScanner(artworkDir: artworkDir);
      final byPath = {for (final s in state.songs) s.path: s};
      var added = 0;
      for (final path in paths) {
        if (byPath.containsKey(path)) continue;
        byPath[path] = await scanner.indexFile(path);
        added++;
      }
      final songs = byPath.values.toList()
        ..sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      await ref.read(libraryStoreProvider).saveSongs(songs);
      state = state.copyWith(
        songs: songs,
        scanning: false,
        lastMessage: added == 0
            ? 'Those files are already in your library.'
            : '$added files added · ${songs.length} total',
      );
    } catch (e, st) {
      AppLogger.error('Adding files failed', e, st);
      state = state.copyWith(
        scanning: false,
        lastMessage: 'Could not read those files.',
      );
    }
  }

  Future<void> removeFolder(String folder) async {
    final folders = state.folders.where((f) => f != folder).toList();
    await ref.read(libraryStoreProvider).saveFolders(folders);
    state = state.copyWith(folders: folders);
    await rescan();
  }

  /// Re-reads folders, reconciles the index, persists, and reports.
  Future<void> rescan() async {
    if (state.scanning) return;
    if (state.folders.isEmpty) {
      state = state.copyWith(
        lastMessage: 'Choose a music folder first.',
      );
      return;
    }
    state = state.copyWith(scanning: true, lastMessage: null);
    ref.read(scanProgressProvider.notifier).state = 0;
    try {
      final support = await getApplicationSupportDirectory();
      final artworkDir = Directory(support.path)..createSync(recursive: true);
      final scanner = LibraryScanner(artworkDir: artworkDir);
      final result = await scanner.scan(
        state.folders,
        state.songs,
        onProgress: (n) => ref.read(scanProgressProvider.notifier).state = n,
      );
      await ref.read(libraryStoreProvider).saveSongs(result.songs);
      state = state.copyWith(
        songs: result.songs,
        scanning: false,
        lastMessage: '${result.songs.length} songs · ${result.added} new · '
            '${result.removed} removed',
      );
    } catch (e, st) {
      AppLogger.error('Library scan failed', e, st);
      state = state.copyWith(
        scanning: false,
        lastMessage: 'Scan failed. Check folder access and try again.',
      );
    } finally {
      ref.read(scanProgressProvider.notifier).state = null;
    }
  }
}

final libraryProvider =
    NotifierProvider<LibraryNotifier, LibraryState>(LibraryNotifier.new);
