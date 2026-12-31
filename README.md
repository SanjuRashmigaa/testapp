# RainWater Calculator

> An offline-first **Flutter** mobile and web application designed to help households estimate rooftop rainwater harvesting potential and plan suitable water storage tank capacities.

---

## Project Metadata

| Field | Value |
|---|---|
| **Project Name** | RainWater Calculator (`rainwater_calculator`) |
| **Package / Application ID** | `com.example.rainwater_calculator` |
| **Version** | `1.0.0+1` |
| **Platform Targets** | Android, Web |
| **Repository URL** | https://github.com/SanjuRashmigaa/testapp.git |
| **Author / Maintainer** | SanjuRashmigaa (`sanjurashmigaa.26bscit@kprcas.ac.in`) |
| **Framework & Language** | Flutter / Dart (`sdk: ^3.14.3`) |
| **UI System** | Material 3 (`material_ui: ^1.14.0`), Light & Dark Mode (System default) |
| **Persistence** | Local / Offline-first (`shared_preferences: ^2.5.3` declared; schema planned) |
| **Java / JVM Target** | Java 17 (`JVM_17`) |
| **Project Status** | In Progress — App shell & navigation implemented; feature screens in scaffold stage |
| **Publishing Visibility** | Private package (`publish_to: 'none'`) |

---

## Overview

**RainWater Calculator** is a cross-platform Flutter application focused on practical rooftop rainwater harvesting planning. Many households lack a quick, accessible way to estimate how much rainwater their roof can collect across rainfall seasons or what storage tank capacity best fits their usage.

The application follows an **offline-first, Material 3** design with four primary sections accessed via a persistent bottom navigation bar (`Home`, `Calculate`, `History`, `Guide`). In its current state, the project provides the complete Flutter application shell, theming (`light` and `dark`), dashboard entry screen, navigation structure, widget test baseline, and Android/Web build configuration. The interactive calculator engine, saved calculation history, and detailed harvesting guide are scaffolded and ready for incremental implementation.

---

## Objectives

1. **Simplify Harvesting Estimation:** Provide an intuitive calculator workflow to estimate rooftop rainwater collection volume based on roof area, surface runoff coefficient, and rainfall input.
2. **Support Storage Planning:** Recommend suitable water storage tank capacities based on estimated harvestable volume and household needs.
3. **Enable Offline-First Usage:** Run reliably without requiring internet connectivity, user accounts, or external cloud backends.
4. **Preserve Calculation History:** Allow users to save, review, compare, and delete past calculations locally on their device.
5. **Educate Users:** Offer a concise, practical guide covering rainwater harvesting fundamentals, filtration, first-flush systems, and tank maintenance.
6. **Maintain Clean Engineering Practices:** Organize code into modular folders, enforce lint rules with `flutter_lints`, support Material 3 light/dark themes, and track milestones cleanly in Git.

---

## End-Users and Capabilities

| End-User Group | Primary Needs | Current Capabilities | Planned Capabilities |
|---|---|---|---|
| **Homeowners & Households** | Estimate rainwater savings and choose a tank size | Open app, view dashboard hero card, navigate to Calculator/History/Guide | Enter roof dimensions, select roof material, get estimated liters and tank recommendation |
| **Building / Facility Managers** | Compare collection potential across different roofs | View app shell & light/dark themed UI | Save and compare multiple named rooftop calculations in History |
| **Students & Educators** | Learn basic rainwater harvesting concepts | Navigate to the Guide tab | Browse structured formulas, runoff coefficient tables, and maintenance tips |
| **Sustainability Enthusiasts** | Track planning estimates offline | Use app with zero network permissions or login required | Export/share calculation summaries and review seasonal breakdowns |

---

## Implemented Features

### Currently Implemented
- **Material 3 App Shell (`RainWaterApp`):** Configured with `ThemeMode.system`, supporting both light and dark palettes seeded from `#177B86` (`AppTheme.light` and `AppTheme.dark`).
- **Persistent Bottom Navigation (`NavigationBar` + `IndexedStack`):** Smooth tab switching across four destinations while preserving widget state:
  - `Home` (`DashboardScreen`)
  - `Calculate` (`CalculatorScreen`)
  - `History` (`HistoryScreen`)
  - `Guide` (`GuideScreen`)
