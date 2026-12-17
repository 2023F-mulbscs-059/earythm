import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../utils/app_logger.dart';
import 'audio_device.dart';

/// Detects the active audio output route.
///
/// Android and iOS answers come from the native side of the
/// `earythm/audio_route` channel (AudioManager.getDevices /
/// AVAudioSession.currentRoute). Desktop has no comparable API, so it
/// reports a system output honestly instead of guessing a headphone model.
class AudioRouteService {
  static const _channel = MethodChannel('earythm/audio_route');

  Future<DetectedAudioDevice?> getActiveOutput() async {
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getActiveOutput',
      );
      if (raw != null) {
        return DetectedAudioDevice.fromJson(
          raw.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
    } on MissingPluginException {
      // Native handler not wired on this platform/run.
    } on PlatformException catch (e) {
      AppLogger.warning('Audio route detection failed', e);
    }

    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      return const DetectedAudioDevice(
        name: 'System default output',
        category: OutputCategory.unknown,
        connection: OutputConnection.unknown,
      );
    }
    return null;
  }
}

/// Listens for output route changes (headphones plugged in/unplugged).
///
/// The native side reports changes on the same channel; on platforms
/// without a native handler this stream simply never emits, and the UI
/// falls back to manual refresh.
class AudioRouteChanges {
  AudioRouteChanges() {
    _channel.setMethodCallHandler(_onCall);
  }

  static const _channel = MethodChannel('earythm/audio_route');
  final _controller = StreamController<DetectedAudioDevice>.broadcast();

  Stream<DetectedAudioDevice> get stream => _controller.stream;

  Future<void> _onCall(MethodCall call) async {
    if (call.method != 'routeChanged') return;
    final raw = call.arguments as Map<dynamic, dynamic>?;
    if (raw == null) return;
    _controller.add(
      DetectedAudioDevice.fromJson(
        raw.map((k, v) => MapEntry(k.toString(), v)),
      ),
    );
  }

  /// Subscribes natively to AudioManager.AudioDeviceCallback (Android) or
  /// AVAudioSession.routeChangeNotification (iOS). No-op without a handler.
  Future<void> start() async {
    try {
      await _channel.invokeMethod<void>('startWatching');
    } on MissingPluginException {
      // Unsupported platform: manual refresh only.
    } on PlatformException catch (e) {
      AppLogger.warning('Route watching unavailable', e);
    }
  }

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _controller.close();
  }
}
