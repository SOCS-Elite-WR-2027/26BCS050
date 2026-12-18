# SafeAlert Deaf

**Accessibility • Flutter • Android • Offline**

SafeAlert Deaf is an assistive Flutter Android app for deaf and hard-of-hearing users. It
listens for important environmental sounds — **fire alarms, sirens, doorbells and baby cries** —
using the device microphone and a bundled offline audio classification model (YAMNet,
TensorFlow Lite), then alerts the user with strong vibration and prominent, accessible visual
alerts.

> **Important:** SafeAlert Deaf is an **assistive prototype**, not a replacement for certified
> emergency alert systems (such as approved smoke/CO alarms or professional monitoring).

## Features

- **Offline sound detection** — streams 16 kHz mono microphone audio into memory, classifies
  overlapping ~1 s windows with the bundled YAMNet TFLite model (`tflite_flutter`), and confirms
  detections with threshold + consecutive-window + cooldown filtering. No audio is recorded,
  saved or uploaded.
- **Vibration + visual alerts** — repeating strong vibration patterns and a full-screen,
  high-contrast alert with sound icon, name, detection time, confidence (live) or a clear
  **TEST ALERT — SIMULATED** label (test mode).
- **One-gesture SOS** — a large SOS button opens the default SMS app with a pre-filled emergency
  message to the saved contact. No SMS permission is required and nothing is sent automatically.
- **Alert history** — every live detection and test simulation is stored locally with time,
  source badge and confidence; delete single entries or clear all.
- **Customisation** — vibration on/off, strong vibration, full-screen visual alerts on/off,
  gentle pulse speed (slow / medium / fast, strobe-safe), high contrast colors, theme
  (system / light / dark), detection sensitivity, emergency contact name/phone and SOS message.
- **Clearly labelled Test Mode** — simulates the four sounds to demonstrate alerts and logs them
  as `TEST` / "not a real detection"; never represented as real microphone detection.
- **Material 3** light and dark themes, large touch targets, large readable text, semantics
  labels and live regions for screen readers.

## Screenshots

| | |
|---|---|
| ![Listen](assets/screenshots/01-home.png) | ![Settings](assets/screenshots/02-settings.png) |
| Listen — monitoring, latest detection, SOS | Settings — vibration, visual alerts, contact |
| ![Listen](assets/screenshots/03-listening.png) | ![Test Mode](assets/screenshots/04-test-mode.png) |
| Listen tab — SOS area (web preview; live listening is Android-only) | Clearly labelled Test Mode |
| ![Alert](assets/screenshots/05-alert.png) | ![History](assets/screenshots/06-history.png) |
| Full-screen TEST alert overlay (simulated fire alarm) | Alert history with LIVE / TEST badges |

## Project layout

| Folder | Purpose |
|---|---|
| `Source-Code/` | Flutter application (all `flutter` commands run here) |
| `apk/` | Release APK and AAB copied here after builds |
| `assets/screenshots/` | Development screenshots |
| `setup/` | Template scaffolding: commit skill, keylogger, agent docs |
| `IMPLEMENTATION_PLAN.md` | Plan followed for the build |

## Run and build

```powershell
cd Source-Code
flutter pub get
flutter test
flutter analyze
flutter run -d chrome --web-port=8080   # quick preview (Live listening is Android-only)
flutter run                              # Android device
flutter build apk --release
flutter build appbundle --release
```

Android permissions requested: `RECORD_AUDIO` (live sound detection) and `VIBRATE`
(alerts). SMS is opened through an `sms:` intent handled by the user's messaging app.

## Release artifacts and verification

- `apk/safealert-deaf-1.0.0.apk` — 72.35 MB (`com.example.safealert_deaf`, version 1.0.0,
  minSdk 24, targetSdk 36; ABIs `arm64-v8a`, `armeabi-v7a`, `x86_64`).
- `apk/safealert-deaf-1.0.0.aab` — 67.86 MB (release app bundle).
- Both artifacts bundle `assets/models/yamnet.tflite` and the LiteRT native libraries
  (`libtensorflowlite_jni.so`); the merged manifest requests only `RECORD_AUDIO`, `VIBRATE`
  and the AndroidX internal dynamic-receiver permission.
- Toolchain: Flutter 3.47.9 / Dart 3.13.7, JDK 17, Android SDK 36.
- Verified: `flutter analyze` — no issues; `flutter test` — 38 tests passed;
  `flutter build apk --release` and `flutter build appbundle --release` succeeded.
- Live microphone detection could not be exercised on a physical device in this environment
  (no Android device or emulator attached); it is covered by unit/widget tests with fake
  classifier and microphone streams.
- Screenshots were captured from the release web build rendered in Microsoft Edge at
  1536×864 (headless Playwright capture, since Chrome is not installed and the interactive
  desktop was occupied by another window). They are real renders of the app, not mockups.

## Privacy

- Microphone audio is processed in memory only and is never stored or uploaded.
- Alert history, settings and emergency contact details stay on the device
  (`SharedPreferences`).
- No login, no ads, no analytics and no paid APIs.

## Live detection on Android vs web preview

The bundled TensorFlow Lite model runs on Android/IO via `tflite_flutter`. On the web preview
(used for quick UI screenshots) live listening is disabled with an explicit message and Test Mode
remains fully usable. Test Mode alerts are always labelled TEST and recorded as simulations.
