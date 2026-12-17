import '../../../core/devices/audio_device.dart';
import '../../calibration/domain/sound_id_engine.dart';

/// A saved calibration for one audio output device.
class DeviceProfile {
  const DeviceProfile({
    required this.id,
    required this.deviceKey,
    required this.deviceName,
    required this.category,
    required this.connection,
    required this.soundId,
    required this.createdAt,
    this.activeEffectId = 'signature',
  });

  final String id;
  final String deviceKey;
  final String deviceName;
  final OutputCategory category;
  final OutputConnection connection;
  final SoundIdResult soundId;
  final DateTime createdAt;
  final String activeEffectId;

  DeviceProfile copyWith({String? activeEffectId, SoundIdResult? soundId}) =>
      DeviceProfile(
        id: id,
        deviceKey: deviceKey,
        deviceName: deviceName,
        category: category,
        connection: connection,
        soundId: soundId ?? this.soundId,
        createdAt: createdAt,
        activeEffectId: activeEffectId ?? this.activeEffectId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'deviceKey': deviceKey,
        'deviceName': deviceName,
        'category': category.name,
        'connection': connection.name,
        'soundId': soundId.toJson(),
        'createdAt': createdAt.millisecondsSinceEpoch,
        'activeEffectId': activeEffectId,
      };

  static DeviceProfile fromJson(Map<String, dynamic> json) => DeviceProfile(
        id: json['id'] as String,
        deviceKey: json['deviceKey'] as String,
        deviceName: json['deviceName'] as String,
        category: OutputCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => OutputCategory.unknown,
        ),
        connection: OutputConnection.values.firstWhere(
          (c) => c.name == json['connection'],
          orElse: () => OutputConnection.unknown,
        ),
        soundId: SoundIdResult.fromJson(
          (json['soundId'] as Map).cast<String, dynamic>(),
        ),
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        activeEffectId: json['activeEffectId'] as String? ?? 'signature',
      );
}