- **Dashboard Screen (`DashboardScreen`):** Displays the `RainWater` header, `Collection planner` subtitle, a gradient call-to-action card (`Estimate your rainwater potential`), and a **Start calculation** button that jumps directly to the `Calculate` tab.
- **Modular Project Skeleton:** Pre-organized directories inside `Source-Code/lib/` (`core/`, `models/`, `providers/`, `routes/`, `screens/`, `services/`, `theme/`, `utils/`, `widgets/`).
- **Android & Web Project Setup:** Configured Gradle Kotlin DSL (`android/app/build.gradle.kts`) targeting Java 17, `MainActivity.kt`, and Web manifest (`web/manifest.json`).
- **Baseline Widget Test:** `test/widget_test.dart` verifies that the app shell renders the title and navigation labels (`RainWater`, `Calculate`, `History`, `Guide`).

### Scaffolded / Pending Implementation
- **Calculator Screen (`CalculatorScreen`):** Currently a placeholder (`AppBar` + centered text). Input forms, validation, runoff coefficients, calculation logic, and tank recommendation output are not yet implemented.
- **History Screen (`HistoryScreen`):** Currently a placeholder showing `No saved calculations`. Local persistence via `shared_preferences`, list rendering, and delete/clear actions are not yet wired.
- **Guide Screen (`GuideScreen`):** Currently a placeholder showing `Harvesting tips`. Structured educational content and checklists are pending.
- **Custom Launcher Icon:** `flutter_launcher_icons` is configured in `pubspec.yaml` pointing to `../assets/icon.png`, which has not been added yet (default Flutter icon remains active).
- **Release Signing:** Release APK build currently uses Flutter's debug signing configuration; a production keystore is pending.

---

## Technical Stack

| Category | Technology / Package | Version / Configuration |
|---|---|---|
| **Framework** | Flutter | Uses Dart SDK `^3.14.3` |
| **Language** | Dart | `^3.14.3` |
| **UI Library** | `material_ui` (Material 3) | `^1.14.0` |
| **Local Storage** | `shared_preferences` | `^2.5.3` *(installed, not yet wired)* |
| **Icons Tooling** | `flutter_launcher_icons` | `^0.14.3` *(dev dependency)* |
| **Static Analysis / Linting** | `flutter_lints` | `^6.0.0` via `analysis_options.yaml` |
| **Testing** | `flutter_test` | Flutter SDK bundled |
| **Android Build** | Gradle Kotlin DSL (`build.gradle.kts`), Kotlin | Java 17 / `JVM_17` |
| **Web Support** | Flutter Web (`web/index.html`, `web/manifest.json`) | Standalone portrait PWA manifest |
| **Version Control** | Git & GitHub | `https://github.com/SanjuRashmigaa/testapp.git` |

---

## Architecture & Workflow Diagram

### Application Architecture

```mermaid
flowchart TD
    Main["lib/main.dart<br/>runApp(RainWaterApp)"] --> App["lib/app.dart<br/>RainWaterApp (StatefulWidget)"]
    App --> Theme["lib/theme/app_theme.dart<br/>AppTheme (Light & Dark Material 3)"]
    App --> Nav["Scaffold + IndexedStack<br/>NavigationBar (4 Tabs)"]

    Nav --> Home["DashboardScreen<br/>(Implemented)"]
    Nav --> Calc["CalculatorScreen<br/>(Scaffolded)"]
    Nav --> Hist["HistoryScreen<br/>(Scaffolded)"]
    Nav --> Guide["GuideScreen<br/>(Scaffolded)"]

    Home -- "onCalculate callback" --> Calc

    Calc -. "Planned" .-> Service["lib/services/<br/>Calculation & Storage Service"]
    Hist -. "Planned" .-> Service
    Service -. "Planned" .-> Model["lib/models/<br/>Calculation Record Model"]
    Service -. "Planned" .-> Prefs["SharedPreferences<br/>(Local JSON Storage)"]
```

### Target End-to-End User Workflow

```mermaid
flowchart LR
    Open["Launch App"] --> Dash["Home Dashboard"]
    Dash --> Start["Tap 'Start calculation'"]
    Start --> Input["Enter Roof Area, Rainfall & Roof Type<br/>(Planned)"]
    Input --> Validate{"Valid Input?"}
    Validate -- "No" --> Error["Show Inline Validation Message"]
    Error --> Input
    Validate -- "Yes" --> Compute["Compute Harvestable Volume<br/>& Recommended Tank Size"]
    Compute --> Save["Save Record Locally<br/>(SharedPreferences)"]
    Save --> History["Review / Delete in History Tab"]
    Dash --> Guide["Read Harvesting Guide Tab"]
```

