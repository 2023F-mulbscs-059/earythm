<div align="center">

# EARYTHM

### *Your music. Your ears. Your rhythm.*

**A local-first personal music calibration studio and immersive offline audio player.**  
Every track in your library was mastered on someone else's speakers, in someone else's room, for someone else's ears. **EARYTHM tunes the final mile**—shaping your own downloaded music around the exact hardware you wear and the exact way *you* hear.

<br />

![Flutter](https://img.shields.io/badge/Built%20with-Flutter-0B1221?style=for-the-badge&logo=flutter&logoColor=06B6D4)
![Dart](https://img.shields.io/badge/Language-Dart-0B1221?style=for-the-badge&logo=dart&logoColor=8B5CF6)
![Platforms](https://img.shields.io/badge/Target-Android%20%7C%20iOS%20%7C%20Linux%20Preview-0B1221?style=for-the-badge&color=06B6D4)
![DSP](https://img.shields.io/badge/DSP-RBJ%20Peaking%20Biquads-0B1221?style=for-the-badge&color=8B5CF6)
![Local-First](https://img.shields.io/badge/Mode-100%25%20Offline-0B1221?style=for-the-badge&color=06B6D4)
![Privacy](https://img.shields.io/badge/Telemetry-Zero%20Tracking-0B1221?style=for-the-badge&color=8B5CF6)

<br />

[The Manifesto](#-the-manifesto) •
[Listening Scenarios](#-one-library-every-rig) •
[Sound ID Journey](#-the-sound-id-journey) •
[Features](#-feature-deep-dive) •
[Architecture & DSP](#-under-the-hood-architecture--real-offline-dsp) •
[Design System](#-design-language) •
[Tech Stack](#-tech-stack) •
[Getting Started](#-getting-started) •
[Build & Release](#-build--release) •
[FAQ](#-frequently-asked-questions)

</div>

---

> [!NOTE]
> **Screenshots & Demo Showcase** — Drop your dark-navy UI captures into a `docs/screenshots/` folder and replace the placeholders below to bring this header to life.

| Smart Audio Studio | Sound ID Calibration | Sound DNA Radar | EQ Curve Studio |
| :---: | :---: | :---: | :---: |
| *`docs/screenshots/studio.png`* | *`docs/screenshots/sound-id.png`* | *`docs/screenshots/sound-dna.png`* | *`docs/screenshots/eq-curve.png`* |
| Active output route detection | Tone test & blind A/B rounds | Visual sonic personality | Electric purple → cyan curve |

---

## The Manifesto

Great recordings rarely sound "wrong" by accident. They lose magic across **three silent bottlenecks** between the studio master and your mind:

1. **The Hardware Bottleneck** — No two drivers tell the same story. Over-ear headphones, pocket Bluetooth earbuds, USB audio gear, and built-in phone speakers each push and bury different regions of the spectrum.
2. **The Environment Bottleneck** — Late-night silence reveals delicate shimmer; a loud commute swallows low-end detail. Context changes what your ears actually pick up.
3. **The Perception Bottleneck** — Every listener hears differently, sensitivity shifts over time, and the human brain reliably mistakes *"louder"* for *"better"* whenever comparing sound settings by eye.

Most music players ignore all three and hand you a blunt *"Bass Boost"* toggle. **EARYTHM treats your ears like the missing half of the audio system.**

### Generic Music Player vs. EARYTHM

| Dimension | Typical Music Player | EARYTHM |
| :--- | :--- | :--- |
| **Sound Tuning** | One-size-fits-all static presets | Personal **Sound ID** calibration + editable curves |
| **Bias Protection** | Visual sliders that tempt placebo tweaks | **6-round blind A/B preference test** with loudness matching |
| **Hardware Awareness** | One global EQ for every output | Native route detection + **device-specific saved profiles** |
| **Processing Engine** | Inconsistent OEM / OS black-box equalizers | **Real offline DSP** in Dart (RBJ peaking biquads) |
| **Loudness Integrity** | Boosts clip or sound artificially "better" | **RMS loudness matched** + **preamp-compensated** headroom |
| **Hearing Comfort** | Uncapped sliders or risky over-boosting | Balance compensation **capped at +4 dB per band** |
| **Privacy & Ownership** | Accounts, sync clouds, telemetry SDKs | **Local-first & offline.** Zero accounts. Zero tracking. |

---

## One Library, Every Rig

The same downloaded album behaves differently across every output you plug in or pair. **Smart Audio Studio** keeps your tuning matched to the gear actually playing music:

| Active Output | Detected Via | Why It Needs Its Own Profile |
| :--- | :--- | :--- |
| **Bluetooth** | Native OS route channel | Wireless earbuds and headsets vary wildly in seal, bass weight, and upper-mid tuning |
| **Wired** | Native OS route channel | Wired headphones and IEMs often reward subtle precision shaping and balanced imaging |
| **USB** | Native OS route channel | External USB audio paths deserve dedicated, clean curves free of legacy speaker tweaks |
| **Speaker** | Native OS route channel | Built-in speakers benefit from completely different curves than in-ear or over-ear gear |

> **No manual digging.** Switch headphones, save the profile tied to that output, and let your library feel tailored instead of compromised.

---

## The Sound ID Journey

Calibration in EARYTHM isn't a spreadsheet of obscure audio terms—it's a short, guided listening session built to uncover how *you* prefer music to feel:

```mermaid
flowchart LR
    A["Smart Audio Studio<br/>Detect active output"] --> B["Ambient Context<br/>Optional noise meter"]
    B --> C["Age Step<br/>Establish baseline"]
    C --> D["Multi-Frequency<br/>Tone Test"]
    D --> E["6-Round Blind A/B<br/>Preference Test"]
    E --> F["Sound DNA Radar<br/>& Editable EQ Curve"]
    F --> G["Save Profile<br/>Per Audio Device"]
```

### Step-by-Step Breakdown

1. **Smart Audio Studio (Route Check)** — EARYTHM queries the operating system directly via platform channels (`AudioManager` on Android, `AVAudioSession` on iOS) to identify your active path (**Bluetooth**, **wired**, **USB**, or **speaker**).
2. **Ambient Noise Context** — On Android, runtime `RECORD_AUDIO` access powers the **ambient noise meter**, helping ensure you calibrate when your room is quiet enough for trustworthy tone perception.
3. **Age Step** — Captures simple age context locally on-device as the starting reference point for the calibration flow.
4. **Multi-Frequency Tone Test** — Guides you across frequency bands to map practical listening sensitivity without clinical jargon.
5. **6-Round Blind A/B Preference Test** — Plays pairs of sound signatures **blind** while keeping playback **RMS loudness matched**. Because you can't see labels—and neither option cheats by being louder—you choose strictly what sounds more musical to your ears.
6. **Sound DNA Radar** — Distills your responses into a visual sonic personality profile, paired with an immediately **editable frequency curve**.
7. **Device-Specific Profile Save** — Persists your curve, calibration state, and preferences locally via `SharedPreferences`, anchored to the device you calibrated on.

---

## Feature Deep Dive

### Smart Audio Studio
* **Live Output Route Detection** — Recognizes **Bluetooth**, **wired**, **USB**, and **speaker** outputs natively on Android and iOS.
* **Hardware-Specific Profiles** — Create, save, and manage separate calibrations for each output setup you own, all stored locally on-device.

### Sound ID Calibration & Personality
* **Age Step Baseline** — Personalizes the calibration starting point locally—never uploaded, never tied to an account.
* **Multi-Frequency Tone Test** — Checks sensitivity across the spectrum in a calm, distraction-free dark studio flow.
* **6-Round Blind A/B Preference Test** — Strips out label bias and volume bias so your true taste wins.
* **Sound DNA Radar** — Turns calibration choices into an expressive radar visualization you can read at a glance.
* **Editable Frequency Curve** — Never locks you into a black box; fine-tune the curve directly whenever you want full control.

### Precision EQ & Tactile Listening Tools
* **20 EQ Calibrations** — A curated library of 20 ready-to-audition calibration profiles to match genres, moods, or gear.
* **Custom Curves** — Craft, tweak, and store your own custom frequency signatures.
* **Macro Knobs** — Shape broad tonal character quickly without micromanaging individual curve nodes.
* **Instant Bypass** — Drop straight back to the dry, unprocessed track in a tap to hear exactly what your curve is doing.
* **A/B Compare** — Flip between candidate tunings smoothly for honest, real-time evaluation.

### Hearing Balance Compensation

> [!IMPORTANT]
> **Built for comfort, capped for clarity — never a medical claim.**  
> Hearing balance compensation in EARYTHM is **strictly capped at +4 dB per band**. That guardrail prevents aggressive over-boosting, preserves headroom against distortion, and keeps tonal balance natural. **EARYTHM is a personal audio tuning app, not a medical device, and never claims to diagnose, treat, or restore hearing.**

### Offline Local Music Library
* **Folder & File Import** — Pull in complete music folders or individual downloaded tracks directly using `file_picker`.
* **Metadata & Artwork** — Displays track info and embedded album art cleanly inside the dark glass player interface.
* **Fast Local Search** — Filter your offline collection instantly—zero network round-trips, zero buffering spinners.
* **Dedicated Offline Playback** — Plays your own files directly via `audioplayers` with full respect for local ownership.

---

## Under the Hood: Architecture & Real Offline DSP

EARYTHM separates UI choreography, reactive state, native hardware detection, and real digital signal processing so each layer stays predictable, testable, and offline-first.

### System Architecture

```mermaid
flowchart TB
    subgraph UI["Presentation Layer (Flutter)"]
        Studio["Smart Audio Studio & Sound ID UI"]
        Library["Local Music Library & Player"]
        CurveUI["Sound DNA Radar & EQ Curve Canvas"]
    end

    subgraph State["State & Routing Layer"]
        Riverpod["Riverpod Providers<br/>(Reactive Audio, Profiles, Calibration)"]
        Router["go_router<br/>(Declarative Navigation)"]
    end

    subgraph Core["Core Audio & Offline Engine (Dart)"]
        DSP["Offline DSP Engine<br/>(RBJ Peaking Biquads • RMS Match • Preamp)"]
        Player["audioplayers<br/>(Local Playback)"]
        Picker["file_picker<br/>(Folder & File Import)"]
    end

    subgraph Platform["Native Channels & Local Persistence"]
        Android["Android: AudioManager<br/>(Bluetooth / Wired / USB / Speaker)"]
        iOS["iOS: AVAudioSession<br/>(Audio Route Detection)"]
        Storage["SharedPreferences<br/>(Local Profiles & Settings)"]
        Disk["Device Storage<br/>(Downloaded Audio Library)"]
    end

    UI <--> Riverpod
    UI --> Router
    Riverpod <--> DSP
    Riverpod <--> Player
    Riverpod <--> Picker
    Riverpod <--> Storage
    Riverpod <--> Android
    Riverpod <--> iOS
    Picker --> Disk
    Player --> Disk
```

### Offline DSP Signal Chain

Rather than leaning on unpredictable phone-manufacturer equalizer APIs, EARYTHM performs **real digital signal processing directly in Dart**:

```mermaid
flowchart LR
    In["Local Audio Samples"] --> Pre["Preamp Compensation<br/>(Create headroom before boosts)"]
    Pre --> BQ["RBJ Peaking Biquad Cascade<br/>(Shape EQ + +4 dB capped balance)"]
    BQ --> RMS["RMS Loudness Matching<br/>(Eliminate 'louder = better' bias)"]
    RMS --> Out["Bypass / A/B Switch<br/>& Clean Playback Output"]
```

| Stage | Technical Role | Audible Benefit |
| :--- | :--- | :--- |
| **Preamp Compensation** | Attenuates incoming level ahead of positive EQ boosts | Stops digital clipping and harsh inter-sample peaks on energetic masters |
| **RBJ Peaking Biquads** | Robert Bristow-Johnson biquad filters executed in Dart | Consistent, smooth, predictable frequency shaping on any Android or iOS device |
| **+4 dB Per-Band Cap** | Limits hearing balance compensation gain per band | Keeps curves musical, safe, and free from unnatural phase/gain spikes |
| **RMS Loudness Matching** | Balances root-mean-square energy between comparisons | Guarantees honest blind A/B testing—clarity wins, not raw volume |

<details>
<summary><b>🔬 For Audiophiles & Engineers: The RBJ Peaking Biquad Math</b></summary>

<br />

EARYTHM's offline EQ implements the classic **Robert Bristow-Johnson (RBJ) Audio EQ Cookbook** peaking filter directly in Dart. For a center frequency $f_0$, sample rate $F_s$, quality factor $Q$, and band gain $G\text{ (dB)}$:

$$A = 10^{G / 40}, \qquad \omega_0 = \frac{2\pi f_0}{F_s}, \qquad \alpha = \frac{\sin(\omega_0)}{2Q}$$

The raw second-order filter coefficients are:

$$b_0 = 1 + \alpha A, \qquad b_1 = -2\cos(\omega_0), \qquad b_2 = 1 - \alpha A$$

$$a_0 = 1 + \frac{\alpha}{A}, \qquad a_1 = -2\cos(\omega_0), \qquad a_2 = 1 - \frac{\alpha}{A}$$

Normalized by $a_0$, each sample $x[n]$ produces output $y[n]$ through the Direct Form difference equation:

$$y[n] = \frac{b_0}{a_0}x[n] + \frac{b_1}{a_0}x[n-1] + \frac{b_2}{a_0}x[n-2] - \frac{a_1}{a_0}y[n-1] - \frac{a_2}{a_0}y[n-2]$$

Pairing this cascade with **preamp headroom compensation** prevents positive boosts from slamming into digital full scale, while **RMS loudness matching** aligns perceived energy so blind A/B rounds and bypass toggles judge *tonal balance* rather than sheer loudness.

</details>

### Native Platform Route Bridge

| Platform | Native API | Supported Capabilities |
| :--- | :--- | :--- |
| **Android** | `AudioManager` via Method/Platform Channel | Detects Bluetooth, wired, USB, and speaker routes + runtime permissions |
| **iOS** | `AVAudioSession` via Method/Platform Channel | Reads current hardware audio route cleanly from iOS session state |
| **Linux (Desktop Preview)** | Preview mode only | Full UI & workflow preview — **no device route detection** |

---

## Design Language

EARYTHM is styled like a quiet, precision dark-room audio console—minimal distraction, intentional restraint, unmistakable identity:

| Token | Philosophy | Purpose in the Interface |
| :--- | :--- | :--- |
| **Dark Navy Canvas** | Deep, low-glare backdrop | Keeps focus calm during late-night listening and sharpens visual contrast |
| **Electric Purple → Cyan Gradient** | **Strictly one signature gradient** | **Reserved exclusively for the EQ curve**—nothing else borrows it |
| **Glass Surfaces** | Subtle translucent layering | Separates controls, cards, and modals cleanly without heavy opaque boxes |
| **Premium Typography** | Crisp, disciplined hierarchy | Ensures effortless library scanning and clear frequency / dB readouts |

> **The Golden Design Rule:** *If it glows electric purple to cyan, it is actively shaping your sound.* Everything else stays restrained so your music—and your curve—own the screen.

---

## Tech Stack

| Layer | Technology | Why It Fits EARYTHM |
| :--- | :--- | :--- |
| **Framework & Language** | **Flutter & Dart** | Expressive custom curves/radars and fast cross-platform offline DSP |
| **State Management** | **Riverpod** | Predictable, reactive wiring across calibration steps, profiles, and player state |
| **Navigation** | **`go_router`** | Clean declarative routing between Studio, Sound ID, EQ, and Library views |
| **Local Storage** | **`SharedPreferences`** | Zero-cloud, instant local persistence for device profiles and custom curves |
| **Audio Playback** | **`audioplayers`** | Direct local playback of imported music files with zero streaming lock-in |
| **File Import** | **`file_picker`** | Native folder and individual track selection straight from device storage |
| **Android Route Channel** | **`AudioManager`** | First-party hardware route detection (Bluetooth, wired, USB, speaker) |
| **iOS Route Channel** | **`AVAudioSession`** | First-party iOS route inspection |
| **Offline DSP** | **Custom Dart Engine** | RBJ peaking biquads, RMS loudness matching, and preamp compensation |

---

## Getting Started

### Prerequisites

* **[Flutter SDK](https://docs.flutter.dev/get-started/install)** installed and added to your `PATH`
* **Android device or emulator** (strongly recommended for audio route detection and runtime permission prompts)
* **Linux desktop toolchain** *(optional)* for rapid UI previewing

### Quick Setup

```bash
# 1. Clone the repository
git clone [https://github.com/](https://github.com/)<your-username>/earythm.git
cd earythm

# 2. Fetch Flutter & Dart dependencies
flutter pub get

# 3. Run on an Android device or emulator (full experience)
flutter run

# 4. Run desktop preview on Linux (no device route detection)
flutter run -d linux
```

> [!TIP]
> Testing **Bluetooth / wired / USB** switching works best on a **physical Android device**—emulators don't expose real headset route transitions the way hardware audio jacks and Bluetooth codecs do.

### Android Runtime Permissions

EARYTHM follows a strict minimum-permission rule, requesting only what core features require—at runtime:

| Permission | Feature Enabled | Privacy Guarantee |
| :--- | :--- | :--- |
| `READ_MEDIA_AUDIO` | Import local music folders and downloaded audio tracks | Files stay strictly on-device; nothing is scanned for telemetry or uploaded |
| `RECORD_AUDIO` | Run the **ambient noise meter** during calibration | Sampled strictly for real-time noise context; zero audio stored or sent |

---

## Build & Release

### 1. Build a Release APK (Direct Install / Sideload)

```bash
flutter build apk --release
```

Generated artifact:
```text
build/app/outputs/flutter-apk/app-release.apk
```

### 2. Google Play Store Distribution

To publish signed builds to Google Play:

1. Create an upload keystore.
2. Add your signing configuration inside `android/key.properties` (keep this file **out of Git**!).
3. Reference it in Gradle and build your signed release following the official Flutter guide: **[Build and release an Android app →](https://docs.flutter.dev/deployment/android)**

> [!WARNING]
> **Never commit `android/key.properties` or `.jks` / `.keystore` files** to a public repository. Keep them listed in `.gitignore` and back up your keystore securely outside version control.

---

## Privacy Manifesto & Project Status

* **Project Status:** Local-first and fully offline.
* **No Accounts** — Launch the app and start calibrating immediately.
* **No Cloud** — Your tracks, curves, age step, and Sound DNA never leave your device.
* **No Tracking** — Zero analytics SDKs, zero telemetry pings, zero ad networks.

```text
Your Music  ───►  Stays on your device
Your Ears   ───►  Calibrated on your device
Your Rhythm ───►  Tuned on your device
```

---

## Frequently Asked Questions

<details>
<summary><b>Does EARYTHM stream music from Spotify, Apple Music, or YouTube?</b></summary>
<br />
No. EARYTHM is intentionally built for <b>your own downloaded local music library</b>—giving full offline ownership and direct DSP processing with no streaming DRM constraints or subscriptions.
</details>

<details>
<summary><b>Is Hearing Balance Compensation a medical hearing aid feature?</b></summary>
<br />
No. Hearing balance compensation is purely a personal playback tuning tool, <b>hard-capped at +4 dB per band</b> for comfort and distortion-free headroom. EARYTHM never diagnoses, treats, or claims to restore hearing.
</details>

<details>
<summary><b>Why write RBJ biquad DSP in Dart instead of using Android's system EQ?</b></summary>
<br />
System equalizers vary widely across Android OEMs, behave unpredictably on different audio routes, and often lack reliable RMS loudness matching or transparent preamp control. Writing RBJ peaking biquads directly in Dart guarantees the same predictable mathematical behavior everywhere.
</details>

<details>
<summary><b>Why does EARYTHM ask for <code>RECORD_AUDIO</code> permission?</b></summary>
<br />
Only to power the <b>ambient noise meter</b> so calibration happens in an appropriate listening environment. It runs locally at runtime, never records voice clips, and never transmits audio anywhere.
</details>

<details>
<summary><b>What works differently on Linux desktop (<code>flutter run -d linux</code>)?</b></summary>
<br />
Linux desktop provides a convenient UI preview environment, but native device audio route detection (<code>AudioManager</code> / <code>AVAudioSession</code>) is mobile-only and not active in the desktop preview.
</details>

---

## Troubleshooting

<details>
<summary><b>Local folders or tracks aren't showing up on Android</b></summary>
<br />
Verify that runtime media access (<code>READ_MEDIA_AUDIO</code>) is granted in Android App Settings, then re-import via folder or file selection.
</details>

<details>
<summary><b>Ambient noise meter isn't responding</b></summary>
<br />
Confirm <code>RECORD_AUDIO</code> permission is allowed for EARYTHM in system settings and that no other app is holding exclusive microphone access.
</details>

<details>
<summary><b>Release build complains about signing configuration</b></summary>
<br />
Double-check that <code>android/key.properties</code> exists locally, points to the correct keystore path, and matches the official setup in Flutter's Android deployment docs.
</details>

---

## Suggested Future Ideas *(Template — edit to match your repo plans)*

- [ ] Replace README media placeholders with real device screenshots & short screen recordings
- [ ] Add export/import for local JSON device profiles (still 100% offline!)
- [ ] Expand automated unit tests for RBJ biquad frequency response & RMS matching edge cases
- [ ] Add contributor guidelines (`CONTRIBUTING.md`) and offline privacy policy (`PRIVACY.md`)

---

## Contributing

Contributions that respect EARYTHM's core philosophy are always welcome:

1. **Stay offline-first** — No cloud dependencies, accounts, or analytics SDKs.
2. **Protect the DSP integrity** — Keep preamp headroom safe, loudness matching honest, and balance compensation capped at **+4 dB per band**.
3. **Honor the visual restraint** — Keep the **electric purple → cyan gradient** reserved exclusively for the EQ curve.
4. **Test on real audio hardware** — Verify Bluetooth, wired, USB, and speaker route transitions on physical devices when modifying platform channels.

## License

*Add your chosen license here (for example, MIT or proprietary notice).*

---

<div align="center">

### **EARYTHM**
*Built for listeners who hear the difference—and own the music they love.*

<sub>100% Local-First • Offline DSP • Zero Tracking</sub>

</div>
