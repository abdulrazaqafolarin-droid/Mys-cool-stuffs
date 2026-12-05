# MySchool 8.2.2 — New-Version Feature Inventory

> Durable list of everything recovered from the newer Flutter app.
> Target: `Myschool.apk`, `com.myschool.cbt` **8.2.2 (code 84)**, Flutter, minSdk 24 / targetSdk 36.
> Status: **base split** (8.6 MB). It contains `classes.dex`, resources and Flutter assets, but no
> `lib/arm64-v8a/libapp.so`, so Dart source/strings are not recoverable from this file alone.
> Everything below is confirmed from the manifest, DEX, resources, Flutter assets, package notices
> and bundled screenshots, unless marked *(reconstructed)*. Exact JADX records (5,312 classes,
> 573 resources, 50 components, 28 runtime plugins, 116 assets, signatures) are in
> `REA_VERIFICATION.md`.

---

## 1. Platform & architecture

- Full **Flutter rewrite** of the old native Java app; one app `MainActivity` + Flutter routes.
- **Material 3** theming, light and dark mode.
- **250 Dart packages** bundled (`EVIDENCE/new_app_8.2.2/DART_PACKAGES.txt`); exactly
  **28 Android runtime plugins** registered by `GeneratedPluginRegistrant`.
- **Offline question bank**: `drift`, `drift_dev`, `sqflite`, `sqflite_android`, `sqlite3`,
  `sqlite3_flutter_libs`, `sqlparser`.
- **State management**: `flutter_bloc`, `bloc`, `provider`, `rxdart`, `fpdart`, `equatable`.
- **Dependency injection**: `get_it`.
- **Navigation**: `back_button_interceptor` (Navigator 1.0, no go_router).
- **Background work**: `workmanager`, `workmanager_android` (sync, reminders, retries).
- **Connectivity guard**: `internet_connection_checker_plus` (offline banner/retry).
- **Image caching**: `cached_network_image`, `flutter_cache_manager`, `octo_image`.
- **Formatting**: `intl`, `timeago` (relative dates, naira/date formats).
- **Device/app info**: `package_info_plus`, `device_info_plus`.
- **Runtime permissions**: `permission_handler`.
- **File saving/opening**: `media_store_plus`, `open_file`.
- **Local preferences**: drift/platform storage (session, toggles).

## 2. Authentication & account

- **Google Sign-In** (Google API key resources, `google.png` / `google.svg`).
- **Sign in with Apple** (`sign_in_with_apple*`, `apple.png` / `apple.svg`).
- **Credential Manager** / passkeys (`androidx.credentials`).
- **Biometric unlock** (`USE_BIOMETRIC`, `USE_FINGERPRINT`, `androidx.biometric`).
- **PIN entry / PIN lock** (`pin_code_text_field`).
- **Country picker** for phone numbers (`country_picker`).
- **Profile photo** picking and cropping (`image_picker`, `photo_view`).
- Old username/password + activation-code flow retained; social sign-in is additive.

## 3. Monetization

- **Google Play Billing 8.0.0** (`com.android.billingclient:billing:8.0.0`, `BILLING` permission).
- **Google Pay / Wallet** (`pay_android`, `google-pay.svg`, `com.google.android.gms.wallet.api.enabled=true`).
- **Flutterwave** (`flutterwave_standard`, `flutterwave.svg`).
- **Paystack** (`pay_with_paystack`, `paystack.svg`).
- **Bank transfer** (Zenith, UBA, Diamond, MTN assets).
- **Reseller programme** (`reseller.png`).
- **Legacy activation codes** / order flow preserved.

## 4. Exams & simulators

- Five simulator entry points: **JAMB**, **WAEC**, **NECO**, **Challenge**, **Custom**
  (`jamb-simulator.png`, `waec-simulator.png`, `neco-simulator.png`,
  `challenge-simulator.png`, `custom-simulator.png`).
- Exam runner: countdown (`flutter_timer_countdown`), score chart (`fl_chart`), math
  (`flutter_math_fork`), question palette (`number_pagination`), sticky subject headers
  (`sticky_headers`), searchable/multi-select subject pickers (`dropdown_search`,
  `multi_select_flutter`), form validation, spring result reveal (`spring_animation`),
  completion sound (`audioplayers`, `done.wav`), keep-screen-on (`wakelock_plus`).