### Source Folder Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart                     # Application entry point
├── app.dart                      # RainWaterApp root widget & bottom navigation
├── theme/
│   └── app_theme.dart            # Material 3 light/dark ThemeData (seed: #177B86)
├── screens/
│   ├── dashboard_screen.dart     # Home dashboard with CTA card
│   ├── calculator_screen.dart    # Calculator screen (placeholder)
│   ├── history_screen.dart       # Saved history screen (placeholder)
│   └── guide_screen.dart         # Water harvesting guide screen (placeholder)
├── core/                         # Reserved for constants & shared configs
├── models/                       # Reserved for data models (e.g., calculation record)
├── providers/                    # Reserved for state management classes
├── routes/                       # Reserved for navigation helpers
├── services/                     # Reserved for calculation & local storage services
├── utils/                        # Reserved for formatters & validators
└── widgets/                      # Reserved for reusable UI components
```

---

## Database and Storage Schemas

### Current State
- **Cloud Database:** None. There is no Firebase, Firestore, Supabase, REST API, or SQL server connected to this project.
- **Local Database Status:** `shared_preferences: ^2.5.3` is already included in `pubspec.yaml`, and no read/write calls are wired yet in the Dart source code.

### Planned Local Storage Schema (`SharedPreferences`)

When persistence is implemented in upcoming milestones, all records will be stored locally on the device as serialized JSON:

| Storage Key | Type | Purpose |
|---|---|---|
| `rwc_calculations_v1` | `String` (JSON array) | Stores saved rooftop rainwater calculation records |
| `rwc_settings_v1` | `String` (JSON object) | Stores user preferences (units, theme mode override, default runoff coefficient) |

#### Planned Record Shape (`rwc_calculations_v1` item)

```json
{
  "id": "string (UUID or timestamp-based ID)",
  "title": "string (e.g., Main House Roof)",
  "roofAreaSqM": 120.0,
  "roofType": "concrete | metal | tile | asbestos",
  "runoffCoefficient": 0.85,
  "rainfallMm": 850.0,
  "harvestableLiters": 86700.0,
  "recommendedTankLiters": 10000,
  "createdAt": "ISO-8601 timestamp string"
}
```

#### Planned Settings Shape (`rwc_settings_v1`)

```json
{
  "areaUnit": "sqm | sqft",
  "rainfallUnit": "mm | in",
  "themeMode": "system | light | dark"
}
```

---

## Collection and Rules Summary

Because the application is **offline-first with no cloud backend**, there are **no remote database collections or Firestore/RTDB security rules** deployed in this repository.

| Collection / Key | Scope | Access Control | Validation Rules (Planned) |
|---|---|---|---|
| `rwc_calculations_v1` | On-device local storage (`SharedPreferences`) | App-sandboxed local read/write only; no network sync | Positive numeric `roofAreaSqM > 0`; `rainfallMm >= 0`; `0 < runoffCoefficient <= 1.0`; non-empty sanitized `title` |
| `rwc_settings_v1` | On-device local storage (`SharedPreferences`) | App-sandboxed local read/write only | Strict enum values for `areaUnit`, `rainfallUnit`, and `themeMode`; fallback to safe defaults if malformed |
| Cloud / Remote Collections | *None configured* | N/A | Will require authenticated per-user rules if cloud sync is added in the future |

### Repository & Data Handling Rules
- Never commit secrets, API keys, keystores, or `android/local.properties`.
- Never commit large generated binaries (`.apk` / `.aab`) unless explicitly requested.
- Never commit local environment logs or personal machine artifacts.

---

## Installation & Steps

### Prerequisites
- **Flutter SDK** (supporting Dart `^3.14.3`)
- **Android Studio / Android SDK & JDK 17** (for Android builds and emulator)
- **Google Chrome** (optional, for quick Web preview)
- **Git**

### Setup & Run Locally

```powershell
# 1. Clone the repository
git clone https://github.com/SanjuRashmigaa/testapp.git
cd testapp

# 2. Navigate to the Flutter project directory
cd Source-Code

# 3. Install dependencies
flutter pub get

# 4. Run static analysis
flutter analyze

# 5. Run widget/unit tests
flutter test

# 6. Preview on Web (Chrome)
flutter run -d chrome --web-port=8080

# 7. Run on a connected Android device or emulator
flutter run
```

> **Note:** If you are using a local template copy where the Flutter app resides inside `Source-Code/`, always execute `flutter` commands from inside `Source-Code/`.

---

## Building and Installing the APK

### 1. Build Debug APK (for quick testing)
```powershell
cd Source-Code
flutter build apk --debug
```
Output: `Source-Code/build/app/outputs/flutter-apk/app-debug.apk`

### 2. Build Release APK
```powershell
cd Source-Code
flutter build apk --release
```
Output: `Source-Code/build/app/outputs/flutter-apk/app-release.apk`

Optionally copy to the `apk/` folder:
```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\rainwater_calculator-1.0.0.apk
```

### 3. Build Release App Bundle (AAB, for Play Store)
```powershell
cd Source-Code
flutter build appbundle --release
```
Output: `Source-Code/build/app/outputs/bundle/release/app-release.aab`

### 4. Install APK on an Android Device

**Using ADB:**
```powershell
adb devices
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

