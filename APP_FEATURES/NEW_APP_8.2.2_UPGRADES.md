# MySchool 8.2.2 — Upgrades, News & Updates, and UI/UX Component Guide

> Companion to `FEATURES.md` (old native app, v4.0.2) and `reusable-app/` (Java implementation).
> This document analyses the **new Flutter build** and the **News & Updates** experience, and ships a
> reconstructed Flutter UI kit at `new-app-ui-kit/`.

---

## 0. TL;DR

The new app is a full rewrite of the old Java app in **Flutter**. It keeps the old content model
(questions, exams, news, PM, activation) but adds a modern stack and 14 new capability groups:

| # | Upgrade | Headline |
|---|---|---|
| 1 | Flutter rewrite | 1 app activity + 28 runtime plugins + 250 Dart packages, Material 3, offline SQLite |
| 2 | Push notifications | Firebase Cloud Messaging + channels + boot/workmanager |
| 3 | Social sign-in | Google Sign-In, Sign in with Apple, Credential Manager, biometrics |
| 4 | Modern payments | Google Play Billing 8, Google Pay/Wallet, Flutterwave, Paystack |
| 5 | Video lessons | `better_player_plus`, `chewie`, YouTube, wakelock, media FGS |
| 6 | Five exam simulators | JAMB, WAEC, NECO, Challenge, Custom |
| 7 | AI entry point | `ai.png` / `ai.svg` (behaviour not confirmable from base APK) |
| 8 | Leaderboard + tiers | leaderboard CTA, gold/silver/bronze badges, `fl_chart` |
| 9 | News & Updates | dedicated feed, rich cards, in-app article reader, share, shimmer |
| 10 | Math rendering | `flutter_math_fork` + 12 KaTeX font families |
| 11 | Documents | PDF/DOC assets, `open_file`, `photo_view`, `media_store_plus` |
| 12 | Community chat | chat screen with unread badge (bundled onboarding screenshot) |
| 13 | Offline-first | drift/sqflite question bank, cache manager, connectivity guard |
| 14 | Design system | dark mode, gradients, shimmer, carousels, sticky headers, badges |

**Important limitation:** `Myschool.apk` in Downloads is the **8.6 MB base split** of an App Bundle.
It contains `classes.dex`, resources and Flutter assets, but **not** `lib/arm64-v8a/libapp.so`
(the Dart AOT snapshot). Exact Dart source/strings therefore cannot be recovered from this file.
Everything below is evidence-based (manifest, DEX, resources, assets, package notices, screenshots),
and the UI code in `new-app-ui-kit/` is an explicit **reconstruction** that matches the recovered
design, not decompiled Dart. See §6 for how to obtain the exact code.

---

## 1. Targets, identity and method

| Fact | Old app | New app |
|---|---|---|
| File | `MySchool  '19 PRO.apk` | `Myschool.apk` (base split) |
| Package | `com.myschool.cbt` | `com.myschool.cbt` |
| Version | 4.0.2 (code 19) | **8.2.2 (code 84)** |
| Min / target SDK | 11 / 26 | **24 / 36** |
| Engine | Native Android (Java) | **Flutter** (`libflutter` embedding) |
| APK size | 14.8 MB (single APK) | 8.6 MB base split (+ ABI/density splits) |
| Activities | 30 | 1 app activity + 12 plugin activities (`com.myschool.cbt.MainActivity`) |
| Services / receivers | 0 / 0 | 16 services, 15 receivers, 6 providers |
| Permissions | 6 | **19** |
| Classes | **2,136** Java classes (171 `com.myschool.*`) | **5,312** Java/Kotlin classes (28 runtime plugins) + Dart AOT (not in base) |
| Resources | 4,022 | 573 |
| Bundled Dart packages | n/a | **250** (`DART_PACKAGES.txt`); 28 linked Android plugins |
| Signing | v1-only, standard Android debug certificate | v2 + v3, self-consistent, Play source stamp |

### Evidence used