- Old exam rules still apply: exam 60 English + 40 others, 2 h; practice 20 + 10, 35 min;
  4 subjects; `round(correct/total*400)`; `is_full_exam = total > 50`.

## 5. Learning content & media

- **Video lessons**: `better_player_plus`, `chewie`, `video_player_platform_interface`,
  `BetterPlayerForegroundService` (media playback foreground service, HLS/MP4).
- **YouTube lessons**: `youtube_player_flutter`.
- **Audio**: `audioplayers_*`, `assets/audio/done.wav`.
- **Documents**: PDF/DOC assets, `open_file`, `media_store_plus`.
- **Image viewer**: `photo_view` for diagrams and past-question images.
- **Web content**: `flutter_inappwebview_*`, `webview_flutter`, `url_launcher`.
- **Project materials** (`project.png`), **POST-UTME hub** (`post-utme.png`),
  **Brochure** (in-app WebView for institutions/courses).

## 6. AI entry point

- Bundled `ai.png` / `ai.svg` (sparkle icon in a white circle) on the dashboard — strong
  evidence of an AI tutor/assistant/explanation entry point.
- Exact behaviour is **not confirmable** from the base split (Dart strings missing).

## 7. Social, motivation & gamification

- **Community chat** with avatars and a red unread badge (`screen2.png`, badge “40”).
- **Leaderboard** CTA — lavender pill, bar-chart icon, “View Leaderboard”
  (`leader-board-btn.png`).
- **Tier badges**: gold / silver / bronze (`bronze.svg`, `silver.svg`, `gold.svg`).
- **Completion states**: `completed.png`, `check2.png`.
- **Performance analytics**: “Performance Chart” sparkline, “% score 94%”, “JAMB Score 372”
  (`screen1.png`).
- **Exam challenge mode** (`challenge-simulator.png`; old `view_option=challenge` ranking).

## 8. News & Updates

- Dedicated **News & Updates** feed with **All / News / Events** tabs.
- Endpoints unchanged:
  - `GET /api/blog?tag=latest_posts&limit=25`
  - `GET /api/events?tag=events&limit=25`
  - detail appends `view_source=mobile`.
- **Rich cards**: white surface, radius 20, padding 16, title 15–16sp w600, red
  “Read more ›”, 72×56 r10 thumbnail, relative date, soft shadow.
- **Article detail**: in-app HTML/WebView reader, progress bar, share, open-in-browser.
- **Feed UX**: pull-to-refresh, `cached_network_image` thumbnails, `shimmer` skeleton cards,
  `timeago` relative dates, `empty.svg` empty state, carousel highlights
  (`carousel_slider`, `smooth_page_indicator`), sticky month headers, number pagination.
- **Events**: same card with event-date chip; tap opens `news_url`.
- **Push deep-link** *(reconstructed)*: FCM payload likely opens an article using
  `type`, `id` or `url`. The manifest has no Android `VIEW`/`BROWSABLE` filter, so any
  deep-link handling must be implemented in Dart.
- **Artwork**: `news.webp` hero, `event.png` event fallback, `screen4.png` card design.

## 9. Notifications

- **Firebase Cloud Messaging** (`firebase_messaging`, `FirebaseMessagingService`,
  `com.google.android.c2dm.permission.RECEIVE`).
- **Android 13 permission** `POST_NOTIFICATIONS`.
- **Boot persistence**: `RECEIVE_BOOT_COMPLETED` + boot receiver.
- **Default icon/colour**: `@drawable/ic_notification`, `@color/colorPrimary`.
- **Manual init**: `firebase_messaging_auto_init_enabled=false`; opt in before expecting a
  token or background delivery.
- **Analytics**: `firebase_analytics`, `firebase_core`, measurement SDK registered, but
  `firebase_analytics_collection_enabled=false` until explicitly enabled.
- **Background scheduling**: `workmanager`.
- **In-app badges**: PM unread count (old API) + chat unread badge (screenshot).
- **No Android deep links**: the manifest has no `VIEW`/`BROWSABLE` component filter;
  notification/article routing is Dart-level.

## 10. UI/UX toolkit

