# EARYTHM

Your music. Your ears. Your rhythm.

A personal music calibration and immersive audio player for your own downloaded
music. EARYTHM personalizes how your library sounds on the headphones, earbuds
or speakers you actually use.

## Features

- Smart Audio Studio: active audio output detection (Bluetooth, wired, USB, speaker)
- Sound ID calibration: age step, multi-frequency tone test, 6-round blind A/B preference test
- Sound personality with a Sound DNA radar and an editable frequency curve
- 20 EQ calibrations plus custom curves, macro knobs, bypass and A/B compare
- Device-specific saved profiles with local-first storage
- Local music library: folder or file import, metadata and artwork, search, playback
- Hearing balance compensation capped at +4 dB per band (it never claims to restore hearing)

## Design

Dark navy canvas, one electric purple to cyan gradient reserved for the EQ
curve, glass surfaces, premium typography.

## Tech

Flutter and Dart. Riverpod state management, go_router navigation,
SharedPreferences local storage, audioplayers playback, file_picker import.
Native platform channels read the audio route on Android (AudioManager) and
iOS (AVAudioSession). Offline EQ is real DSP: RBJ peaking biquads rendered in
Dart, RMS loudness matched, preamp-compensated.

## Getting started

```bash
flutter pub get
flutter run            # Android device or emulator
flutter run -d linux   # desktop preview (no device route detection)
```

Android needs `READ_MEDIA_AUDIO` (media import) and `RECORD_AUDIO` (ambient
noise meter) at runtime.

## Build a release APK

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

For Play Store distribution, configure a signing keystore in
`android/key.properties` (see Flutter docs "Build and release an Android app").

## Status

Local-first and offline. No accounts, no cloud, no tracking.
# earythm
# earythm
