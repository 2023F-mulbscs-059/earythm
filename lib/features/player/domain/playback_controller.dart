import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../../library/domain/song.dart';

/// Queue + transport for the music library.
///
/// The player itself is `audioplayers` (ExoPlayer on Android, AVPlayer on
/// iOS, GStreamer on Linux, WebAudio on web). DSP shaping of real tracks is
/// layered on top by the native EQ chain in a later milestone; the Studio's
/// rendered previews already apply the same biquad math in Dart.
class PlaybackController {
  PlaybackController() {
    _player.onPositionChanged.listen((pos) {
      _position = pos;
      _notify();
    });
    _player.onDurationChanged.listen((d) {
      _duration = d;
      _notify();
    });
    _player.onPlayerComplete.listen((_) {
      next();
    });
  }

  final AudioPlayer _player = AudioPlayer();
  final _controller = StreamController<void>.broadcast();

  List<Song> _queue = const [];
  int _index = -1;
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  Stream<void> get changes => _controller.stream;
  Song? get current =>
      _index >= 0 && _index < _queue.length ? _queue[_index] : null;
  List<Song> get queue => _queue;
  bool get playing => _playing;
  Duration get position => _position;
  Duration get duration => _duration;

  void _notify() => _controller.add(null);

  /// Starts [songs] at [startIndex] (shuffled order if [shuffle]).
  Future<void> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
  }) async {
    if (songs.isEmpty) return;
    _queue = shuffle ? (List<Song>.of(songs)..shuffle()) : List<Song>.of(songs);
    _index = shuffle ? 0 : startIndex.clamp(0, songs.length - 1);
    await _playCurrent();
  }

  Future<void> _playCurrent() async {
    final song = current;
    if (song == null) return;
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(song.path));
      _playing = true;
    } on Exception {
      _playing = false;
    }
    _notify();
  }

  Future<void> togglePlayPause() async {
    if (current == null) return;
    if (_playing) {
      await _player.pause();
    } else {
      await _player.resume();
    }
    _playing = !_playing;
    _notify();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
    _position = position;
    _notify();
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    _index = (_index + 1) % _queue.length;
    await _playCurrent();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    // Standard behavior: restart the track unless near the start.
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    _index = (_index - 1 + _queue.length) % _queue.length;
    await _playCurrent();
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _controller.close();
  }
}
