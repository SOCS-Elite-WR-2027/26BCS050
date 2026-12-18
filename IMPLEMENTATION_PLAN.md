# SafeAlert Deaf — Implementation Plan

## Goal

**Statement:** SafeAlert Deaf is an Accessibility app for deaf and hard-of-hearing users that
recognizes important environmental sounds (fire alarms, sirens, doorbells and baby cries) using
the device microphone and an on-device audio classification model, then alerts the user with
strong vibration and prominent, accessible visual alerts.

**Outcome:** Opening the app shows a simple Listen screen with a large Start/Stop listening button,
an offline model status, a persistent assistive-prototype disclaimer, a one-gesture SOS button
that opens a pre-filled SMS to the saved emergency contact, and a clearly labelled Test Mode that
demonstrates alerts without pretending to be real detection. Every detection is stored in a local
history and all preferences (vibration, visual alerts, contact details, theme) persist offline.

> SafeAlert Deaf is an assistive prototype, not a replacement for certified emergency alert
> systems. Audio is processed on-device in memory only; no recordings are stored.

## Screens and navigation

Bottom `NavigationBar` (4 destinations, always-visible labels, large touch targets):

| Tab | Screen | Purpose |
|---|---|---|
| Listen | `HomeScreen` | Monitoring status, Start/Stop listening, sound level, latest detection, SOS button, disclaimer |
| History | `HistoryScreen` | Local alert history (live + test clearly badged), delete one / clear all |
| Test | `TestModeScreen` | Clearly labelled **TEST MODE** to simulate the 4 supported sounds and preview the SOS message |
| Settings | `SettingsScreen` | Vibration, visual alerts, pulse speed, high contrast, theme, sensitivity, emergency contact, SOS message, about |

Overlay: `AlertOverlay` (full-screen, shown above the shell whenever an alert fires; shows sound
name, icon, time, LIVE/TEST badge, Dismiss button, and SOS shortcut).

## Data model and local persistence (offline-first)

- `SoundType` enum: `fireAlarm`, `siren`, `doorbell`, `babyCry` with label, icon, color and
  YAMNet class-index mapping.
- `AlertRecord`: `id`, `soundId`, `timestamp` (ISO-8601), `confidence`, `source` (`live` | `test`).
- `AppSettings`: vibration on/off, strong vibration, visual alerts on/off, pulse speed
  (slow/medium/fast — strobe-safe minimum period), high contrast, theme mode
  (system/light/dark), detection sensitivity (low/medium/high), emergency contact name/phone,
  SOS message.
- Persistence: `shared_preferences` JSON strings (`settings_v1`, `history_v1`), capped history
  (100 entries). No network, no login, no audio files.
- Audio: 16 kHz mono PCM streamed from the microphone into an in-memory ring buffer, classified
  with a bundled TensorFlow Lite YAMNet model (`assets/models/yamnet.tflite`) via
  `tflite_flutter`. Nothing is written to disk.

## Theme and `lib/` structure

Material 3, light + dark themes, seeded color scheme with optional high-contrast scheme, large
readable type scale and minimum 56 px controls.

```
lib/
  main.dart                      # entry point, loads settings/history, runs SafeAlertApp
  app.dart                       # MaterialApp, themes, navigation shell, alert overlay host
  models/
    sound_type.dart              # SoundType metadata + YAMNet index mapping
    alert_record.dart            # alert history entry + JSON
    app_settings.dart            # settings + JSON, enums
  services/
    storage_service.dart         # SharedPreferences persistence
    sound_classifier.dart        # abstract classifier interface
    classifier_factory.dart      # conditional import (io vs web stub)
    classifier_stub.dart         # unsupported classifier for web
    classifier_io.dart          # factory returning YAMNet classifier
    yamnet_classifier.dart       # TFLite YAMNet wrapper (Android/IO)
    detection_engine.dart        # pure-Dart threshold + consecutive-frame + cooldown logic
    audio_monitor.dart           # record PCM stream -> windows -> classifier -> detections
    alert_feedback_service.dart  # vibration patterns + cancellation
    sms_service.dart             # sms: URI builder + url_launcher
  state/
    app_controller.dart          # ChangeNotifier app state & actions
  screens/
    home_screen.dart
    history_screen.dart
    test_mode_screen.dart
    settings_screen.dart
    alert_overlay.dart
  widgets/
    disclaimer_banner.dart
    sound_badge.dart
    sos_button.dart
  theme/
    app_theme.dart
  utils/
    formatters.dart
```

## Milestones

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| M1 Foundation | Flutter scaffold (`Source-Code/`), Material 3 light/dark themes, models, storage, navigation shell, Home static layout, disclaimer | `assets/screenshots/01-home.png` | `flutter analyze`, `flutter test` |
| M2 Settings & persistence | Settings screen with all preferences, emergency contact validation, high contrast, theme switch, saved locally | `assets/screenshots/02-settings.png` | `flutter analyze`, `flutter test` |
| M3 Offline audio detection | Bundled YAMNet TFLite model, classifier, microphone PCM monitor, detection engine, permissions/errors, live level + Start/Stop UI | `assets/screenshots/03-listening.png` | `flutter analyze`, `flutter test` |
| M4 Alerts, history, SOS & Test Mode | Full-screen accessible alert overlay, vibration patterns, local history, Test Mode simulations clearly labelled, one-gesture SOS SMS | `assets/screenshots/04-test-mode.png`, `assets/screenshots/05-alert.png` | `flutter analyze`, `flutter test` |
| M5 History, polish & accessibility | History management, SOS preview, dark theme polish, accessibility semantics, README + docs, broader test coverage | `assets/screenshots/06-history.png` | `flutter analyze`, `flutter test` |
| M6 Validation & release | Full analyze/test, real web-run screenshots, release APK + AAB copied to `apk/`, sizes + keylogger report | final screenshots | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

## Risks / open questions

- Live microphone classification runs on Android only (TFLite). On the web preview, Live
  listening is disabled with an explicit message and Test Mode remains fully usable — simulated
  alerts are always labelled TEST.
- No Android device/emulator is attached in this environment; the Android APK/AAB are built and
  verified to compile, while UI flows are exercised on Flutter web + widget/unit tests. Live
  microphone behaviour is validated through pure-Dart detection tests and careful plugin
  integration.
- YAMNet class scores vary by environment; sensitivity setting and consecutive-frame + cooldown
  filters reduce false positives. The app is an assistive prototype, not a certified alarm.
- Flutter/JDK/Android SDK were not on PATH at audit time; they are installed locally under
  `C:\src\flutter`, `C:\tools\jdk17`, `C:\Android\sdk` for building only.
- Commits require the user's message per `setup/AGENTS.md`; changes stay staged/unstaged and
  the checkpoint question is asked at the end.
