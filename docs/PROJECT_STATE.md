# EARYTHM - Project State

Updated: M0 batch 1

## Done
- Phase 1 blueprint: `earythm_phase1_spec.md`
- Phase 2 build guide: `EARYTHM_MASTER_BUILD_GUIDE.md`
- Flutter scaffold: pubspec, lints, theme tokens, typography, spacing
- Shared widgets: EarythmScaffold, GlowButton, PillChip, SectionHeader, EmptyState
- Router (go_router) with shell + 4 tabs
- Screens: Splash, Onboarding, Home, Library (empty), Calibration (intro), Settings
- Smoke/widget tests

## Batch 2 (Smart Audio Studio slice)
- Studio tab (replaces Calibration tab) + pushed routes: calibrate, devices, effects, results
- Real device route detection: `earythm/audio_route` channel, Android AudioRoutePlugin (AudioManager/AudioDeviceInfo), iOS AudioRoutePlugin (AVAudioSession.currentRoute), honest desktop fallback
- Sound ID calibration: 6 blind A/B rounds, real offline biquad rendering (EqRenderer) of a generated reference sample, played as WAV
- Results: personality, Sound DNA radar, editable gradient EQ curve, 7 sound effects with real preview, apply-to-device
- Equalizer: 10 bands, macros, effects, bypass, real A/B (original vs personalized)
- Persistence: SharedPreferences JSON store for DeviceProfile
- Fixed: ListTile-in-DecoratedBox crash on Settings (now Material)
- Tests: `test/sound_id_test.dart` (biquad, renderer, wav, scoring)

## Batch 3 (polish + correctness pass)
- Fixed ListTile assertion: Settings now uses `Material` containers, not colored `DecoratedBox`
- Splash/Home brand mark extracted to `lib/core/theme/gradient_bars.dart` (no duplication)
- Home "Smart Audio Studio" card is now tappable and navigates to the Studio tab
- Settings rows: chevron only when a destination exists; Device profiles and Equalizer rows now navigate
- EqRenderer: peak normalization replaced by RMS loudness matching with a 0.9 peak ceiling (real AC-5 behavior, never clips); new test covers it
- Linux desktop support added to the bootstrap script

## Next
- M1: audio engine interface + FakeAudioEngine
- Android native playback service (media3) + notification/lock screen
- Library scanning (MediaStore) + Drift schema
- Now Playing + MiniPlayer

## Open decisions
- Lock package versions on pub.dev before M1 (no web access in this session to verify latest)
- Bundled fonts (Sora / Inter / JetBrains Mono) not yet added to assets/fonts
- Drift vs sqlite3 direct: Drift chosen in Phase 1 spec