| Evidence | Path |
|---|---|
| JADX-verified manifest, signature, plugin and asset facts | `REA_VERIFICATION.md` |
| Full package inventory (REA `inspect-android-package`) | `EVIDENCE/new_app_8.2.2/inspect_android_package.json` |
| Dart package list (from gzip `NOTICES.Z`) | `EVIDENCE/new_app_8.2.2/DART_PACKAGES.txt` |
| Bundled onboarding artwork | `EVIDENCE/new_app_8.2.2/screen1.png` … `screen4.png` |
| News / event artwork | `EVIDENCE/new_app_8.2.2/news.webp`, `event.png` |
| Simulator / feature icons | `EVIDENCE/new_app_8.2.2/*-simulator.png`, `video_lesson.png`, `ai.png` |
| Old API contract | `API_CONTRACT.md` |
| Old feature catalogue | `FEATURES.md` |

Raw working copy (may be cleaned): `C:\Users\HP\AppData\Local\Temp\opencode\newapk\`
(`classes.dex`, `resources.arsc`, `NOTICES.txt`, `assets/flutter_assets/…`).

### 1.1 Exact JADX checks

- **50 components**: 13 activities, 16 services, 15 receivers and 6 providers.
  Only one is a first-party app activity (`MainActivity`); the rest are Flutter
  or SDK infrastructure.
- **No app-specific Java/Kotlin logic** beyond `MainActivity` and `R`.
  `MainActivity` only calls `super()`; there are no custom method channels.
- **No Android deep-link filter** (`VIEW` + `BROWSABLE`) anywhere in the
  manifest. All notification/article routing is Dart-level.
- **28 runtime Android plugins** are registered by
  `GeneratedPluginRegistrant`; the full list is in `REA_VERIFICATION.md` §2.3.
- **116 Flutter asset files** are present: Material/Cupertino/KaTeX fonts,
  `sqlite3` native-asset metadata, ISRG Root X1, `done.wav` and feature artwork.
  There is no bundled question database or content JSON.
- **No `libapp.so` or ABI directory**: the base split cannot expose Dart source.
- **v2 + v3 signatures**, self-consistent, Play source stamp present; the old
  4.0.2 file is v1-only and debug-signed (see `REA_VERIFICATION.md` §3.2).

---

## 2. Upgrade catalogue

### 2.1 Platform & architecture

| Upgrade | Evidence | What it enables |
|---|---|---|
| Flutter + Material 3 | `libflutter` embedding, 250 packages, Material 3 in DEX | single codebase, 120 Hz-capable UI, theming |
| Offline question bank | `drift`, `drift_dev`, `sqflite`, `sqflite_android`, `sqlite3`, `sqlite3_flutter_libs`, `sqlparser` | local DB of questions/results, offline exams |
| State management | `flutter_bloc`, `bloc`, `provider`, `rxdart`, `fpdart`, `equatable` | predictable screen state, reactive streams |
| DI / service locator | `get_it` | shared repositories |
| Navigation | `back_button_interceptor` (no go_router) | Android back handling on Navigator 1.0 |
| Background work | `workmanager`, `workmanager_android` | sync, reminders, retries |
| Connectivity guard | `internet_connection_checker_plus` | offline banners / retry |
| Image caching | `cached_network_image`, `flutter_cache_manager`, `octo_image` | fast news/lesson thumbnails |
| Formatting | `intl`, `timeago` | relative dates, naira/date formats |
| Device/app info | `package_info_plus`, `device_info_plus` | version gates, device id, support |
| Permissions | `permission_handler` | runtime media/notification permissions |
| File saving | `media_store_plus`, `open_file` | save/open PDFs and documents |
| Local storage | `shared_preferences`-class storage via `drift`/platform (`NativeAssetsManifest`) | session, toggles |

### 2.2 Authentication & account

| Upgrade | Evidence |
|---|---|
| **Google Sign-In** | `<meta-data com.google.android.gms.version>`, Google API key resources, `google.png` / `google.svg` |
| **Sign in with Apple** | `sign_in_with_apple`, `sign_in_with_apple_platform_interface`, `sign_in_with_apple_web`, `apple.png` / `apple.svg` |
| Credential Manager (passkeys/passwords) | `androidx.credentials` in manifest |
| **Biometric unlock** | `USE_BIOMETRIC`, `USE_FINGERPRINT`, `androidx.biometric` |
| PIN entry | `pin_code_text_field` (activation / PIN lock) |
| Country picker | `country_picker` (phone on register/profile) |
| Profile photo | `image_picker`, `ImagePickerFileProvider`, `photo_view` |

The old username/password + activation-code flow is retained — social sign-in and billing are
**additive**, not replacements.

### 2.3 Monetization

| Upgrade | Evidence |
|---|---|
| **Google Play Billing 8.0.0** | `com.android.billingclient:billing:8.0.0` metadata, `com.android.vending.BILLING`, `ProxyBillingActivity` / `ProxyBillingActivityV2` |
| **Google Pay / Wallet** | `pay_android`, `pay_platform_interface`, `google-pay.svg`, `com.google.android.gms.wallet.api.enabled=true` |
| **Flutterwave** | `flutterwave_standard`, `flutterwave.svg` |
| **Paystack** | `pay_with_paystack`, `paystack.svg` |
| Bank transfer | `bank.svg`, `zenith_bank`, `uba`, `diamond_bank`, `mtn` assets |
| Reseller programme | `reseller.png` |
| Legacy activation | `pin_code_text_field`, order-code flow from v4.0.2 preserved |

### 2.4 Exams & simulators

Five simulator entry points are bundled as artwork:

| Simulator | Asset |
|---|---|
| JAMB | `jamb-simulator.png` (JAMB crest) |
| WAEC | `waec-simulator.png` |
| NECO | `neco-simulator.png` |
| Challenge | `challenge-simulator.png` |
| Custom | `custom-simulator.png` |

Supporting packages: `flutter_timer_countdown` (countdown), `fl_chart` (score chart),
`flutter_math_fork` (formulas), `number_pagination` (question palette), `sticky_headers`
(section headers), `dropdown_search` + `multi_select_flutter` (subject pickers),
`form_validation` (answer/form validation), `spring_animation` (result reveal),
`audioplayers` + `done.wav` (completion sound), `wakelock_plus` (keep screen on).

Exam rules from v4.0.2 still apply (see `FEATURES.md`): exam 60 English + 40 others, 2 h;
practice 20 + 10, 35 min; 4 subjects; `round(correct/total*400)`; `is_full_exam = total > 50`.

### 2.5 Learning content & media

| Upgrade | Evidence | Notes |
|---|---|---|
| **Video lessons** | `better_player_plus`, `chewie`, `video_player_platform_interface`, `BetterPlayerForegroundService` (mediaPlayback) | HLS/MP4 lessons, PiP-style foreground playback |
| **YouTube lessons** | `youtube_player_flutter` | embedded YouTube player |
| Audio | `audioplayers_*`, `assets/audio/done.wav` | feedback / lesson audio |
| Keep-awake | `wakelock_plus` | video and exam screens |
| Documents | `pdf.png`, `doc.png`, `open_file_*`, `media_store_plus` | downloadable PDF/DOC |
| Image viewer | `photo_view` | diagrams and past-question images |
| Web content | `flutter_inappwebview_*`, `webview_flutter`, `url_launcher` | news, brochure, payments |
| Project materials | `project.png` | project topics/resources |
| POST-UTME | `post-utme.png` | past-question hub |
| Brochure | old `BrochureActivity` equivalent, in-app webview | institutions/courses |

### 2.6 AI entry point

`ai.png` and `ai.svg` (a sparkle icon in a white circle) are bundled, which is strong evidence of an
AI entry point on the home/dashboard (tutor, explanations, or question assistant). The Dart strings
that would name it are not in the base split, so the exact behaviour is **not confirmable** from this
artifact.

### 2.7 Social, motivation and gamification

| Upgrade | Evidence |
|---|---|
| **Community chat** | `screen2.png` — avatars around a "Chat" bubble with a red **40** unread badge |
| **Leaderboard** | `leader-board-btn.png` — lavender pill, bar-chart icon, "View Leaderboard" |
| **Tier badges** | `bronze.svg`, `silver.svg`, `gold.svg` |
| Completion state | `completed.png`, `check2.png` |
| Performance analytics | `screen1.png` — "Performance Chart" sparkline, "% score 94%", "JAMB Score 372" |
| Exam challenge mode | `challenge-simulator.png` + old `view_option=challenge` ranking |

### 2.8 News & Updates

Covered in depth in **§3**. Summary of evidence: `news.webp`, `event.png`, `screen4.png`,
`cached_network_image`, `shimmer`, `timeago`, `intl`, `flutter_html`,
`flutter_widget_from_html_core`, `flutter_inappwebview`, `webview_flutter`, `share_plus`,
`url_launcher`, `carousel_slider`, `smooth_page_indicator`, `sticky_headers`, `number_pagination`.

### 2.9 Notifications

| Upgrade | Evidence |
|---|---|
| **Firebase Cloud Messaging** | `com.google.firebase.messaging`, `firebase_messaging`, `FirebaseMessagingService`, `com.google.android.c2dm.permission.RECEIVE` |
| Android 13 permission | `android.permission.POST_NOTIFICATIONS` |
| Boot persistence | `RECEIVE_BOOT_COMPLETED`, boot receiver |
| Default icon / colour | meta-data `com.google.firebase.messaging.default_notification_icon=@drawable/ic_notification`, `default_notification_color=@color/colorPrimary` |
| Manual init | meta-data `firebase_messaging_auto_init_enabled=false`; opt in explicitly before expecting a token or background delivery |
| Analytics | `firebase_analytics` + measurement SDK registered, but `firebase_analytics_collection_enabled=false` until enabled |
| Background scheduling | `workmanager` |
| In-app badge | PM unread count endpoint (old) + chat badge (screenshot) |

### 2.10 UI/UX toolkit

| Package | Use in the new UI |
|---|---|
| `shimmer` | skeleton loaders for news, leaderboard, dashboard |
| `carousel_slider` + `smooth_page_indicator` | home banners, news highlights |
| `flutter_svg` | logo variants, payment marks, tier badges |
| `dotted_border` | upload / add-document tiles |
| `sticky_headers` | grouped lists (subjects, states, faculties) |
| `number_pagination` | question palette pager |
| `dropdown_search` | searchable subject/institution pickers |
| `multi_select_flutter` | multi-subject selection |
| `simple_gradient_text` | headline gradients |
| `spring_animation` | score reveal, CTA press |
| `fluttertoast` | lightweight toasts (same role as old Toast) |
| `photo_view` | zoomable images |
| `flutter_math_fork` | LaTeX/KaTeX math in questions |
| `empty.svg` / `empty-sub.svg` | empty states |
| `indicator.png` | onboarding pager indicator |

### 2.11 Media, sharing and links

`share_plus` (share news/articles), `url_launcher` (external links, dialer, WhatsApp),
`open_file` (open downloaded PDF/DOC), `image_picker` (avatar), `photo_view` (zoom),
`desktop_webview_window` / `flutter_inappwebview` (embedded web).

Observed queries in the manifest: `VIEW https`, `DIAL tel`, `SEND`, `PROCESS_TEXT`.

### 2.12 Security & transport

| Evidence | Implication |
|---|---|
| `assets/flutter_assets/assets/certs/isrgrootx1.pem` | Let's Encrypt ISRG Root X1 is bundled; this is consistent with HTTPS/TLS. Old app was explicit `http://myschool.ng/`. |
| Manifest `usesCleartextTraffic=true` | Cleartext is still permitted; HTTPS is not enforced by the manifest. |
| `fallback_root_certificates`, `crypto`, `xxhash`, `uuid` | certificate fallback, hashing, IDs |
| `wycheproof_testvectors` | crypto test vectors (from a dependency) |

