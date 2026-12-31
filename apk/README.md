# apk/

Release Android APK builds for **Helpria** are placed here after compilation as **`Helpria.apk`**. Generated binaries are ignored by Git to avoid repository bloat.

## Build Locally (Requires Android SDK + JDK 17)

```powershell
cd ..\Source-Code
flutter pub get
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\Helpria.apk
```

## Download From GitHub Actions (No Local Android SDK Needed)

Every push to `main` runs `.github/workflows/build-apk.yml`, which executes:
1. `flutter analyze`
2. `flutter test --no-pub -j 1`
3. `flutter build apk --release`
4. Uploads the compiled **`Helpria.apk`** as the `Helpria-APK` workflow artifact.

## Install on an Android Device

```powershell
adb devices
adb install -r apk\Helpria.apk
```
