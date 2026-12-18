# SafeAlert Deaf — Flutter source

All `flutter` commands run from this folder.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # quick preview (live listening is Android-only)
flutter run                              # Android device / emulator
flutter build apk --release
flutter build appbundle --release
```

## App overview

- **Listen tab** — start/stop microphone monitoring, offline model status, sound level meter,
  latest detection, persistent assistive-prototype disclaimer and the one-gesture SOS button.
- **History tab** — local alert history with LIVE / TEST badges, per-item delete and clear all.
- **Test tab** — clearly labelled **TEST MODE** that simulates fire alarm, siren, doorbell and
  baby cry alerts and previews the SOS message. Simulated alerts are never shown as real
  detections.
- **Settings tab** — vibration, strong vibration, visual alerts, pulse speed (strobe-safe),
  high contrast, theme, detection sensitivity, emergency contact and SOS message.

## Offline sound classification

- Model: YAMNet TensorFlow Lite (`assets/models/yamnet.tflite`, ~4.1 MB, Apache-2.0,
  TensorFlow Hub `lite-model/yamnet/classification/tflite/1`).
- Input: 15,600 mono float samples at 16 kHz (~0.975 s), in `[-1, 1]`.
- Output: 521 AudioSet scores mapped to:
  - Fire alarm → `Fire alarm` (394), `Smoke detector, smoke alarm` (393), `Alarm` (382)
  - Siren → `Siren` (390), `Civil defense siren` (391), `Police car (siren)` (317),
    `Ambulance (siren)` (318), `Fire engine, fire truck (siren)` (319)
  - Doorbell → `Doorbell` (349), `Ding-dong` (350)
  - Baby cry → `Baby cry, infant cry` (20), `Crying, sobbing` (19)
- Detection filter (`lib/services/detection_engine.dart`): score threshold by sensitivity,
  consecutive windows, per-sound cooldown (12 s) and global cooldown (3 s).
- Microphone audio is streamed with `record` (16 kHz mono PCM16), buffered in memory and
  classified on-device. No audio files are written.

## Architecture

```
lib/
  main.dart / app.dart           entry point, themes, 4-tab shell, alert overlay host
  models/                        SoundType, AlertRecord, AppSettings
  services/                      storage, classifier (YAMNet/stub), detection engine,
                                 audio monitor, vibration feedback, SMS
  state/app_controller.dart      ChangeNotifier state and actions
  screens/                       home, history, test mode, settings, alert overlay
  widgets/                       alert cards, SOS button, disclaimer, badges
  theme/app_theme.dart           Material 3 light/dark + high contrast
  utils/formatters.dart          date/time/confidence formatting
```

## Notes

- Live listening requires Android (the TFLite plugin is not available on web). On web, the
  Listen tab explains this and Test Mode works.
- Release builds use the Flutter template's debug signing config; configure a production
  keystore before publishing to a store.
- Toolchain used for the verified release build: Flutter 3.47.9 (Dart 3.13.7), JDK 17,
  Android SDK platform 36. `material_ui` is used for Material 3 widgets.
- Web preview: Chrome is not required; `flutter run -d edge --web-port=8080` or
  `flutter build web --release --no-web-resources-cdn` served over HTTP works in Edge.
  The release APK/AAB were built with `minSdk 24` and the LiteRT runtime from
  `tflite_flutter` 0.12.1.