> The scheme is not traffic-confirmed. The asset and old-vs-new architecture point to HTTPS, but
> verify with a proxy/traffic capture. The kit defaults to `https://myschool.ng`, with the base URL
> configurable.

### 2.13 What was removed or changed vs v4.0.2

| Old (4.0.2) | New (8.2.2) | Notes |
|---|---|---|
| 30 Activities + XML layouts | 1 app activity + 12 plugin activities + Flutter routes | all UI re-implemented in Dart |
| `CALL_PHONE`, `READ_CONTACTS`, `GET_ACCOUNTS`, `READ_PROFILE` | **removed** | contact/phone access no longer requested; use `tel:`/`share` intents |
| 6 permissions | 19 permissions | push, billing, biometrics, media, ads attribution |
| 0 services / 0 receivers | 16 services / 15 receivers / 6 providers | FCM, WorkManager, media FGS, boot/reschedule |
| Manual activation only | activation **+ Play Billing + wallets + gateways** | hybrid monetization |
| `http://myschool.ng/` | HTTPS default (ISRG root bundled; cleartext still allowed) | see §2.12 |
| v1-only, debug-signed (supplied file) | v2 + v3, self-consistent, Play source stamp | cannot update the supplied install in place |
| Static dashboard | performance chart, leaderboard, chat, AI, video | engagement layer |
| Toast-only feedback | shimmer, skeletons, spring animations, haptics-style polish | perceived speed |

