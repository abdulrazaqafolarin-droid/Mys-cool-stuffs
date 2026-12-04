# MySchool — feature reimplementation & UI reconstruction

Evidence-based reimplementation of the feature set of the **MySchool CBT** Android app
(`com.myschool.cbt`), plus a reconstructed **Flutter UI kit** for the newer 8.2.2 redesign.

This repository contains **code and documentation only**. It does not redistribute the original
APK, question bank, exam images, screenshots, or any other proprietary content.

---

## What is here

```
APP_FEATURES/
├── FEATURES.md                    53-feature catalogue (old native app, v4.0.2)
├── API_CONTRACT.md                recovered endpoints, parameters and response shapes
├── NEW_VERSION_FEATURES.md        full feature inventory of the Flutter 8.2.2 app
├── NEW_APP_8.2.2_UPGRADES.md      14 upgrade groups + News & Updates deep dive + UI/UX specs
├── reusable-app/                  dependency-free Java implementation (Android SDK + org.json + SQLite)
└── new-app-ui-kit/                Flutter reconstruction: design tokens, news/updates, notifications
```

### Old app — `reusable-app/`

Java 8, `minSdk 21`, `targetSdk 34`, programmatic UI (no XML layouts), no Retrofit/Gson/Room/
AndroidX. It covers the 53 features catalogued in `FEATURES.md`: auth, activation, exams,
scoring/ranking, study, syllabus, news/events, notifications, private messaging, FAQ, profile,
payments, brochure/contact/services, sync, calculator, settings and the local question bank.

Compiled during development: **68 sources → 221 classes, exit 0**.

### New app — `new-app-ui-kit/`

Flutter reconstruction of the 8.2.2 look and the News & Updates flow:

- Material 3 light/dark design tokens (`lib/design/app_theme.dart`)
- News & Updates feed with All / News / Events tabs
- Article reader (WebView, `view_source=mobile`) and share
- Notification centre + FCM payload normaliser
- Dashboard cards: performance chart, score/JAMB badges, leaderboard, feature/simulator tiles
- Shimmer skeletons, empty and error states
- Blog/events API client with cache and tolerant JSON parsing

Validated with Dart 3.14.2: all 22 Dart files parse (0 syntax errors); models and data layer pass
`dart analyze`. See `new-app-ui-kit/VALIDATION.md`.

---

## What is **not** in this repository

The following are intentionally excluded because they are proprietary content and/or very large:

- the original APKs (`MySchool  '19 PRO.apk`, `Myschool.apk`)
- `classes.dex`, `resources.arsc`, raw Flutter assets and other APK extracts
- the 13 MB SQLite question bank and 2,709 exam images
- recovered question exports (45,938 old / 70,795 new / 71,467 merged), AI explanations,
  syllabus and JAMB packages
- bundled screenshots and app artwork

`reusable-app` expects the question bank and images under
`app/src/main/assets/` (`Myschool_question_db_2.db`, `exam_images/…`). Supply your own
licensed copy locally; without them the non-exam screens still build and run, but exam/study
content will be empty.

---

## Build

### Java app

Requirements: JDK 17+, Android SDK 34.

```bash
cd APP_FEATURES/reusable-app
gradle wrapper --gradle-version 8.7
./gradlew assembleDebug
```

Full setup, manifest registration and API configuration are in
`APP_FEATURES/reusable-app/README.md`.

### Flutter kit

Requirements: Flutter 3.19+.

```bash
cd APP_FEATURES/new-app-ui-kit
flutter pub get
flutter run
```

Demo data loads by default; `flutter run --dart-define=DEMO=false` uses the live API.

---

## Scope and disclaimer

This is independent interoperability research. It is **not affiliated with or endorsed by
MySchool**. No proprietary application content is redistributed here. The code is provided
as-is for study and integration work; verify licensing and terms of service before commercial
use. If you are a rights holder and believe something here should be removed, please open an
issue.
