# MySchool '19 PRO APK - Reverse Engineering Analysis

## Overview
Reverse engineering analysis of the MySchool '19 PRO Android application (package: `com.myschool.cbt`, version 4.0.2, API level 11-26).

## Analysis Results

### Package Information
- **Package Name**: `com.myschool.cbt`
- **Version Code**: 19
- **Version Name**: 4.0.2
- **Min SDK**: 11 (Android 3.0 Honeycomb)
- **Target SDK**: 26 (Android 8.0 Oreo)

### Activities (30 total)
The application contains 30 activities organized under the `com.myschool.activities` namespace, with a sub-package `com.myschool.pm` for messaging-related activities.

Key activities include:
- `SplashScreenActivity` - Main entry point
- `LoginActivity` / `RegisterActivity` - Authentication
- `DashboardActivity` - Main application dashboard
- `ExamActivity` and variants - Examination functionality
- `AccountActivity` / `EditProfileActivity` - User profile management
- `SelectSubjectActivity` - Subject selection
- `ExamIndexActivity` / `CustomExamActivity` - Exam management

### Permissions (6 total)
The application requests 6 dangerous permissions:
1. `android.permission.GET_ACCOUNTS`
2. `android.permission.INTERNET`
3. `android.permission.ACCESS_NETWORK_STATE`
4. `android.permission.CALL_PHONE`
5. `android.permission.READ_CONTACTS`
6. `android.permission.READ_PROFILE`

### Services and Receivers
- **Services**: 0 declared
- **Receivers**: 0 declared

All functionality appears to be activity-based with no background services or broadcast receivers.

### Signing / distribution
The supplied APK is **v1-only** and signed with the standard Android debug
certificate (`O=Android, OU=Android, CN=Android`). Its `BuildConfig` says
`BUILD_TYPE=release` and `DEBUG=false`, so it is a release build re-signed with a
debug key, not the Play artifact. It shares `com.myschool.cbt` with 8.2.2 but not
the signer, so this exact install cannot update in place. Full evidence:
`APP_FEATURES/REA_VERIFICATION.md`.

### Directory Structure
The analysis output is organized in `/c/Users/HP/Downloads/MySchool_ReverseEngineered/`:
- `AndroidManifest.info` - General manifest information
- `activities.txt` - Full list of 30 activities with categories
- `activity_launch_modes.txt` - Launch mode configuration for each activity
- `permissions.txt` - All 6 requested permissions with usage analysis
- `services.txt` - Service declaration status (none found)
- `receivers.txt` - Receiver declaration status (none found)
- `packages.txt` - Package structure hierarchy
- `README.md` - This file

### Tools Used
- **REA 6.10.1** + **JADX headless provider 0.7.1** for manifest, DEX, signature
  and method verification (`APP_FEATURES/REA_VERIFICATION.md`)
- **androguard** Python library for the early APK inventory
- Custom analysis script: `analyze_apk.py`

### Notes
- Target SDK 26 indicates compatibility with Android 8.0 and below
- Min SDK 11 indicates support since Android 3.0
- No services or receivers declared suggests a relatively simple app architecture
- The `pm` package activities suggest private messaging/chat functionality
---

## Complete feature export + reusable code (latest)

The full feature analysis and a dependency-free reusable Android implementation now live in:

- **`APP_FEATURES/FEATURES.md`** — all 53 features with the original classes/methods and evidence.
- **`APP_FEATURES/API_CONTRACT.md`** — every recovered endpoint, parameter and response shape.
- **`APP_FEATURES/EVIDENCE/`** — 139 decompiled class/method sources, class/method index, exact SQLite schema.
- **`APP_FEATURES/reusable-app/`** — buildable Android project containing:
  - `core/` — config, HTTP client, session, device ID, validation, local notifications, web viewer,
  - `db/` — bundled 45,938-question SQLite bank + DAOs,
  - `model/` — user, subject, question, exam, news, event, message, order,
  - `feature/` — auth, activation, profile, question sync, exam, scoring, study, syllabus,
    news/events, notifications (PM badge + FAQ toggle + local alerts), private messaging,
    payments, FAQ, ranking, brochure, contact, services, settings, images, calculator,
  - `ui/` — working Login, Register, Dashboard, Exam setup/custom/runner/result/review,
    Study, News, Inbox, Ranking, Syllabus, FAQ, Brochure, Payment, Services, Contact,
    Settings and Profile screens,
  - `app/src/main/assets/Myschool_question_db_2.db` and `exam_images/` (all 2,709 images),
  - Gradle build files and a full `AndroidManifest.xml`.

The new work is additive: the earlier question, image, syllabus and JAMB package exports in
`By_Subject/`, `By_Exam_Body/`, `JAMB/`, `New_Questions/`, `SYLLABUS/` and `exam_images/` were
left untouched.

---

## New app (8.2.2) — upgrades, News & Updates and UI/UX

The newer `Myschool.apk` (`com.myschool.cbt` **8.2.2 / code 84**, Flutter, minSdk 24 / target 36)
was analysed as a Play base split. See:

- **`APP_FEATURES/REA_VERIFICATION.md`** — exact JADX/REA verification of both APKs:
  signatures, 50 components, 28 runtime plugins, 116 Flutter assets, the missing
  `libapp.so`, old `AppConstants` endpoints, and the signing/migration caveat.
- **`APP_FEATURES/NEW_VERSION_FEATURES.md`** — durable one-page inventory of every
  new-version feature, what is implemented, and where the evidence lives.
- **`APP_FEATURES/NEW_APP_8.2.2_UPGRADES.md`** — 14 upgrade groups (FCM push, Google/Apple
  sign-in, Play Billing + Google Pay + Flutterwave + Paystack, video lessons, five simulators,
  AI entry point, leaderboard/badges, News & Updates, math rendering, offline drift DB, dark
  mode), a News & Updates deep dive, a full UI/UX component/style inventory, and an evidence
  index.
- **`APP_FEATURES/new-app-full/`** — the reusable Flutter app (52 Dart files, ~9,000 lines):
  login/registration/activation, dashboard, five exam simulators with timer/palette/review,
  study + syllabus + calculator, News & Updates and article reader, notification centre,
  video lessons, documents, payments entry points, community chat, leaderboard,
  AI tutor, FAQ, brochure/contact/services and profile/settings. Demo mode is the default;
  external providers are adapter points. Run with `flutter run` or
  `flutter run --dart-define=DEMO=false` for the live API.
- **`APP_FEATURES/new-app-ui-kit/`** — the original, smaller UI kit kept for reference
  (design tokens, news feeds, article WebView, notification centre and dashboard components).
- **`APP_FEATURES/EVIDENCE/new_app_8.2.2/`** — package inventory JSON, the 250-package Dart
  list, bundled screenshots (`screen1..4`), news/event art and simulator icons, plus
  `APK_SHA256.txt`. The raw `classes.dex` / `resources.arsc` / `assets/` extraction stays in
  the local workspace and is excluded from the published repo.

Limitation: the base split has **no `lib/arm64-v8a/libapp.so`** (the Dart AOT snapshot), so the
exact Dart source is not recoverable from it; the Flutter app is an evidence-based
reconstruction. See §6 of the upgrade document for how to recover the real Dart code from a
universal APK or the device's ABI split. Features that require third-party credentials
(FCM, OAuth, Play Billing, gateways, biometrics, AI) ship as clearly marked adapter points,
not fake integrations.