---

## 3. News & Updates — deep dive

### 3.1 How the old app did it (recovered, v4.0.2)

- `NewsActivity` → list from `GET /api/blog?tag=latest_posts&limit=25`
- `EventActivity` → list from `GET /api/events?tag=events&limit=25`
- `ViewNewsActivity` → detail; the URL is opened with `view_source=mobile` appended
- `ViewWebContentActivity` → generic in-app WebView
- Item shapes:
  - news: `{ "title", "date_posted", "url" }`
  - events: `{ "title", "event_date", "news_url" }`
- No images, no rich cards, no share, no caching, no push.

### 3.2 What the new app adds (evidence)

**Artwork**

- `news.webp` — 1300×~700 editorial photo used as the news hero/placeholder.
- `event.png` — 236×~130 photo used for event thumbnails.
- `screen4.png` — the news card design shown in the bundled onboarding artwork (see below).

**Screen 4 card anatomy (measured from the bundled onboarding artwork)**

```
┌───────────────────────────────────────────────────────────────┐
│  JAMB announces dates for UTME registration, mock and main    │  ← title, 2 lines,
│  exams                                                        │    bold, ~15–16sp, ink
│                                                               │
│  Read more ›                              ┌───────────────┐   │  ← red link, 12–13sp
│                                           │   thumbnail   │   │    (72×56, r=10)
└───────────────────────────────────────────└───────────────┘───┘
  white surface, radius ~20, horizontal padding 16, vertical 14
  soft shadow, no border; card sits on a pink gradient background
```

