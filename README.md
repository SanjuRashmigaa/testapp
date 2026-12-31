# Helpria — Local Community Help Requests

> An offline-first **Flutter** Android mobile application that connects neighbors to post, discover, and respond to local community help requests — built with Material 3 light/dark themes and local persistence.

---

## Project Metadata

| Field | Value |
|---|---|
| **Project Name** | Helpria (`helpria`) |
| **Package / Application ID** | `com.helpria.community` |
| **Version** | `1.0.0+1` |
| **Platform** | Android (Flutter) |
| **Repository URL** | https://github.com/SanjuRashmigaa/testapp.git |
| **Author / Maintainer** | SanjuRashmigaa (`sanjurashmigaa.26bscit@kprcas.ac.in`) |
| **Framework & Language** | Flutter / Dart (`sdk: '>=3.4.0 <4.0.0'`) |
| **UI System** | Material 3 (`useMaterial3: true`), System / Light / Dark Mode |
| **State Management** | `ChangeNotifier` (`HelpriaController`) + `ListenableBuilder` |
| **Local Storage / DB** | `shared_preferences: ^2.3.3` (JSON-serialized, app-sandboxed) |
| **Java / JVM Target** | Java 17 (`JVM_17`) |
| **Project Status** | Functional Offline-First Prototype (Seeded local data; no backend required) |
| **Publishing Visibility** | Private package (`publish_to: 'none'`) |

---

## Overview

**Helpria** is an Android mobile application designed to make everyday neighborhood mutual aid simple, fast, and safe. Whether a senior citizen needs groceries picked up, a neighbor needs a prescription collected, someone has a sudden car battery issue, or a student wants evening tutoring, **Helpria** gives local communities a structured place to post help requests and offer assistance.

This edition runs completely **offline-first** using `SharedPreferences` local storage with realistic pre-seeded sample requests so the app is immediately usable on first launch — no login wall, no cloud dependencies, and no `INTERNET` permission required in the release manifest. Users can browse, search, filter by category/urgency/neighborhood, post and edit their own requests, offer or withdraw help, bookmark important posts, flag unsafe content locally, customize their neighbor profile, and toggle Light/Dark/System themes.

---

## Objectives

1. **Streamline Neighborhood Help Coordination:** Replace scattered group chats with structured help request cards containing category, urgency, neighborhood, timeframe, and clear status.
2. **Encourage Safe & Fast Responses:** Give helpers a one-tap detail view with an inline **Offer to Help** sheet, status timeline (`Open → In Progress → Completed`), and built-in community safety tips.
3. **Operate Reliably Offline:** Persist all requests, offers, bookmarks, flags, profile data, and preferences locally on the device without needing constant network connectivity.
4. **Prioritize Privacy & Simplicity:** Avoid collecting unnecessary personal data, require zero sensitive runtime permissions, and prevent accidental sharing of sensitive info with in-app privacy hints.
5. **Maintain Clean Engineering Standards:** Use modular folders (`core/`, `models/`, `providers/`, `screens/`, `services/`, `theme/`, `utils/`, `widgets/`), strict lint rules (`flutter_lints`), and automated unit & widget tests.

---

## End-Users and Capabilities

| End-User Group | Primary Needs | Capabilities in Helpria |
|---|---|---|
| **Neighbors Requesting Help** | Ask nearby residents for quick assistance | Post validated requests with category, urgency, area, timeframe & drop-off note; edit, resolve, reopen, or delete own posts |
| **Community Volunteers / Helpers** | Find urgent local needs they can support | Browse & search feed; filter by category, urgency, open-only, or neighborhood; submit or withdraw help offers; track active offers under **Activity → Helping** |
| **Senior Citizens & Caregivers** | Simple, readable, accessible interface | High-contrast Material 3 UI, Light/Dark modes, large clear touch targets, saved bookmarks for quick access |
| **Neighborhood Organizers** | Keep community posts safe & accurate | Copy formatted summaries for sharing (`Clipboard`); flag suspicious/unsafe posts locally; manage demo/local data from **Profile & Safety** |

