# Validation

## What was checked

- **Dart parser**: all 52 `lib/**/*.dart` files were parsed with Dart SDK
  **3.5.4** (`dart format --output=none`); no syntax errors.
- **Pure Dart analysis**: `dart analyze` on the exam models, engine, repository
  and auth models reports **No issues found**.
- **Structure**: bracket/string balance checker reports no unbalanced files.
- **Local imports**: every relative import resolves to a file in the project.
- **Feature wiring**: `main.dart` → `app.dart` → auth gate → bottom navigation
  → dashboard, simulators, news, social hub and profile.
- **Exam rules** matched against the decompiled old app:
  - Practice: 20 questions, 35 minutes.
  - Full exam: 60 English + 40 other questions, 2 hours.
  - English subject id `2`.
  - `is_full_exam = total > 50`.
  - JAMB score `round(correct / total * 400)`.
- **Recovered endpoints**: login, register, activation, blog/events,
  `/api/classroom/exam_ranking`, `/api/classroom/exam_result`,
  `/api/members/pm/notification_count/`,
  `/api/questions/change_notification_status`, `/api/app/order_info` and
  `/api/orders/payment_config`.
- **REA/JADX verification**: 8.2.2 has 5,312 plugin classes, 573 resources,
  50 components, 28 runtime plugins and 116 Flutter asset files; the base split
  has no `libapp.so`. The live universal APK carries 8.2.3 with 5,390 classes,
  1,016 resources, 50 components and the same v2 signer certificate.
  See `../REA_VERIFICATION.md`.
- **legacy8 modules**: 9 reusable feature modules for news, novels, JAMB brochure,
  lesson notes, video lessons, store, marketplace, connect and dashboard. Each
  module owns its models, repository, screens and route names.
- **Novels catalogue**: `assets/novels/novels_combined.json` contains the
  90 public novel records and 93 chapter revision summaries fetched from
  `/api/classroom/novels` and `/api/classroom/novels/chapters`. The chapter
  endpoint ignores `novel_id`, so the repository filters locally.
  `tools/fetch_novels.py` regenerates the asset; it is standard-library-only
  and was run successfully against the live API.
- **No secrets/assets committed**: no APK, database, question bank, images,
  payment keys, Firebase config or AI keys.

Current count: **64 Dart files, ~12,550 lines** (plus the older Java app).

## What could not be run here

- `flutter pub get` / `flutter analyze` / `flutter build`: no Flutter SDK is
  installed in this workspace. Disk space is also constrained. Run these on a
  normal development machine.
- Live API calls: no MySchool account/credentials were used.
- Firebase, Play Billing, Google/Apple OAuth, biometrics and payment gateways:
  these require the user's own app registrations and keys; adapter points are
  documented in `README.md`.
- Exact 8.2.2 Dart: the base APK has no `lib/arm64-v8a/libapp.so`, so the Dart
  AOT snapshot cannot be decompiled.

## Before shipping

1. `flutter pub get`
2. `flutter analyze`
3. `flutter run` in demo mode, walk every tab and simulator.
4. Add real credentials in a local, untracked config.
5. Add server-side payment verification and FCM token registration.
6. Run `flutter build appbundle` and test on a physical Android device.
