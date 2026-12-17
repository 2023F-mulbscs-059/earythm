import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/device_profile.dart';

/// Local-first persistence for device profiles (no cloud, no account).
class DeviceProfileStore {
  static const _key = 'device_profiles_v1';

  Future<List<DeviceProfile>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return [for (final m in list) DeviceProfile.fromJson(m)];
  }

  Future<void> saveAll(List<DeviceProfile> profiles) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final p in profiles) p.toJson()]),
    );
  }

  Future<void> upsert(DeviceProfile profile) async {
    final all = await loadAll();
    final next = [
      for (final p in all)
        if (p.deviceKey != profile.deviceKey) p,
      profile,
    ];
    await saveAll(next);
  }

  Future<void> remove(String deviceKey) async {
    final all = await loadAll();
    await saveAll([
      for (final p in all)
        if (p.deviceKey != deviceKey) p,
    ]);
  }
}