---

## Implemented Features

### 1. Splash Screen & Branding (`SplashScreen`, `HelpriaLogo`)
- Animated blue/white/light-grey splash screen featuring the custom **HelpriaLogo** emblem, **Helpria** wordmark, and exact tagline **`"Connect , Help , Support."`**.
- Matches the native Android launch background (`launch_background.xml`) with a smooth fade/scale transition directly into the main feed once local data initializes.

### 2. Local Authentication (`LoginScreen`, `RegisterScreen`, `LogoutScreen`, `AuthService`)
- **Login Page (`LoginScreen`):** Email & password validation, password visibility toggle, inline generic error banner (prevents account enumeration), and link to Registration.
- **Registration Page (`RegisterScreen`):** Full name, email, phone, neighborhood, password with live **strength meter**, confirm password match check, community safety checkbox, and duplicate email detection.
- **Logout Page (`LogoutScreen`):** Dedicated sign-out confirmation page accessible from **Profile → Account → Log Out**, displaying active user info and local data privacy reassurance.
- **Local Password Security (`SecurityUtils`):** Passwords are never stored in plaintext — each account generates a random 16-byte salt (`Random.secure()`) and stores an iteratively stretched SHA-256 hash verified with constant-time comparison.

### 3. Home Dashboard & 5-Tab Bottom Navigation (`HomeDashboardScreen`, `DashboardFeatureCard`)
- Blue gradient welcome hero card with user greeting, `"Connect , Help , Support."` tagline, live `Open / In Progress / Completed` counts, and **Ask Help** quick action.
- **Five main functionality cards:**
  1. **Browse Help Requests** (featured card with live open count)
  2. **Post Request** (jumps to validated request form)
  3. **Offer Help** (jumps to Requests filtered to open-only)
  4. **My Activity** (Posted, Helping, and Saved summary count)
  5. **Profile & Safety** (profile, theme, safety guidelines & logout)
- **Community Help Requests Feed & Search on Home:** Displays **all available community help requests** (excluding private drafts and respecting the neighborhood-only preference) using styled `RequestCard` items with an inline **search bar (title & category)**, quick category chips, live match count, bookmarking, and tap-to-open details.
- Persistent **5-tab bottom navigation bar:** `Home`, `Requests`, `Post`, `Activity`, `Profile`.

### 4. Community Help Feed (`FeedScreen`)
- **Local Support Hub Banner:** Displays live counts of `Open`, `In Progress`, and `Completed` requests with a quick **Ask Help** button.
- **Live Search:** Instant keyword filtering across title, description, neighborhood, category, and requester name.
- **4-Filter Modal Sheet (`RequestFilterSheet`):** Filter requests independently or together by **Location**, **Category**, **Urgency Level** (`Low`, `Medium`, `High`, `Urgent`), and **Request Status** (`Open`, `In Progress`, `Completed`), complete with a live matching count button (`Show X Results`), badge counter, and removable active filter chips.
- **Rich Request Cards (`RequestCard`):** Shows category pill, urgency badge, status badge, neighborhood, timeframe, relative timestamp (`timeAgo`), offer count, bookmark toggle, local safety flag indicator, and an inline **Offer Help** button (turning into **Offering Help • Withdraw** once offered) on every available request.

### 5. Create & Edit Request (`CreateRequestScreen`)
- Full validated help request form supporting both **new posts** and **editing** existing requests owned by the user.
- Explicit inputs for all five core fields:
  - **Title** (5–80 chars)
  - **Description** (15–600 chars)
  - **Category** (synchronized dropdown menu + quick choice chips across all 7 categories)
  - **Location** (neighborhood/street area with a one-tap **My area** autofill button)
  - **Urgency Level** (`Low`, `Medium`, `High`, `Urgent` segmented selector with color-coded response priority hint)