**Packages that build the feed**

| Concern | Package | UX effect |
|---|---|---|
| List images | `cached_network_image`, `flutter_cache_manager`, `octo_image` | instant thumbnails, disk cache |
| Loading | `shimmer` | skeleton cards while fetching |
| Relative dates | `timeago`, `intl` | "2h ago", "Yesterday" |
| Rich article body | `flutter_html`, `flutter_widget_from_html_core`, `html` | renders the CMS HTML in-app |
| Article container | `flutter_inappwebview`, `webview_flutter` | full site article with `view_source=mobile` |
| Sharing | `share_plus` | share title + URL |
| External links | `url_launcher` | fallback browser, tel/WhatsApp |
| Highlights | `carousel_slider`, `smooth_page_indicator` | top stories carousel |
| Grouping | `sticky_headers` | month/section headers |
| Pagination | `number_pagination` | archive pages |
| Empty state | `empty.svg`, `empty-sub.svg` | no-news illustration |
| Pull-to-refresh | Flutter `RefreshIndicator` | standard |
| Push deep-link *(reconstructed)* | `firebase_messaging` | Dart-level route from payload; manifest has no `VIEW`/`BROWSABLE` filter |

**Likely information architecture**

```
Home
 └─ "News & Updates" section (screen4 card, "Read more ›")
      └─ News & Updates screen
           ├─ Tab 1: All
           ├─ Tab 2: News        (GET /api/blog?tag=latest_posts&limit=25)
           └─ Tab 3: Events      (GET /api/events?tag=events&limit=25)
                └─ Article detail
                     ├─ in-app reader (HTML/WebView)
                     ├─ Share (share_plus)
                     └─ Open in browser (url_launcher)
```

### 3.3 Reconstructed flow

```
            ┌──────────────┐     refresh      ┌──────────────────┐
  open ───▶ │ NewsScreen   │ ───────────────▶ │ NewsRepository   │
            │ (tabs)       │ ◀─────────────── │ + cache          │
            └──────┬───────┘   items/error    └────────┬─────────┘
                   │ tap                               │ GET /api/blog
                   ▼                                   │ GET /api/events
            ┌──────────────┐                           ▼
            │ NewsDetail   │◀──── title/date/url ── MySchool API
            │ WebView/HTML │
            └──────┬───────┘
                   ├─ Share  → share_plus
                   └─ Browser→ url_launcher
```

### 3.4 Style specification for the feed

