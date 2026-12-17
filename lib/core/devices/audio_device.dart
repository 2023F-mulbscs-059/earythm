/// How the active output is connected.
enum OutputConnection { bluetooth, wired, usb, speaker, unknown }

/// What kind of listener device it is.
enum OutputCategory {
  bluetoothEarbuds,
  bluetoothHeadphones,
  wiredHeadphones,
  wiredHeadset,
  usbHeadphones,
  phoneSpeaker,
  unknown;

  String get label => switch (this) {
        OutputCategory.bluetoothEarbuds => 'Bluetooth earbuds',
        OutputCategory.bluetoothHeadphones => 'Bluetooth headphones',
        OutputCategory.wiredHeadphones => 'Wired headphones',
        OutputCategory.wiredHeadset => 'Wired headset',
        OutputCategory.usbHeadphones => 'USB audio',
        OutputCategory.phoneSpeaker => 'Phone speaker',
        OutputCategory.unknown => 'Audio output',
      };
}

/// The audio output the OS reports as active.
class DetectedAudioDevice {
  const DetectedAudioDevice({
    required this.name,
    required this.category,
    required this.connection,
    this.sampleRate,
  });

  final String name;
  final OutputCategory category;
  final OutputConnection connection;
  final int? sampleRate;

  /// Stable-ish key for matching saved profiles. Device names are the only
  /// reliable identifier the OS exposes, so this may collide between two
  /// identical models; the UI asks the user to choose in that case.
  String get key => '${category.name}:$name';

  DetectedAudioDevice copyWith({String? name}) => DetectedAudioDevice(
        name: name ?? this.name,
        category: category,
        connection: connection,
        sampleRate: sampleRate,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category.name,
        'connection': connection.name,
        'sampleRate': sampleRate,
      };

  static DetectedAudioDevice fromJson(Map<String, dynamic> json) =>
      DetectedAudioDevice(
        name: json['name'] as String,
        category: OutputCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => OutputCategory.unknown,
        ),
        connection: OutputConnection.values.firstWhere(
          (c) => c.name == json['connection'],
          orElse: () => OutputConnection.unknown,
        ),
        sampleRate: json['sampleRate'] as int?,
      );
}