- Optional **Preferred timeframe** and **meeting/drop-off note**, a live **Preview request card** toggle, and an inline **Privacy Tip**.
- **Save & Publish / Save Draft Actions:**
  - **Submit & Publish Request** saves the record to the local database (`helpria_requests_v1`) with status `Open` so it immediately appears on the community feed.
  - **Save as Draft** stores the record privately (`Draft`) in `Activity → Posted` until the author publishes it from the detail or edit screen.

### 3. Request Detail, Offers & Status Timeline (`RequestDetailScreen`)
- Full description, neighborhood, timeframe, optional contact note, and requester metadata.
- Visual **Status Timeline** (`Open → In Progress → Completed`) with an owner-only segmented switcher to transition directly between all three statuses.
- **Offer to Help** modal bottom sheet for neighbors; automatically advances `Open` requests to `In Progress`.
- **Withdraw My Offer** option; automatically returns request to `Open` when no other active offers remain.
- **Owner Offer Management:** Requesters can view all incoming community offers, **Accept** (advances request to `In Progress`), **Decline**, or **Mark Help Completed** (resolves the request), with owner-only permission checks in `HelpriaController`.
- **Owner Controls:** Edit, delete (with confirmation dialog), mark as resolved, or reopen.
- **Copy Summary / Share** to clipboard and **Report / Flag** safety dialog (persisted locally).

### 7. My Activity (`ActivityScreen`)
- Three-tab view tracking:
  - **Posted:** Requests created by the local user, with inline **Status chips (`Open` / `In Progress` / `Completed`)**, **Edit**, and **Delete** (with confirmation dialog & **Undo** restore) buttons.
  - **Helping:** Requests where the user has an active offer.
  - **Saved:** Bookmarked requests.
- Ownership checks (`editOwnRequest`, `deleteOwnRequest`) prevent modifying or deleting another neighbor's request.

### 8. My Offers (`MyOffersScreen`)
- Dedicated page accessible from **Activity** and **Profile → My Offers** displaying every help offer submitted by the current user.
- Includes live summary counters (`Total`, `Pending`, `Accepted`, `Done`), status filter chips (`All`, `Offered`, `Accepted`, `Declined`, `Completed`, `Withdrawn`), inline **Withdraw**, and tap-to-open request details.

### 9. Real-Time Private Messaging (`PrivateChatScreen`)
- Private coordination chat strictly restricted to the **requester** and the **accepted volunteer** (`OfferStatus.accepted` / `completed`).
- Powered by reactive broadcast streams (`watchMessagesForOffer`, `watchTypingForOffer`) with `StreamBuilder` so sent and received messages appear **instantly in real time** alongside delivery checkmarks (`Icons.done_all_rounded`) and a live typing indicator.
- Includes a local **Simulate incoming reply** button (`AppBar`) for testing real-time incoming messages offline without a backend server.
- Accessible from **Request Details** (accepted offer card) and **My Offers** (`Message` button), with a privacy reminder banner, `500`-char message limit, and cascade cleanup when a request is deleted.

### 10. Notifications (`NotificationsScreen`)
- Automatically creates persistent in-app notifications when:
  - A help offer is **accepted** (`NotificationType.offerAccepted`).
  - A **new private message** arrives (`NotificationType.newMessage`).
- Live unread badge on the **Home** bell icon, global floating toast alerts via `notificationStream`, **Unread** filter chip, **Mark all read**, **Clear all**, and tap-to-open navigation directly into the relevant chat or request.

### 11. Request Tracking & History (`RequestTrackingScreen`)
- Dedicated tracking page showing the **current status** (`Open`, `In Progress`, `Completed`) and full **chronological status history** for every help request.
- Summary counts banner, **All Requests / My Requests** scope toggle, status filter chips, 3-step visual progress bar, and expandable timeline rows with status badge, note, actor name, and timestamp.
- Automatically records persistent history entries (`helpria_history_v1`) on create, publish, edit, status change, offer submit/withdraw/accept/decline/complete, and bootstraps initial history for seeded requests.

