/// One indexed audio track. Immutable; persisted as JSON (local only).
class Song {
  const Song({
    required this.id,
    required this.path,
    required this.title,
    this.artist,
    this.album,
    this.durationMs,
    this.artworkPath,
    this.format,
    this.dateAdded,
  });

  final String id;

  /// Absolute file path (desktop) or MediaStore path (Android).
  final String path;
  final String title;
  final String? artist;
  final String? album;
  final int? durationMs;

  /// Cached artwork file, if one was extracted.
  final String? artworkPath;
  final String? format;
  final DateTime? dateAdded;

  String get subtitle => [artist, album]
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .join(' · ');

  String get durationLabel {
    final ms = durationMs;
    if (ms == null || ms <= 0) return '--:--';
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Song copyWith({int? durationMs, String? artworkPath, String? title}) => Song(
        id: id,
        path: path,
        title: title ?? this.title,
        artist: artist,
        album: album,
        durationMs: durationMs ?? this.durationMs,
        artworkPath: artworkPath ?? this.artworkPath,
        format: format,
        dateAdded: dateAdded,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'title': title,
        'artist': artist,
        'album': album,
        'durationMs': durationMs,
        'artworkPath': artworkPath,
        'format': format,
        'dateAdded': dateAdded?.millisecondsSinceEpoch,
      };

  static Song fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as String,
        path: json['path'] as String,
        title: json['title'] as String,
        artist: json['artist'] as String?,
        album: json['album'] as String?,
        durationMs: json['durationMs'] as int?,
        artworkPath: json['artworkPath'] as String?,
        format: json['format'] as String?,
        dateAdded: json['dateAdded'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(json['dateAdded'] as int),
      );
}
