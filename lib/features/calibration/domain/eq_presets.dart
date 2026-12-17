/// A named EQ curve. Gains are in dB, one per band, in [SoundBand.bands]
/// order (31, 62, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz).
class SoundEffect {
  const SoundEffect({
    required this.id,
    required this.name,
    required this.description,
    required this.gains,
  });

  final String id;
  final String name;
  final String description;
  final List<double> gains;
}

/// The 20 built-in equalizer calibrations, tuned to what each preset is
/// for, not arbitrary shapes.
abstract final class SoundEffects {
  static const all = <SoundEffect>[
    SoundEffect(
      id: 'bass_booster',
      name: 'Bass Booster',
      description: 'Sub-bass and punch.',
      gains: [6, 5, 3.5, 1, 0, -0.5, -1, -0.5, 0.5, 1],
    ),
    SoundEffect(
      id: 'bass_reducer',
      name: 'Bass Reducer',
      description: 'Attenuates the low end.',
      gains: [-6, -5, -3.5, -1, 0, 0.5, 0.5, 0, 0, 0],
    ),
    SoundEffect(
      id: 'treble_booster',
      name: 'Treble Booster',
      description: 'High-end crispness and air.',
      gains: [-1, -1, -0.5, 0, 0.5, 1, 2, 3.5, 4.5, 5],
    ),
    SoundEffect(
      id: 'treble_reducer',
      name: 'Treble Reducer',
      description: 'Tames harsh highs and sibilance.',
      gains: [0, 0, 0, 0, -0.5, -1, -2, -3.5, -4.5, -5],
    ),
    SoundEffect(
      id: 'podcast',
      name: 'Podcast',
      description: 'Vocal clarity, no rumble.',
      gains: [-6, -4, -2, 1, 3, 4, 3.5, 2, 0.5, -0.5],
    ),
    SoundEffect(
      id: 'spoken_word',
      name: 'Spoken Word',
      description: 'Speech intelligibility first.',
      gains: [-5, -3.5, -2, 1.5, 3.5, 4.5, 4, 2.5, 0.5, -1],
    ),
    SoundEffect(
      id: 'classical',
      name: 'Classical',
      description: 'Natural acoustic clarity.',
      gains: [1, 1.5, 1, 0, 0, 0, 0.5, 1, 1.5, 2],
    ),
    SoundEffect(
      id: 'dance',
      name: 'Dance',
      description: 'Elevated sub-bass, crisp hats.',
      gains: [6, 5, 3, 0, -1, -0.5, 1.5, 3, 4, 3.5],
    ),
    SoundEffect(
      id: 'electronic',
      name: 'Electronic',
      description: 'Deep synthesis, sparkling highs.',
      gains: [5, 4, 2, -0.5, -1, 0, 1.5, 3, 4, 4.5],
    ),
    SoundEffect(
      id: 'hip_hop',
      name: 'Hip-Hop',
      description: 'Heavy sub-bass, clear vocals.',
      gains: [6, 5.5, 3, 1, 1.5, 2, 1, 0.5, 1, 1.5],
    ),
    SoundEffect(
      id: 'jazz',
      name: 'Jazz',
      description: 'Warm mids, natural separation.',
      gains: [2, 2.5, 2, 1, 0.5, 0.5, 0, -0.5, -1, -1.5],
    ),
    SoundEffect(
      id: 'latin',
      name: 'Latin',
      description: 'Punchy percussion, lively highs.',
      gains: [3.5, 3, 2, 0.5, 0, 0.5, 1.5, 2.5, 3, 2.5],
    ),
    SoundEffect(
      id: 'lounge',
      name: 'Lounge',
      description: 'Relaxed, warm low-mids.',
      gains: [2, 2.5, 2, 1.5, 0.5, 0, -1, -1.5, -1.5, -1],
    ),
    SoundEffect(
      id: 'piano',
      name: 'Piano',
      description: 'Acoustic resonance, clear harmonics.',
      gains: [1.5, 1.5, 1, 0, 0.5, 1, 1.5, 1.5, 1, 0.5],
    ),
    SoundEffect(
      id: 'pop',
      name: 'Pop',
      description: 'Modern V-shape, bright vocals.',
      gains: [3.5, 3, 2, 0, -1, -0.5, 1, 2.5, 3.5, 3],
    ),
    SoundEffect(
      id: 'rnb',
      name: 'R&B',
      description: 'Smooth bass, lush vocals.',
      gains: [4.5, 4, 2.5, 1, 1, 1.5, 1, 0.5, 0.5, 0],
    ),
    SoundEffect(
      id: 'rock',
      name: 'Rock',
      description: 'Punchy mid-bass, forward guitars.',
      gains: [4, 3, 1.5, -0.5, -1, 0.5, 2, 3, 3, 2.5],
    ),
    SoundEffect(
      id: 'flat',
      name: 'Flat',
      description: 'Neutral, uncolored reference.',
      gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    ),
    SoundEffect(
      id: 'deep',
      name: 'Deep',
      description: 'Rich, warm low-end resonance.',
      gains: [5, 4.5, 3, 1, 0, -1, -1.5, -1.5, -1, -0.5],
    ),
    SoundEffect(
      id: 'small_speaker',
      name: 'Small Speaker(s)',
      description: 'Fuller sound from thin drivers.',
      gains: [4, 4.5, 4, 2, 1, 0.5, 0, -0.5, -1, -1.5],
    ),
  ];

  static SoundEffect byId(String id) =>
      all.firstWhere((e) => e.id == id, orElse: () => all[17]);

  /// Primary suggested preamp so boosted presets do not clip:
  /// -(max positive gain) keeps the loudest band at or below 0 dBFS.
  static double preampFor(List<double> gains) {
    var maxGain = 0.0;
    for (final g in gains) {
      if (g > maxGain) maxGain = g;
    }
    return maxGain == 0 ? 0 : -(maxGain + 1);
  }
}