- `shimmer` — skeleton loaders (news, leaderboard, dashboard).
- `carousel_slider` + `smooth_page_indicator` — banners/highlights.
- `flutter_svg` — logo, payment marks, tier badges.
- `dotted_border` — upload/add-document tiles.
- `sticky_headers` — grouped lists (subjects, states, faculties).
- `number_pagination` — question palette pager.
- `dropdown_search` — searchable pickers.
- `multi_select_flutter` — multi-subject selection.
- `simple_gradient_text` — headline gradients.
- `spring_animation` — score reveal, CTA press.
- `fluttertoast` — lightweight toasts.
- `photo_view` — zoomable images.
- `flutter_math_fork` + KaTeX fonts — math rendering.
- `empty.svg` / `empty-sub.svg` — empty states.
- `indicator.png` — onboarding pager dots.
- Motion: 180–240 ms easeOut taps, 250 ms page transitions, 1200 ms shimmer loop.

## 11. Media, sharing & links

- `share_plus` — share news/articles.
- `url_launcher` — external links, dialer, WhatsApp.
- `open_file` — open downloaded PDF/DOC.
- `image_picker` — avatar.
- `photo_view` — zoom.
- `desktop_webview_window` / `flutter_inappwebview` — embedded web.
- Manifest queries: `VIEW https`, `DIAL tel`, `SEND`, `PROCESS_TEXT`.

## 12. Security & transport

- Bundled `assets/flutter_assets/assets/certs/isrgrootx1.pem` → consistent with **HTTPS/TLS**
  using Let’s Encrypt ISRG Root X1 (old app used explicit `http://myschool.ng/`).
- Manifest `usesCleartextTraffic=true`: cleartext is still permitted, so HTTPS is a safe
  default rather than a manifest-enforced guarantee. Confirm with traffic capture.
- `fallback_root_certificates`, `crypto`, `xxhash`, `uuid`.
- `wycheproof_testvectors` (crypto test vectors from a dependency).
- New APK is self-consistent **v2 + v3** signed with a Play source stamp. The supplied
  4.0.2 APK is v1-only and debug-signed, so it cannot be updated in place.

## 13. Removed or changed vs 4.0.2

| Old (4.0.2) | New (8.2.2) |
|---|---|
| 30 Activities + XML layouts | 1 app activity + 12 plugin activities + Flutter routes |
| `CALL_PHONE`, `READ_CONTACTS`, `GET_ACCOUNTS`, `READ_PROFILE` | **removed** (uses `tel:` / share intents) |
| 6 permissions | **19 permissions** (push, billing, biometrics, media, ads attribution) |
| 0 services / 0 receivers / 0 providers | 16 services / 15 receivers / 6 providers |
| Manual activation only | activation **+ Play Billing + wallets + gateways** |
| `http://myschool.ng/` | HTTPS default (ISRG root bundled; cleartext still allowed) |
| v1-only, debug-signed | v2 + v3, Play source stamp; in-place update from supplied old APK is blocked |
| Static dashboard | performance chart, leaderboard, chat, AI, video |
| Toast-only feedback | shimmer, skeletons, spring animations, polished states |

## 14. Content recovered from the new version

- **70,795** questions in the v8 sync; **25,529** genuinely new by ID (45,266 overlap);
  **71,467** merged unique questions.
- **16,102** AI explanations (text + JSONL + 34 per-subject files).
- **6,211** image mappings (5,336 question + 760 answer + 115 editor).
- **Syllabus**: 25 JAMB + 33 WAEC files.
- **JAMB**: 37,724 questions, 49 year files, 25 subject files, 639 subject-year files.
- **2,709** old-app images preserved (286 answer + 2,423 question).

## 15. What is implemented vs adapter-only

### Implemented in `new-app-full/` (64 Dart files, ~12,550 lines)

- Design tokens + Material 3 light/dark theme.
- Login, registration, activation code, session persistence, forgot-password link,
  Google/Apple entry points, profile editing and sign-out.
- Dashboard: performance chart card, score/JAMB badges, leaderboard pill, feature tiles,
  study-tool shortcuts, news preview, notification bell.
- Five simulators: JAMB, WAEC, NECO, Challenge and Custom.
  - Practice: 20 questions, 35 minutes.
  - Full exam: 60 English + 40 others, 2 hours.
  - Countdown, question palette, option selection, submit confirmation, result screen,
    subject breakdown, answer review, retry.
  - Scoring `round(correct / total * 400)`; `is_full_exam = total > 50`; English id `2`.
- Study by subject with check-answer and explanations; syllabus browser; calculator.
- News & Updates feed (All/News/Events), article WebView with `view_source=mobile`, share.
- Notification centre, unread badge, FCM payload normaliser.
- Video lessons (YouTube WebView), documents list/open, payment methods with checkout
  WebView adapter, community chat, tiered leaderboard, AI tutor (demo + HTTP adapter).
