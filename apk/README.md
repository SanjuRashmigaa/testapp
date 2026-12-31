# apk/

Release and debug APK builds for **Helpria** are placed here after building. Generated binaries are ignored by Git to avoid bloating the repository.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\helpria-1.0.0.apk
```

Install onto a connected Android device:

```powershell
adb devices
adb install -r build\app\outputs\flutter-apk\app-release.apk
```