### 12. Profile, Preferences & Safety (`ProfileScreen`, `UserAvatar`)
- Displays the user's **name**, tappable **profile picture** (`UserAvatar` with 6 curated preset avatars or optional validated `http(s)` image URL), **location** (`neighborhood`), bio, volunteer `skills` chips, and live `Posted / Helping / Saved` counters.
- **Inline My Request History:** Shows the user's recent posted requests directly on the profile page with status badges and tap-to-open details, plus a **View all** link to the full `RequestTrackingScreen`.
- Appearance switcher (**System / Light / Dark**), **My neighborhood only** feed filter toggle, and **Highlight urgent requests** preference.
- **Community Safety Guidelines** card, Firebase cloud database status indicator, and **Reset Demo Data** / **Clear All Local Posts** controls with confirmation dialogs.

### 6. Automated Tests & Verification
- Unit tests for model JSON serialization & fallback parsing (`test/models_test.dart`).
- Unit tests for form input validators (`test/validators_test.dart`).
- Unit tests for controller state transitions, offers, bookmarks, flags, and filters (`test/controller_test.dart`).
- Widget tests verifying the splash screen logo, tagline, and transition (`test/splash_screen_test.dart`) plus main shell navigation (`test/widget_test.dart`).
- Verified with **Flutter 3.50.4 / Dart 3.14.4**: `flutter analyze` → `No issues found!`, `flutter test` → `13/13 All tests passed!`.

---

## Technical Stack

| Category | Technology / Package | Version / Purpose |
|---|---|---|
| **Framework & Language** | Flutter / Dart | `sdk: '>=3.4.0 <4.0.0'` |
| **UI Design System** | Material 3 (`package:material_ui/material_ui.dart` `^1.14.0`) | Modern blue (`#1D4ED8` / `#2563EB`), white (`#FFFFFF`), and light grey (`#F3F4F6`) palette with dark mode |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` | Lightweight, testable reactive state (`HelpriaController`, `AuthService`) |
| **Crypto / Password Hashing** | `crypto` | `^3.0.3` — salted, stretched SHA-256 local password hashing |
| **Cloud Backend (Ready to Connect)** | `firebase_core`, `firebase_auth`, `cloud_firestore` | `^3.10.0` / `^5.4.0` / `^5.6.0` — stores `users`, `requests`, `offers`, `messages`, `history`, `notifications` *(requires your `google-services.json` / `firebase_options.dart`)* |
| **Local Storage (Offline Fallback)** | `shared_preferences` | `^2.3.3` (resolved `2.5.6`) — automatic offline-first JSON storage when Firebase isn't configured |
| **Linting / Static Analysis** | `flutter_lints` | `^6.0.0` via `analysis_options.yaml` |
| **Testing** | `flutter_test` | Unit & widget testing with mocked `SharedPreferences` |
| **Android Build** | Gradle 8.11.1, AGP 8.9.1, Kotlin 2.1.0 | Java 17 / `JVM_17`, `com.helpria.community` |
| **Version Control** | Git & GitHub | `https://github.com/SanjuRashmigaa/testapp.git` |

---

## Architecture & Workflow Diagram

### Application Architecture

