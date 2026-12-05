# MySchool reusable Flutter app

> Full repository guide: [`../../README.md`](../../README.md)

A runnable, reusable reconstruction of the MySchool experience that combines the
**8.2.2 Flutter feature set** with the core screens from the older native app.
It is built for code reuse, not for redistributing MySchool's proprietary
content or credentials.

> **What this is:** an evidence-based reconstruction. The 8.2.2 base APK does
> **not** contain `lib/arm64-v8a/libapp.so` (the Dart AOT snapshot), so the exact
> Dart source cannot be extracted. Behaviour, endpoints and design were
> recovered from the APK resources, bundled screenshots, the old app and the
> new-app package list. See `../NEW_APP_8.2.2_UPGRADES.md` and the
> JADX-verified `../REA_VERIFICATION.md`.

## Run

This folder contains the Dart source, not the generated platform folders. Create
the Android scaffold once, then run:

```bash
cd APP_FEATURES/new-app-full
flutter create . --project-name myschool_full --platforms=android
flutter pub get
flutter run                         # demo mode (default)
flutter run --dart-define=DEMO=false # live API
flutter build apk --release \
  --dart-define=DEMO=false \
  --dart-define=API_BASE=https://myschool.ng
```

`flutter create .` only fills in missing platform files; keep the existing
`lib/`, `pubspec.yaml` and docs. For iOS, add `--platforms=android,ios` and the
usual signing setup.

The project targets Flutter 3.19+, Dart 3.3+, Android minSdk 24 (matching
8.2.2). `webview_flutter` is used for article reading, video lessons and the
payment checkout. No Firebase config, payment secret or AI key is required in
demo mode.

## Demo vs live

| Mode | How it works |
|---|---|
| **Demo** (`DEMO=true`, default) | Generated questions, demo news, sample chat/leaderboard/AI, local profile. Every screen works offline. Activation code `123456`. |
| **Live auth/news** (`DEMO=false`) | Login, registration and activation use the recovered `/api/members/...` endpoints; news uses `/api/blog` and `/api/events`. |
| **External providers** | Payments, OAuth, push, biometrics and AI are adapter points. Add your own keys/backend; never ship secrets in the app. |

`API_BASE` defaults to `https://myschool.ng`. The old app used HTTP; 8.2.2
bundles the ISRG Root X1 certificate, so HTTPS is the safe default.

## REA-verified 8.2.2 constraints

- The 8.2.2 base split has **no `libapp.so`** and **28 runtime Android
  plugins**; it is not a universal APK.
- `MainActivity` contains no custom Java/Kotlin and the manifest has **no
  Android deep-link filter**. FCM/article routing is therefore Dart-level.
- FCM auto-init and Firebase Analytics collection are disabled by manifest
  metadata. Enable them explicitly before relying on push or analytics.
- The app allows cleartext traffic but ships ISRG Root X1; HTTPS is the
  evidence-backed default, not a traffic-confirmed guarantee.
- Exact signing, component, plugin and asset records are in
  `../REA_VERIFICATION.md`.

## Feature coverage

| Feature | Reusable implementation |
|---|---|
| Login, registration, activation, session | `lib/features/auth/` + `lib/core/session.dart` |
| Social-login entry points | Google/Apple buttons with a provider-pending message; wire `google_sign_in` / `sign_in_with_apple` |
| Dashboard, performance chart, score badges | `lib/features/home/home_screen.dart`, `lib/widgets/` |
| JAMB / WAEC / NECO / Challenge / Custom simulators | `lib/features/exams/` |
| Practice and full-exam rules | 20 questions/35 min practice; 60 English + 40 others/2 h exam |
| Timer, question palette, review | `exam_screen.dart`, `result_screen.dart` |
| Scoring | `round(correct / total * 400)`; `is_full_exam = total > 50` |
| Study by subject with explanations | `lib/features/study/study_screen.dart` |
| Syllabus browser | `lib/features/study/syllabus_screen.dart` |
| Calculator | `lib/features/study/calculator_screen.dart` |
| News & Updates feed | `lib/screens/news_screen.dart`, `lib/data/news_repository.dart` |
| Article reader | `lib/screens/news_detail_screen.dart` (WebView) |
| Notification centre + badge + FCM normaliser | `lib/notifications/` |
| Video lessons | `lib/features/media/video_lessons_screen.dart` |
| Documents / downloads | `lib/features/media/documents_screen.dart` |
| Payments entry points | Google Pay/Wallet, Flutterwave, Paystack, bank transfer in `lib/features/payments/` |
| Community chat | `lib/features/social/chat_screen.dart` |
| Leaderboard and tiers | `lib/features/social/leaderboard_screen.dart` |
| AI tutor | `lib/features/ai/` with demo and HTTP adapters |
| FAQ / Q&A | `lib/features/faq/faq_screen.dart` |
| Brochure, contact, services | `lib/features/info/info_screens.dart` |
| Profile editing, theme, activation, sign-out | `lib/features/profile/` |
| Session/theme persistence | `shared_preferences` in `lib/core/session.dart` |

## What still needs credentials or licensed content

These are intentionally adapter points, not fake "complete" integrations:

