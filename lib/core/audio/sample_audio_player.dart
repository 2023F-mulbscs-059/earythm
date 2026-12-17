import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'wav_codec.dart';

/// Plays short rendered WAV samples for calibration and effect previews.
class SampleAudioPlayer {
  final AudioPlayer _player = AudioPlayer();
  File? _file;

  Future<void> playSamples(List<double> samples) async {
    final bytes = WavCodec.encode(samples);
    await _player.stop();

    // The web has no file system: play the WAV straight from memory.
    if (kIsWeb) {
      await _player.play(BytesSource(bytes));
      return;
    }

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'earythm_preview.wav'));
    await file.writeAsBytes(bytes, flush: true);
    _file = file;
    await _player.play(DeviceFileSource(file.path));
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() async {
    await _player.dispose();
    try {
      await _file?.delete();
    } on FileSystemException {
      // Temp file may already be gone; nothing to do.
    }
  }
}

/// Visible for testability: encode samples without touching disk.
Uint8List encodeSamples(List<double> samples) => WavCodec.encode(samples);
