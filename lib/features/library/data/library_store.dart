import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/song.dart';

/// Local-first persistence for the library: selected folders + indexed songs.
///
/// SharedPreferences is used for now (matching the existing profile store);
/// the Phase 1 plan migrates structured data to Drift once the schema grows.
class LibraryStore {
  static const _foldersKey = 'library_folders_v1';
  static const _songsKey = 'library_songs_v1';

  Future<List<String>> loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_foldersKey) ?? const [];
  }

  Future<void> saveFolders(List<String> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_foldersKey, folders);
  }

  Future<List<Song>> loadSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_songsKey);
    if (raw == null) return const [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return [for (final m in list) Song.fromJson(m)];
  }

  Future<void> saveSongs(List<Song> songs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _songsKey,
      jsonEncode([for (final s in songs) s.toJson()]),
    );
  }
}