**Using Flutter CLI:**
```powershell
cd Source-Code
flutter install
```

> **Signing Warning:** `Source-Code/android/app/build.gradle.kts` currently sets `signingConfig = signingConfigs.getByName("debug")` for the `release` build type so local release builds work out of the box. Configure a dedicated upload keystore and `key.properties` (excluded from Git) before distributing publicly or publishing to Google Play.

---

## Security Practices Implemented

- **Offline-First / Minimal Attack Surface:** `AndroidManifest.xml` does not request `INTERNET`, location, camera, contacts, or external storage permissions. Only the standard `ACTION_PROCESS_TEXT` `<queries>` intent is declared for Flutter text processing.
- **No Hardcoded Secrets or Credentials:** Zero API keys, backend tokens, or passwords exist in the repository.
- **Private Package Protection:** `pubspec.yaml` includes `publish_to: 'none'` to prevent accidental publishing to `pub.dev`.
- **Git Hygiene (`.gitignore`):** Flutter/Android build outputs, `.dart_tool/`, `.idea/`, `*.iml`, symbol/obfuscation maps, and generated release folders are ignored to prevent leaking local environment data.
- **Static Analysis Enabled:** `analysis_options.yaml` activates `package:flutter_lints/flutter.yaml` to catch common bugs and unsafe Dart patterns early.
- **Local App-Sandboxed Storage:** Planned persistence uses `shared_preferences`, which keeps data inside the OS application sandbox. *(Note: do not store sensitive secrets/credentials in `SharedPreferences` without encryption.)*
- **Debug Banner Disabled:** `debugShowCheckedModeBanner: false` is set in `MaterialApp`.

### Pending Security Hardening (Before Public Release)
- Replace debug signing in `android/app/build.gradle.kts` with a securely stored release keystore.
- Update `applicationId` from `com.example.rainwater_calculator` to a unique production domain ID.
- Implement strict client-side input validation and safe JSON deserialization (`try`/`catch` with schema checks) once the calculator and history storage are implemented.

---

## Future Enhancements

1. **Interactive Calculator Screen:** Add roof area input (m² / ft² toggle), roof material selector with standard runoff coefficients, monthly/annual rainfall input, and instant volume calculation.
2. **Tank Size Recommendation Engine:** Suggest practical tank capacities (e.g., 1,000 L to 25,000+ L) factoring in household size and estimated usage days.
3. **Local Persistence & History CRUD:** Wire `shared_preferences` to save, label, view, edit, and delete past calculation records offline.
4. **Rich Harvesting Guide:** Populate `GuideScreen` with runoff coefficient tables, filtration & first-flush basics, and seasonal maintenance checklists.
5. **Visualizations & Export:** Add monthly rainfall/collection charts and shareable PDF/CSV calculation summaries.
6. **Custom App Icon & Branding:** Supply `assets/icon.png` (1024×1024) and run `dart run flutter_launcher_icons`.
7. **Theme Switcher & Accessibility:** Add an in-app Light / Dark / System theme toggle and verify screen-reader semantics and contrast ratios.
8. **Optional Cloud Sync & Multi-Device Backup:** Add optional authentication and encrypted cloud backup only if multi-device sync is needed.
9. **Expanded Automated Testing:** Add unit tests for calculation formulas, storage serialization tests, and widget tests covering all four screens.

---

## Contributions

Contributions are welcome and should follow a clean, reviewable workflow:

1. **Fork or Branch:** Create a feature branch from `main` (e.g., `feat/calculator-form`, `fix/history-empty-state`, `docs/readme-update`).
2. **Code Quality:** Follow the rules in `Source-Code/analysis_options.yaml` (`flutter_lints`).
3. **Verify Locally:** Run the following inside `Source-Code/` before committing:
   ```powershell
   flutter analyze
   flutter test
   ```
4. **Conventional Commits:** Use clear, descriptive commit messages describing actual work completed (e.g., `feat(calculator): add roof area and rainfall inputs`, `test(core): add runoff formula unit tests`, `docs(readme): document storage schema`).
5. **No Secrets or Bloat:** Do not commit `.apk`/`.aab` binaries, `android/local.properties`, keystores, IDE files, or local logs.
6. **Open a Pull Request:** Describe what changed, why it was needed, how it was verified, and attach real screenshots for UI changes.

### Maintainer
- **SanjuRashmigaa** — `sanjurashmigaa.26bscit@kprcas.ac.in`
