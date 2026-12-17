/// The ten bands EARYTHM calibrates, with their display grouping.
class SoundBand {
  const SoundBand({
    required this.frequencyHz,
    required this.shortLabel,
    required this.group,
  });

  final double frequencyHz;
  final String shortLabel;

  /// bass | mid | treble | vocal
  final String group;

  static const bands = <SoundBand>[
    SoundBand(frequencyHz: 31, shortLabel: '31', group: 'bass'),
    SoundBand(frequencyHz: 62, shortLabel: '62', group: 'bass'),
    SoundBand(frequencyHz: 125, shortLabel: '125', group: 'bass'),
    SoundBand(frequencyHz: 250, shortLabel: '250', group: 'mid'),
    SoundBand(frequencyHz: 500, shortLabel: '500', group: 'mid'),
    SoundBand(frequencyHz: 1000, shortLabel: '1k', group: 'vocal'),
    SoundBand(frequencyHz: 2000, shortLabel: '2k', group: 'vocal'),
    SoundBand(frequencyHz: 4000, shortLabel: '4k', group: 'treble'),
    SoundBand(frequencyHz: 8000, shortLabel: '8k', group: 'treble'),
    SoundBand(frequencyHz: 16000, shortLabel: '16k', group: 'treble'),
  ];

  static List<double> get frequencies => [for (final b in bands) b.frequencyHz];
}