- FAQ/Q&A, brochure, contact and services screens.
- Theme, notification preference, activation and demo/live mode settings.
- `legacy8/` reusable modules: News, Novels, JAMB brochure, lesson notes, video
  lessons, store, marketplace, connect and dashboard, with models, repositories,
  screens, route names and demo/live modes.
- Novels: 90 public titles and 93 chapter revision summaries in
  `assets/novels/novels_combined.json`; `tools/fetch_novels.py` refreshes it.
- Structural validation: 64 files, balanced syntax, all local imports resolve. Full
  `flutter analyze` still requires a Flutter SDK; see `new-app-full/VALIDATION.md`.

### Remaining for full 8.2.2 parity

1. **Exact Dart source** is not recoverable from AOT `libapp.so`; only
   architecture, routes, endpoints, names and string evidence are exact.
2. **Live endpoint migration**: `core/app_config.dart` and `HttpAuthService`
   still point at the old 4.0.2 `/api/members/login/`, `/api/blog` and
   `/api/app/validate_code` paths. Move them to the recovered 8.2.2
   `/api/members/v2/*`, `/api/blog/v2` and `/api/app/v2/validate-code`.
3. **Live exams**: `AppController` always constructs `DemoExamRepository`.
   A live question/result repository and the v8 sync/offline Drift cache are
   not wired yet.
4. **Navigation**: the nine `legacy8` modules exist but are not linked from
   `app.dart` / `HomeShell`; only `Legacy8HubScreen`/`Legacy8Router` can open
   them.
5. **Build verification**: no Flutter SDK here, so no `flutter pub get`,
   `flutter analyze`, `flutter test` or APK build; no generated `android/` or
   `ios/` folders.
6. **External services**: FCM, Google/Apple OAuth, Play Billing, Google Pay,
   Flutterwave, Paystack, biometrics, live chat and the real AI backend need
   accounts/keys and server-side verification.
7. **Simplified screens**: store checkout, marketplace create/edit, connect
   chat, dashboard feeds, notes/videos, brochure detail and news notification
   deep links are demo or thin adapters, not full live parity.
8. **Content and assets**: licensed question bank, images, videos and full
   novel text are not bundled. The API exposes revision summaries, not the
   complete novels.
9. **Quality**: no automated tests, golden/screenshot comparison, accessibility
   pass, performance profiling or CI pipeline.

### Adapter-only or needs credentials (not faked)

- Firebase Cloud Messaging delivery (`docs/FCM_SETUP.md` has the wiring).
- Play Billing / Google Pay / Flutterwave / Paystack server-side verification.
- Google/Apple OAuth client IDs and token exchange.
- Biometric unlock (`local_auth`).
- Live chat/leaderboard backend, real AI endpoint, licensed video URLs.
- Licensed question bank and full offline drift/sqlite cache.
- Exact 8.2.2 Dart source (base split has no `libapp.so`).

### Evidence & source

| Item | Path |
|---|---|
| Full reusable Flutter app | `APP_FEATURES/new-app-full/` |
| Original UI kit (kept for reference) | `APP_FEATURES/new-app-ui-kit/` |
| Full upgrade & UI/UX report | `APP_FEATURES/NEW_APP_8.2.2_UPGRADES.md` |
| REA/JADX exact verification | `APP_FEATURES/REA_VERIFICATION.md` |
| Dart AOT evidence (exact `my_school` package, routes, endpoints) | `APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md` |
| Universal APK with `libapp.so` | `C:\Users\HP\Downloads\myschool-live.apk` |
| Package inventory JSON | `APP_FEATURES/EVIDENCE/new_app_8.2.2/inspect_android_package.json` |
| 250-package Dart list | `APP_FEATURES/EVIDENCE/new_app_8.2.2/DART_PACKAGES.txt` |
| Onboarding / feature artwork | `APP_FEATURES/EVIDENCE/new_app_8.2.2/screen1..4.png`, `news.webp`, `event.png`, simulator icons |
| Raw APK extraction (local workspace only, excluded from publish) | `APP_FEATURES/EVIDENCE/new_app_8.2.2/raw/` (`classes.dex`, `resources.arsc`, `NOTICES.txt`, `assets/`) |
| Source APK | `C:\Users\HP\Downloads\Myschool.apk` (SHA-256 in `APK_SHA256.txt`) |