```mermaid
flowchart TD
    Main["lib/main.dart<br/>runApp(HelpriaApp)"] --> App["lib/app.dart<br/>HelpriaApp + NavigationBar (4 Tabs)"]
    App --> Ctrl["lib/providers/helpria_controller.dart<br/>HelpriaController (ChangeNotifier)"]
    App --> Theme["lib/theme/app_theme.dart<br/>AppTheme (Light & Dark Material 3)"]

    App --> Feed["FeedScreen<br/>(Search, Filter, Cards)"]
    App --> Create["CreateRequestScreen<br/>(Create / Edit Form)"]
    App --> Activity["ActivityScreen<br/>(Posted / Helping / Saved)"]
    App --> Profile["ProfileScreen<br/>(Profile, Theme, Safety)"]

    Feed --> Detail["RequestDetailScreen<br/>(Timeline, Offers, Flag)"]
    Activity --> Detail

    Ctrl --> Storage["lib/services/local_storage_service.dart<br/>LocalStorageService"]
    Storage --> Seed["lib/services/seed_data.dart<br/>SeedData"]
    Storage --> Prefs["SharedPreferences<br/>(App-Sandboxed JSON)"]
```

### End-to-End Request & Help Workflow

```mermaid
flowchart LR
    Open["Open Helpria"] --> Browse["Browse / Filter Feed"]
    Browse --> Post["Post New Request<br/>(Validated Form)"]
    Post --> FeedLive["Listed as 'Open'"]
    Browse --> Detail["Open Request Details"]
    Detail --> Offer["Submit 'Offer to Help'"]
    Offer --> InProg["Status -> 'In Progress'"]
    InProg --> Resolve["Owner Marks 'Completed'"]
    InProg --> Withdraw["Helper Withdraws<br/>(Returns to 'Open')"]
    Detail --> Flag["Report / Flag Locally"]
```

### Project Folder Structure

```text
.
├── Source-Code/
│   ├── android/                  # Gradle Kotlin DSL, Manifest, MainActivity, resources
│   ├── lib/
│   │   ├── main.dart             # App entry point
│   │   ├── app.dart              # Root HelpriaApp shell & bottom navigation
│   │   ├── core/constants.dart   # App constants, storage keys, validation limits
│   │   ├── theme/app_theme.dart  # Material 3 light & dark ThemeData
│   │   ├── models/               # HelpRequest, HelpOffer, RequestFlag, UserProfile, AppSettings
│   │   ├── providers/            # HelpriaController (ChangeNotifier)
│   │   ├── services/             # LocalStorageService, SeedData
│   │   ├── utils/                # Validators, Formatters
│   │   ├── widgets/              # RequestCard, StatusBadge, UrgencyBadge, CategoryPill, EmptyState
│   │   └── screens/              # Feed, Create, Detail, Activity, Profile
│   ├── test/                     # Unit & widget test suites
│   ├── analysis_options.yaml     # Dart/Flutter lint configuration
│   └── pubspec.yaml              # Dependencies & package metadata
├── apk/                          # Output location for built APKs (git-ignored)
├── assets/                       # Documentation screenshots & media
└── README.md                     # Project documentation
```

---

## Database and Storage Schemas

**Helpria** uses **local app-sandboxed JSON storage** via `SharedPreferences` (no remote SQL or cloud database required in this offline-first release). On first launch, `SeedData` populates realistic sample community requests and offers. All decoders safely skip malformed entries and fall back to defaults if JSON is corrupted.

### Local Storage Keys

| Key | Value Type | Description |
|---|---|---|
| `helpria_requests_v1` | JSON Array string | All local community help requests |
| `helpria_offers_v1` | JSON Array string | All neighbor offers linked to `requestId` |
| `helpria_messages_v1` | JSON Array string | Private messages scoped to `offerId` (requester & accepted volunteer only) |
| `helpria_notifications_v1` | JSON Array string | In-app alerts for new messages and accepted help offers (`isRead`, `type`, `requestId`, `offerId`) |
| `helpria_history_v1` | JSON Array string | Persistent status history timeline events per `requestId` (`status`, `note`, `actorName`, `timestamp`) |
| `helpria_bookmarks_v1` | `List<String>` | IDs of bookmarked/saved requests |
| `helpria_flags_v1` | JSON Array string | Local safety flags submitted for requests |
| `helpria_profile_v1` | JSON Object string | Local user profile & volunteer skills |
| `helpria_settings_v1` | JSON Object string | Theme mode, urgent highlight, neighborhood-only filter |
| `helpria_accounts_v1` | JSON Array string | Locally registered accounts (`id`, `fullName`, `email`, `phone`, `neighborhood`, `salt`, `passwordHash`) |
| `helpria_session_v1` | `String` | Currently signed-in account `id` (cleared on logout) |