| Element | Spec |
|---|---|
| Screen background | `#FFF7F9` light / `#121212` dark; optional pink gradient header |
| App bar | transparent → white on scroll; title "News & Updates"; bell with badge |
| Tabs | pill/underline, selected crimson `#D32F2F`, unselected `#6B6B6B`, 14sp medium |
| Card | white, radius 20, padding 16, shadow `0 6 18 rgba(0,0,0,.06)` |
| Card title | 15–16sp, w600, height 1.35, ink `#1C1B1F`, max 2 lines |
| CTA | "Read more ›", 12.5sp, w600, crimson `#D32F2F` |
| Thumbnail | 72×56, radius 10, `BoxFit.cover`, right-aligned |
| Meta | date, 11.5sp, `#8A8A8A`, `timeago` |
| Divider | none; 12–14 gap between cards |
| Skeleton | base `#EEEEEE`, shimmer `#F5F5F5 → #FFFFFF`, same card radius |
| Empty | centered `empty.svg`, 18sp title, 13sp subtitle, retry pill |
| Pull-to-refresh | `RefreshIndicator` in crimson |
| Detail | white app bar, back, share; body `WebView` with `view_source=mobile`; progress bar 2px crimson |
| Events | same card, date chip `event_date`, tap opens `news_url` |

### 3.5 API mapping (unchanged contract)

```http
GET https://myschool.ng/api/blog?tag=latest_posts&limit=25&device_type=mobile&source=mobile
GET https://myschool.ng/api/events?tag=events&limit=25&device_type=mobile&source=mobile
```

Response envelope (old contract, still the shape the CMS returns):

```json
{ "status": "1", "message": "...", "data": [ { "title": "...", "date_posted": "...", "url": "..." } ] }
```

The kit parser accepts both the envelope and a bare array, and both `data.url` / `data.news_url`.

### 3.6 Banners and imagery

- Hero/banner: `news.webp` (bundled editorial photo) with a dark gradient scrim and white title.
- Event thumbnail fallback: `event.png`.
- Network image with `cached_network_image`; on error show a crimson-tinted `news.webp` placeholder.
- Aspect ratios: hero 16:9, card thumb 9:7, banner 2.4:1.

### 3.7 Push integration for news

Suggested topics (FCM):

| Topic | Trigger |
|---|---|
| `news` | every new blog post |
| `events` | new event / exam date |
| `results` | result released |
| `all` | broadcast |

Payload:

```json
{
  "notification": { "title": "JAMB announces UTME dates", "body": "Registration, mock and main exams" },
  "data": { "type": "news", "id": "12345", "url": "https://myschool.ng/..." }
}
```

Handle in `FirebaseMessaging.onMessageOpenedApp`: route to `NewsDetailScreen(url: data.url)`.
The kit exposes `NotificationCenter.handleRemoteMessage(...)` for exactly this.

---

## 4. UI/UX design system (reconstructed)

### 4.1 Colour palette (sampled from the bundled onboarding artwork)

| Token | Hex | Seen in |
|---|---|---|
| `primary` (crimson) | `#D32F2F` | "Read more", "% score" badge, links |
| `primaryDeep` | `#B71C1C` | pressed states, score badge edge |
| `rose50` | `#FFF1F5` | news screen background |
| `rose100` | `#FCE4EC` | card tints |
| `rose200` | `#F8BBD0` | clock/banner gradient |
| `peach` | `#FFE8D6` | gradient tiles |
| `lavender` | `#EDE7F6` | leaderboard pill |
| `indigo` | `#5E35B1` | leaderboard text |
| `mint` | `#E8F5E9` | success tiles |
| `ink` | `#1C1B1F` | titles |
| `inkMuted` | `#6B6B6B` | body/meta |
| `surface` | `#FFFFFF` | cards |
| `surfaceAlt` | `#F7F7F9` | scaffold |
| `darkSurface` | `#121212` / `#1E1E1E` | dark theme |
| `gold` / `silver` / `bronze` | `#F9A825` / `#9E9E9E` / `#A1887F` | tier badges |
| `success` | `#2E7D32` | correct answers |
| `error` | `#C62828` | wrong answers |

Gradients:

```dart
// pink clock / banner
LinearGradient(colors: [#FFE3EC, #F8BBD0], begin: topLeft, end: bottomRight)
// lavender leaderboard
LinearGradient(colors: [#F3EDFF, #D9CCFF], begin: centerLeft, end: centerRight)
// peach feature tile
LinearGradient(colors: [#FFF3E0, #FFE0B2], begin: topLeft, end: bottomRight)
```

### 4.2 Typography

