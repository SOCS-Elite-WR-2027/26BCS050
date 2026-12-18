# apk/

Release APKs and AABs are copied here after a build. Generated artifacts — do not edit by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\safealert-deaf-1.0.0.apk
flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\safealert-deaf-1.0.0.aab
```

Install on a connected phone with `adb install -r <file>.apk`, or with
`flutter install` from `Source-Code/`.

Current artifacts:

| File | Size | Notes |
|---|---|---|
| `safealert-deaf-1.0.0.apk` | 72.35 MB | `com.example.safealert_deaf` 1.0.0 (1), minSdk 24, targetSdk 36, ABIs arm64-v8a / armeabi-v7a / x86_64 |
| `safealert-deaf-1.0.0.aab` | 67.86 MB | Release app bundle for Play upload |

Both were built with Flutter 3.47.9 / Dart 3.13.7 and JDK 17. Verified contents:
`assets/flutter_assets/assets/models/yamnet.tflite` and
`lib/<abi>/libtensorflowlite_jni.so` (plus GPU JNI) are present; manifest permissions are
`RECORD_AUDIO`, `VIBRATE` and the AndroidX dynamic-receiver permission.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