### `HelpRequest` Schema (`helpria_requests_v1` item)

```json
{
  "id": "req-101",
  "title": "Pick up prescription from Apollo Pharmacy",
  "description": "Need a neighbor to pick up a paid prescription slip...",
  "category": "groceries | medical | elderlyCare | transport | repairs | tutoring | emergency",
  "urgency": "low | medium | high | urgent",
  "status": "open | inProgress | completed",
  "neighborhood": "Greenview Heights",
  "timeframe": "Today, before 7:00 PM",
  "requesterId": "neighbor-meena",
  "requesterName": "Meena R.",
  "createdAt": "2026-12-31T10:30:00.000Z",
  "contactNote": "Leave at Block B reception; optional",
  "updatedAt": "2026-12-31T11:00:00.000Z | null"
}
```

### `HelpOffer` Schema (`helpria_offers_v1` item)

```json
{
  "id": "off-201",
  "requestId": "req-102",
  "helperId": "neighbor-karthik",
  "helperName": "Karthik V.",
  "message": "Heading to the market around 9 AM Sunday.",
  "status": "offered | accepted | completed | withdrawn",
  "createdAt": "2026-12-31T09:00:00.000Z"
}
```

### `RequestFlag` Schema (`helpria_flags_v1` item)

```json
{
  "requestId": "req-103",
  "reason": "Spam or misleading post",
  "createdAt": "2026-12-31T11:10:00.000Z"
}
```

### `UserProfile` & `AppSettings` Schemas

```json
// helpria_profile_v1
{
  "id": "local-user",
  "displayName": "Sanju Neighbor",
  "neighborhood": "Greenview Heights",
  "bio": "Happy to lend a hand with errands, tutoring, and tech help.",
  "skills": ["Groceries & Errands", "Tutoring & Mentoring", "Tech Help"],
  "avatarPresetId": "initials | helper | community | star | shield | home",
  "photoUrl": "https://example.com/avatar.png (optional)"
}

// helpria_settings_v1
{
  "themeMode": "system | light | dark",
  "urgentAlertsEnabled": true,
  "neighborhoodOnly": false
}
```

---

## Collection and Rules Summary

The repository includes production-ready Cloud Firestore security rules ([Source-Code/firestore.rules](Source-Code/firestore.rules)) and composite indexes ([Source-Code/firestore.indexes.json](Source-Code/firestore.indexes.json)), ready to deploy once connected to your Firebase project:

| Firestore Collection | Local Fallback Key | Access Control & Security Rules (`firestore.rules`) |
|---|---|---|
| `users/{userId}` | `helpria_accounts_v1` / `helpria_profile_v1` | Read by signed-in users; create/update/delete **owner only** (`request.auth.uid == userId`). Passwords managed strictly by Firebase Auth. |
| `requests/{requestId}` | `helpria_requests_v1` | Published requests readable by signed-in users; drafts private to requester. Create/update/delete **requester only** with title/description length & status checks (`draft`, `open`, `inProgress`, `completed`). |
| `offers/{offerId}` | `helpria_offers_v1` | Readable by helper or requester only. Helper creates (`offered`) & can withdraw; requester can `accepted`, `declined`, or `completed`. |
| `messages/{messageId}` | `helpria_messages_v1` | Strictly readable & creatable by **requester or accepted volunteer** when linked offer status is `accepted` or `completed`. Immutable (`update, delete: if false`). |
| `history/{entryId}` | `helpria_history_v1` | Append-only status audit trail (`update, delete: if false`). |
| `notifications/{id}` | `helpria_notifications_v1` | Read/update/delete **recipient only** (`resource.data.recipientId == request.auth.uid`). |