- **Firebase Cloud Messaging** — `NotificationCenter.handleRemoteMessage()`
  normalises FCM payloads. Add `firebase_core`, `firebase_messaging` and
  `google-services.json`; see `docs/FCM_SETUP.md`.
- **Google / Apple sign-in** — add the provider packages and client IDs, then
  exchange the provider token with your backend.
- **Play Billing / Google Pay / Flutterwave / Paystack** — create the checkout
  on your backend and verify server-side. The app only opens the checkout URL.
- **Biometrics** — add `local_auth` and gate the saved session; the profile
  screen already has the settings shape.
- **AI tutor** — `HttpAiService` expects a backend endpoint. Never put an AI
  provider secret in the APK.
- **Live chat / leaderboard** — `ChatListScreen` and `LeaderboardScreen` use
  demo data. Connect your community/ranking endpoints.
- **Video lessons** — replace the demo YouTube IDs with licensed videos, or use
  `video_player` for HLS/MP4.
- **Novels** — `/api/classroom/novels` returns 90 titles and
  `/api/classroom/novels/chapters` returns 93 revision summaries. The API does
  not contain the full published novels. The catalogue is bundled at
  `assets/novels/novels_combined.json` for demo/offline mode; run
  `tools/fetch_novels.py` to refresh it.
- **Question bank** — `DemoExamRepository` generates neutral sample questions.
  Connect the licensed SQLite bank or the recovered sync API.
- **Offline database** — the old app's SQLite design is in
  `../reusable-app/`; the Flutter demo uses in-memory repositories. Add `drift`
  or `sqflite` if you need full offline caching.
- **Exact 8.2.2 Dart** — not recoverable from the base split. A universal APK
  or `split_config.arm64_v8a.apk` is required.

## File map

```text
lib/
  main.dart                 app entry
  app.dart                  MaterialApp + bottom navigation
  core/
    app_config.dart         endpoints, demo flag, feature flags
    api_client.dart         GET client and envelope parsing
    app_controller.dart     session, theme, news, exams, notifications
    session.dart            SharedPreferences session/theme/device id
  design/app_theme.dart     colours, spacing, radii, light/dark themes
  features/
    auth/                   models, demo/live auth, login/register/activation
    exams/                  models, engine, repository, hub, runner, result
    study/                  study practice, syllabus, calculator
    home/                   dashboard
    media/                  video lessons, documents
    payments/               gateways, checkout WebView
    social/                 chat, leaderboard, social hub
    ai/                     AI tutor service and screen
    faq/                    FAQ / Q&A
    info/                   brochure, contact, services
    profile/                profile, edit profile, settings
    legacy8/                reusable 8.2.2/8.2.3 feature modules
  models/news_item.dart     tolerant CMS feed model
  data/news_repository.dart live + demo news APIs
  notifications/            in-app notification store + FCM normaliser
  screens/                  news feed, article reader, notifications
  widgets/                  cards, badges, chart, skeletons, tiles
```

## Recovered API contract used by the app

| Purpose | Endpoint |
|---|---|
| Login | `GET /api/members/login/` |
| Register | `GET /api/members/register/` |
| Activation | `GET /api/app/validate_code` |
| News | `GET /api/blog?tag=latest_posts&limit=25` |
| Events | `GET /api/events?tag=events&limit=25` |
| Article detail | the item's `url` with `view_source=mobile` appended |
| PM unread | `GET /api/members/pm/notification_count/` |
| FAQ notifications | `GET /api/questions/change_notification_status` |
| Ranking | `GET /api/classroom/exam_ranking` |
| Result posting | `GET /api/classroom/exam_result` |
| Order info | `GET /api/app/order_info` |
| Payment config | `GET /api/orders/payment_config` |

The server envelope is `{status, message, data}`. `ApiClient` also tolerates
bare arrays/integers from the legacy count helpers. See `../API_CONTRACT.md`
and the exact `AppConstants` extraction in `../REA_VERIFICATION.md`.

## Safety and reusability notes

- No APK, database, question bank, images or extracted assets are committed.
- No payment, Firebase, OAuth or AI secrets are committed.
- Exam scoring and simulator rules come from the decompiled old app.
- The app is independent interoperability research; it is not affiliated with
  MySchool.
- For production, add your own privacy policy, terms, server-side receipt
  validation and certificate pinning.

## Validation status

- Dart SDK 3.5.4 parsed all 64 Dart files with `dart format`; no syntax errors.
- `dart analyze` on the pure Dart exam/auth models, engine and repository:
  **No issues found**.
- All local imports resolve; no unbalanced files.
- The workspace has no Flutter SDK (disk constrained), so `flutter analyze`
  has not been run here. Run `flutter pub get` and `flutter analyze` on a
  machine with the Flutter SDK before shipping.
- The `legacy8/` reusable modules mirror the 8.2.2/8.2.3 routes and endpoints
  recovered from the live APK; see `lib/features/legacy8/README.md` and
  `../NEW_APP_8.2.2_DART_AOT.md`.
- The older 53-feature Java implementation is compiled separately:
  `../reusable-app/` (68 sources → 221 classes).
