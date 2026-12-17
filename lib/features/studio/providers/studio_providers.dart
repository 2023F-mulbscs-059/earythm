import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/sample_audio_player.dart';
import '../../../core/devices/audio_device.dart';
import '../../../core/devices/audio_route_service.dart';
import '../../profiles/data/device_profile_store.dart';
import '../../profiles/domain/device_profile.dart';

final audioRouteServiceProvider = Provider<AudioRouteService>(
  (ref) => AudioRouteService(),
);

final deviceProfileStoreProvider = Provider<DeviceProfileStore>(
  (ref) => DeviceProfileStore(),
);

final samplePlayerProvider = Provider<SampleAudioPlayer>((ref) {
  final player = SampleAudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

/// The currently detected output, refreshed on demand.
final activeDeviceProvider =
    FutureProvider.autoDispose<DetectedAudioDevice?>((ref) async {
  final service = ref.watch(audioRouteServiceProvider);
  return service.getActiveOutput();
});

/// Saved device profiles, reloaded after every write.
class DeviceProfilesNotifier extends AsyncNotifier<List<DeviceProfile>> {
  @override
  Future<List<DeviceProfile>> build() =>
      ref.read(deviceProfileStoreProvider).loadAll();

  Future<void> upsert(DeviceProfile profile) async {
    await ref.read(deviceProfileStoreProvider).upsert(profile);
    state = AsyncData(await ref.read(deviceProfileStoreProvider).loadAll());
  }

  Future<void> remove(String deviceKey) async {
    await ref.read(deviceProfileStoreProvider).remove(deviceKey);
    state = AsyncData(await ref.read(deviceProfileStoreProvider).loadAll());
  }
}

final deviceProfilesProvider =
    AsyncNotifierProvider<DeviceProfilesNotifier, List<DeviceProfile>>(
  DeviceProfilesNotifier.new,
);