**No text font file is bundled** — `FontManifest.json` contains only `MaterialIcons`,
`CupertinoIcons` and 12 KaTeX families. The app therefore uses the **platform default**
(Roboto on Android) with the Material 3 text theme.

| Style | Size / weight | Use |
|---|---|---|
| display | 28–32 / w700 | score, onboarding |
| headline | 22–24 / w700 | screen titles |
| title | 16–18 / w600 | card titles |
| body | 14–15 / w400, height 1.45 | article text |
| label | 12–13 / w600 | CTAs, tabs |
| caption | 11–12 / w400 | dates, meta |

Math uses `flutter_math_fork` with `KaTeX_Main`/`KaTeX_Math` and the other KaTeX faces.
Icons: `MaterialIcons` + `CupertinoIcons` only.

### 4.3 Spacing, radii, elevation, motion

| Token | Value |
|---|---|
| Space scale | 4, 8, 12, 16, 20, 24, 32 |
| Screen padding | 16–20 horizontal |
| Card radius | 20 (large), 16 (medium), 12 (small) |
| Thumbnail radius | 10 |
| Pill radius | 999 |
| Button height | 48–52 |
| Elevation | 0 + soft shadow `0 6 18 rgba(0,0,0,.06)` |
| Card gap | 12–14 |
| Section gap | 24 |
| Motion | 180–240 ms easeOut for taps; spring for score reveal; shimmer 1200 ms loop; 250 ms page transitions |

### 4.4 Component inventory (each component → evidence → kit file)

| Component | Where seen | Style | Kit file |
|---|---|---|---|
| News card | `screen4.png` | white, r20, title + red CTA + 72×56 thumb | `widgets/news_card.dart` |
| News list tile | inferred | compact, date + chevron | `widgets/news_card.dart` (`NewsListTile`) |
| Section header | `screen3.png` | title + "See all" | `widgets/section_header.dart` |
| Gradient feature tile | `screen3.png` | peach/mint gradient, title, CTA, icon | `widgets/section_tile.dart` |
| Leaderboard pill | `leader-board-btn.png` | lavender gradient, bar icon, indigo label | `widgets/leaderboard_button.dart` |
| Performance card | `screen1.png` | white r20, chart, red sparkline | `widgets/performance_chart_card.dart` |
| Score badges | `screen1.png` | red "% score", white "JAMB Score" | `widgets/stat_badge.dart` |
| Simulator tile | simulator assets | crest + name + chevron | `widgets/simulator_tile.dart` |
| Notification bell + badge | FCM + chat badge | icon + red count | `widgets/notification_badge.dart` |
| Skeleton loader | `shimmer` dep | grey blocks, shimmer | `widgets/skeleton.dart` |
| Empty state | `empty.svg` | art + title + retry | `widgets/empty_state.dart` |
| Article reader | `flutter_html`/webview | progress + share | `screens/news_detail_screen.dart` |
| Updates feed | `event.png` | tabbed news + events | `screens/updates_screen.dart` |
| Notification centre | FCM | read/unread, mark all | `screens/notifications_screen.dart` |

### 4.5 Screen-by-screen

1. **Splash / onboarding** — full-bleed gradient (`screen_bg.png`, `screen_bg_2.png`), centred
   `logo-light.png`/`logo.png`, pager dots (`indicator.png`), then auth.
2. **Auth** — white sheet over gradient, rounded 24, logo, email/username field, password,
   primary crimson button, divider "or", Google/Apple buttons, "Activate code" link.
3. **Home / dashboard** — greeting + avatar (`user.png`), search, performance card (`screen1`),
   leaderboard pill, 2-column feature tiles (`screen3`: video lessons, POST UTME, project
   materials), news carousel (`screen4`), bottom navigation.
4. **Simulator hub** — 5 cards with crest assets; mode chips (Practice 20+10 / Exam 60+40),
   subject multi-select, start CTA.
5. **Exam runner** — top progress + countdown (`flutter_timer_countdown`), question card with
   math (`flutter_math_fork`) and image (`photo_view`), option tiles (A–E), question palette
   (`number_pagination`), sticky subject header, submit sheet.
6. **Result** — spring score reveal, score ring, `fl_chart` breakdown, subject rows, JAMB score,
   leaderboard CTA, review answers, sound `done.wav`.
7. **Video lessons** — 16:9 player (`better_player_plus`/`chewie`), playlist list, wakelock,
   fullscreen, YouTube variant (`youtube_player_flutter`).