### Connecting Your Own Firebase Project
1. Install the FlutterFire CLI: `dart pub global activate flutterfire_cli`
2. Run inside `Source-Code/`:
   ```powershell
   flutterfire configure
   ```
   This creates `lib/firebase_options.dart` and places `android/app/google-services.json`.
3. Enable **Authentication → Email/Password** and **Cloud Firestore** in the Firebase Console.
4. Deploy security rules and indexes:
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes
   ```
5. Pass `options: DefaultFirebaseOptions.currentPlatform` to `FirebaseBootstrap.tryInitialize(...)` in `Source-Code/lib/main.dart`.

> **Current Status:** Because this repository intentionally contains **no hardcoded Firebase credentials**, Helpria automatically detects the missing project config and runs cleanly in **Offline Local Storage** mode (shown under **Profile → Cloud Database**). Once you run `flutterfire configure`, the tile flips to **Firebase Connected**.

---

## Installation & Steps

### Prerequisites
- **Flutter SDK** (stable 3.x supporting Dart `>=3.4.0 <4.0.0`)
- **Android Studio / Android SDK & JDK 17**
- **Android Emulator** or physical Android phone (USB debugging enabled)
- **Git**

### Run Locally

```powershell
# 1. Clone the repository
git clone https://github.com/SanjuRashmigaa/testapp.git
cd testapp

# 2. Enter the Flutter app folder
cd Source-Code

# 3. Install dependencies
flutter pub get

# 4. Run static analysis
flutter analyze

# 5. Run unit & widget tests
flutter test

# 6. Run on a connected Android device or emulator
flutter run
```

---

## Building and Installing the APK

### 1. Build Debug APK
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

Copy to the `apk/` folder as `Helpria.apk` (git-ignored):
```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\Helpria.apk
```

### 2b. Automated Cloud Build (GitHub Actions)
A workflow at [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) automatically analyzes, tests, builds, and uploads **`Helpria.apk`** as a downloadable artifact (`Helpria-APK`) on every push to `main` — useful when building from a machine without Android Studio / Android SDK installed.

### 3. Build Release App Bundle (AAB, for Play Store)
```powershell
cd Source-Code
flutter build appbundle --release
```
Output: `Source-Code/build/app/outputs/bundle/release/app-release.aab`

### 4. Install on an Android Device

**Using ADB:**
```powershell
adb devices
adb install -r ..\apk\Helpria.apk
```

**Using Flutter CLI:**
```powershell
cd Source-Code
flutter install
```

> **Note on Release Signing:** `Source-Code/android/app/build.gradle.kts` uses Flutter's debug signing config for local release builds so testing works out of the box. Before publishing to Google Play, configure a private upload keystore and `android/key.properties` (already ignored in `.gitignore`).

---

## Security Practices Implemented

- **Zero Unnecessary Permissions (Main Manifest):** `Source-Code/android/app/src/main/AndroidManifest.xml` does **not** request `INTERNET`, location, camera, contacts, SMS, or external storage permissions in release builds. *(Debug/profile manifests only include `INTERNET` for Flutter hot reload/DevTools.)*
- **Backup Disabled (`android:allowBackup="false"`):** Prevents unencrypted automatic device cloud backups of local app data.
- **Local Credential Protection & Brute-Force Lockout:** `AuthService` derives local password hashes using random per-user 16-byte salts (`Random.secure()`) and **HMAC-SHA256** key stretching (`2,048` rounds), verifies in constant time, strips unsafe control characters (`SecurityUtils.sanitizeInput`), returns generic login errors to prevent account enumeration, enforces a **5-attempt → 30s lockout** per email, and expires stored sessions after **7 days**.
- **Hardened Cloud Firestore Rules (`firestore.rules`):** Default-deny catch-all (`match /{document=**} { allow read, write: if false; }`), strict `hasOnly(...)` field allow-lists (no mass assignment), enum validation (`category`, `urgency`, `status`), immutable ID/owner/timestamp guards, self-offer blocking (`helperId != requesterId`), owner-only draft & draft-history reads, immutable messages/history logs, and participant-only message access.
- **Centralized Error Handling & Recovery:** `AppErrorHandler` maps `FirebaseAuthException`, `FirebaseException`, `FormatException`, and unexpected exceptions to safe, user-friendly messages without exposing stack traces. `main.dart` installs `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and a fallback `ErrorWidget.builder`. `HelpriaController` captures errors into a dismissible/retryable `MaterialBanner` in `HelpriaApp`.
- **Strict Input Validation & Length Limits:** All text inputs (request titles, descriptions, neighborhoods, offer messages, profile fields, contact notes, email, phone, password strength, confirm password) enforce bounds and format checks via `Validators`.
- **Safe Local Deserialization:** `LocalStorageService` wraps JSON decoding in `try`/`catch` blocks, validates required keys (`id`, `title`, `requestId`), skips malformed items, and falls back to safe defaults.
- **Plain-Text Safe Rendering:** All user-generated text is rendered with native Flutter `Text` widgets (no WebView / raw HTML evaluation).
- **No Hardcoded Secrets or Credentials:** Zero API keys, tokens, or passwords are stored in source control.
- **Git Hygiene & Secret Protection:** `.gitignore` excludes `*.apk`, `*.aab`, `*.jks`, `*.keystore`, `key.properties`, `local.properties`, and local log files.
- **In-App Safety & Privacy Features:** Includes a privacy tip banner on the post form, a **Report / Flag** workflow on every request, and a **Community Safety** guidelines section in the Profile screen.
- **Package Protection:** `publish_to: 'none'` in `pubspec.yaml` prevents accidental publishing.
- **Static Analysis:** `analysis_options.yaml` enables `flutter_lints` plus `avoid_print`, `prefer_const_constructors`, and `prefer_final_fields`.

