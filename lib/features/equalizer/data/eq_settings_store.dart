import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Active EQ selection and user-defined curves, persisted locally.
///
/// [presetId] is a built-in id or `custom:<name>`; [gains] is the curve
/// currently applied, so the app restores exactly what the user heard.
class EqSettings {
  const EqSettings({
    this.presetId = 'flat',
    this.gains = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.customCurves = const {},
  });

  final String presetId;
  final List<double> gains;

  /// User-saved curves: name -> 10 gains.
  final Map<String, List<double>> customCurves;

  EqSettings copyWith({
    String? presetId,
    List<double>? gains,
    Map<String, List<double>>? customCurves,
  }) =>
      EqSettings(
        presetId: presetId ?? this.presetId,
        gains: gains ?? this.gains,
        customCurves: customCurves ?? this.customCurves,
      );
}

class EqSettingsStore {
  static const _key = 'eq_settings_v1';

  Future<EqSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const EqSettings();
    final json = (jsonDecode(raw) as Map).cast<String, dynamic>();
    return EqSettings(
      presetId: json['presetId'] as String? ?? 'flat',
      gains: [
        for (final g in (json['gains'] as List? ?? [])) (g as num).toDouble(),
      ],
      customCurves: {
        for (final e in (json['customCurves'] as Map? ?? {}).entries)
          e.key.toString(): [
            for (final g in e.value as List) (g as num).toDouble(),
          ],
      },
    );
  }

  Future<void> save(EqSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'presetId': settings.presetId,
        'gains': settings.gains,
        'customCurves': settings.customCurves,
      }),
    );
  }
}

final eqSettingsStoreProvider = Provider<EqSettingsStore>(
  (ref) => EqSettingsStore(),
);

class EqSettingsNotifier extends AsyncNotifier<EqSettings> {
  @override
  Future<EqSettings> build() => ref.read(eqSettingsStoreProvider).load();

  Future<void> apply(String presetId, List<double> gains) async {
    final next = (state.value ?? const EqSettings())
        .copyWith(presetId: presetId, gains: gains);
    state = AsyncData(next);
    await ref.read(eqSettingsStoreProvider).save(next);
  }

  Future<void> saveCustom(String name, List<double> gains) async {
    final current = state.value ?? const EqSettings();
    final curves = {...current.customCurves, name: gains};
    final next = current.copyWith(
      presetId: 'custom:$name',
      gains: gains,
      customCurves: curves,
    );
    state = AsyncData(next);
    await ref.read(eqSettingsStoreProvider).save(next);
  }

  Future<void> deleteCustom(String name) async {
    final current = state.value ?? const EqSettings();
    final curves = {...current.customCurves}..remove(name);
    final next = current.copyWith(
      customCurves: curves,
      presetId: current.presetId == 'custom:$name' ? 'flat' : current.presetId,
    );
    state = AsyncData(next);
    await ref.read(eqSettingsStoreProvider).save(next);
  }
}

final eqSettingsProvider =
    AsyncNotifierProvider<EqSettingsNotifier, EqSettings>(
  EqSettingsNotifier.new,
);