8. **News & Updates** — as specified in §3.4.
9. **Leaderboard** — header card "Points: X from Y CBT", tabs daily/weekly/challenge, ranked
   rows with avatar, username, points, exam count, JAMB score, time advantage.
10. **Chat** — avatar cluster + "Chat" bubble + red unread badge (`screen2`), thread bubbles,
    composer, attach (`image_picker`), share (`share_plus`).
11. **Payments** — order summary, method list (Google Pay, Flutterwave, Paystack, bank transfer),
    logos from assets, secure checkout in WebView, success/failure states.
12. **Profile / documents** — avatar, editable fields, activation status, downloads list (PDF/DOC),
    `open_file`, settings (dark mode, notifications), logout.

---

## 5. Reusing this in another app

The kit under `new-app-ui-kit/` is intentionally small and dependency-light:

```
new-app-ui-kit/
├── pubspec.yaml                 # flutter + http + webview_flutter
├── README.md                    # component/style map + recipes
├── lib/
│   ├── main.dart                # demo wiring
│   ├── design/app_theme.dart    # colours, spacing, radii, Material 3 theme
│   ├── models/news_item.dart    # NewsItem / EventItem + tolerant JSON parsing
│   ├── data/news_repository.dart# live API + in-memory cache + seed fallback
│   ├── notifications/notification_center.dart
│   ├── utils/relative_time.dart
│   ├── widgets/                 # 10 reusable components
│   └── screens/                 # home, news, updates, detail, notifications
└── docs/FCM_SETUP.md            # optional Firebase wiring
```

Recipes:

- **News only**: copy `models/`, `data/`, `widgets/news_card.dart`, `screens/news_screen.dart`.
- **Design system only**: copy `design/app_theme.dart` (no other imports).
- **Updates tab**: `screens/updates_screen.dart` merges news + events, sorted by date.
- **Push**: implement `NotificationCenter.handleRemoteMessage` in your Firebase handler and
  deep-link to `NewsDetailScreen`.

All colours/radii/spacing are tokens in `AppColors`/`AppSpacing`/`AppRadii`, so re-skinning is a
single-file change.

---

## 6. Getting the exact Dart code (optional next step)

The base split lacks `libapp.so`. To recover real Dart strings/classes:

1. **Universal APK** (contains `lib/arm64-v8a/libapp.so`) — install from a trusted source, or
2. **Split APKs from a device**:
   ```bash
   adb shell pm path com.myschool.cbt
   adb pull /data/app/.../base.apk
   adb pull /data/app/.../split_config.arm64_v8a.apk
   ```
   Then `unzip split_config.arm64_v8a.apk lib/arm64-v8a/libapp.so`.
3. Analyse `libapp.so`:
   - `strings`/`rabin2 -z` for route names, endpoint paths, UI copy, asset keys.
   - A Flutter AOT decompiler (e.g. Blutter) for function/symbol recovery — note this is a
     third-party tool, separate from REA.
4. Re-run REA `inspect-android-package` on the universal APK for the full component list.

Until then, §2–§4 are limited to what the base split proves.

---

## 7. Evidence index

| Claim | Evidence |
|---|---|
| 8.2.2 / code 84 / min 24 / target 36 | `inspect_android_package.json` |
| 19 permissions | `inspect_android_package.json` → `permissions` |
| FCM, billing, biometrics, wallet, media service | `inspect_android_package.json` → `components`, `manifest` |
| 250 Dart packages | `DART_PACKAGES.txt` (from gzip `NOTICES.Z`) |
| Flutter assets / simulator art / news art | `screen*.png`, `news.webp`, `event.png`, `*-simulator.png`, `ai.png`, `video_lesson.png` |
| News card layout | `screen4.png` |
| Performance chart / scores | `screen1.png` |
| Chat + unread badge | `screen2.png` |
| Feature tiles (video, POST UTME, projects) | `screen3.png` |
| Old news/event contract | `API_CONTRACT.md` §News |
| Old feature mapping | `FEATURES.md` |
| HTTPS/cert pinning hint | `assets/flutter_assets/assets/certs/isrgrootx1.pem` (APK asset) |

---

*Generated from static analysis of the 8.2.2 base split. UI code in `new-app-ui-kit/` is a
reconstruction of the recovered design, not decompiled Dart.*