### Security Hardening Before Public Production Release
- Replace debug signing in `android/app/build.gradle.kts` with a securely stored release keystore.
- If a cloud backend is added, enforce server-side authentication, authorization rules, rate limiting, and content moderation.

---

## Future Enhancements

1. **Cloud Sync & Real-Time Backend:** Optional Firebase Auth + Firestore (or Supabase) integration so neighbors across different phones see live requests and offers.
2. **Push Notifications:** Real-time alerts for nearby urgent/emergency requests and incoming help offers.
3. **Interactive Neighborhood Map:** Optional approximate area pin/radius view (without exposing exact street addresses).
4. **In-App Messaging / Chat:** Private chat between requester and accepted helper without revealing phone numbers.
5. **Helper Acceptance Flow & Ratings:** Allow requesters to explicitly accept/complete offers and build community trust badges.
6. **Custom App Icon & Splash Screen:** Branded Helpria launcher icon and adaptive Material You icon.
7. **Localization (i18n):** Multi-language support for diverse local communities.
8. **Accessibility & Voice Input:** Full screen-reader audit, dynamic font scaling checks, and voice-to-text posting.

---

## Contributions

1. Create a feature branch from `main` (e.g., `feat/helper-accept-flow`, `fix/filter-chip-wrap`, `docs/update-readme`).
2. Follow the repository lint rules (`Source-Code/analysis_options.yaml`).
3. Verify changes locally inside `Source-Code/`:
   ```powershell
   flutter analyze
   flutter test
   ```
4. Use clear Conventional Commit messages (e.g., `feat(feed): add sort by urgency`, `fix(storage): handle empty cache`, `test(detail): verify flag submission`).
5. Never commit secrets, keystores, `local.properties`, or large APK/AAB binaries.
6. Open a pull request describing the change, verification output, and screenshots for UI updates.

### Maintainer
- **SanjuRashmigaa** — `sanjurashmigaa.26bscit@kprcas.ac.in`
