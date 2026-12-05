# New-app UI kit (Flutter)

> Full repository guide: [`../../README.md`](../../README.md)

Reconstructed, reusable Flutter UI for the **MySchool 8.2.2** design recovered from the
base APK's bundled screenshots and assets. It focuses on the **News & Updates** experience
plus the core dashboard components, and is deliberately small:

- Flutter SDK + `http` + `webview_flutter` + `share_plus`
- No state-management framework, no code generation, no Firebase config required
- Every colour/radius/space is a token in `lib/design/app_theme.dart`

> This is a **reconstruction**, not decompiled Dart. The 8.2.2 base APK does not contain
> `lib/arm64-v8a/libapp.so` (the Dart AOT snapshot), so exact widget code cannot be recovered
> from it. See `../NEW_APP_8.2.2_UPGRADES.md` §6 and the exact JADX records in
> `../REA_VERIFICATION.md`.

## Run

```bash
cd APP_FEATURES/new-app-ui-kit
flutter pub get
flutter run                      # demo data (default)
flutter run --dart-define=DEMO=false   # live myschool.ng API
```

`webview_flutter` needs the usual platform setup (min iOS 12 / Android minSdk 21+). The kit
targets the new app's `minSdk 24`.

## File map

| File | What it gives you |
|---|---|
| `lib/design/app_theme.dart` | `AppColors`, `AppSpacing`, `AppRadii`, `AppShadows`, Material 3 light/dark themes |
| `lib/models/news_item.dart` | `FeedItem` / `FeedKind` with tolerant parsing of the old CMS keys |
| `lib/data/news_repository.dart` | `HttpNewsApi` (blog/events endpoints), in-memory cache, `DemoNewsApi` |
| `lib/notifications/notification_center.dart` | In-app notification store + FCM payload normaliser |
| `lib/utils/relative_time.dart` | `relativeTime`, `formatDate`, `monthYear` (no `intl` needed) |
| `lib/widgets/app_card.dart` | Base white card: radius 20, padding 16, soft shadow |
| `lib/widgets/news_card.dart` | `NewsCard` (screen4 design), `NewsListTile`, `NewsThumb` |
| `lib/widgets/section_tile.dart` | Gradient feature tile (video lessons / POST UTME / projects) |
| `lib/widgets/performance_chart_card.dart` | CustomPainter sparkline card (screen1) |
| `lib/widgets/stat_badge.dart` | `PercentScoreBadge`, `ScoreCard` (screen1) |
| `lib/widgets/leaderboard_button.dart` | Lavender "View Leaderboard" pill |
| `lib/widgets/simulator_tile.dart` | JAMB/WAEC/NECO/Challenge/Custom row |
| `lib/widgets/notification_badge.dart` | Bell + red unread counter |
| `lib/widgets/skeleton.dart` | Shimmer, `NewsCardSkeleton`, `FeedSkeleton`, `DashboardSkeleton` |
| `lib/widgets/empty_state.dart` | `EmptyState`, `ErrorState` |
| `lib/screens/home_screen.dart` | Dashboard + News tab + Profile tab |
| `lib/screens/news_screen.dart` | Tabbed All / News / Events feed |
| `lib/screens/updates_screen.dart` | Chronological updates merged by month |
| `lib/screens/news_detail_screen.dart` | WebView reader with `view_source=mobile` + share |
| `lib/screens/notifications_screen.dart` | Notification centre (read/unread/dismiss) |
| `lib/main.dart` | Demo wiring |

## Style spec (recovered)

| Token | Value |
|---|---|
| Primary | `#D32F2F` (crimson) |
| Deep primary | `#B71C1C` |
| Backgrounds | `#FFF1F5` rose / `#F7F7F9` neutral |
| Leaderboard | `#EDE7F6 → #D1C4E9` with `#5E35B1` text |
| Ink | `#1C1B1F`, muted `#6B6B6B`, faint `#8A8A8A` |
| Card | white, radius 20, padding 16, shadow `0 6 18 rgba(0,0,0,.06)` |
| Thumbnail | 72×56, radius 10 |
| CTA | 12.5sp w600 crimson + chevron |
| Title | 15.5sp w600, line-height 1.35, max 2 lines |
| Typography | platform default (Roboto); no text font is bundled in 8.2.2 |
| Icons | MaterialIcons + CupertinoIcons |
| Math | `flutter_math_fork` + KaTeX families (only in exam questions) |
| Motion | 180–240 ms easeOut taps, 1200 ms shimmer, spring score reveal |

## News data contract

```http
GET https://myschool.ng/api/blog?tag=latest_posts&limit=25&device_type=mobile&source=mobile
GET https://myschool.ng/api/events?tag=events&limit=25&device_type=mobile&source=mobile
```

The 4.0.2 app used `http://myschool.ng/`; 8.2.2 bundles the ISRG Root X1 certificate, so the
kit defaults to HTTPS. Override `HttpNewsApi(baseUrl: ...)` if your deployment differs.

`FeedItem.fromJson` accepts:

- `title`
- `date_posted` / `event_date` / `date` / `published_at` / `created_at` (ISO string or epoch int)
- `url` / `news_url` / `link` / `permalink`
- `image` / `photo` / `thumbnail` / `featured_image` / `image_url`

## Reuse recipes

**Only the news feed**

```text
copy lib/models/news_item.dart
copy lib/data/news_repository.dart
copy lib/utils/relative_time.dart
copy lib/widgets/app_card.dart, news_card.dart, skeleton.dart, empty_state.dart
copy lib/screens/news_screen.dart, news_detail_screen.dart
copy the AppColors/AppSpacing/AppRadii classes from design/app_theme.dart
```

**Only the design system**

Copy `lib/design/app_theme.dart` — it has no other imports.

**Add FCM**

See `docs/FCM_SETUP.md`; the only integration point is
`NotificationCenter.handleRemoteMessage(...)`.

## Validation

`dart format` (Dart 3.14.2) parsed all 22 files with **0 syntax errors**, and `dart analyze`
passed on the pure-Dart models and the `http`-backed repository. Full `flutter analyze` was not
possible here (no Flutter SDK). See `VALIDATION.md`.

## Notes on fidelity

- The pink clock/banner gradients, the red "Read more ›" CTA and the 72×56 thumbnail are taken
  directly from `screen4.png`.
- The performance card, `% score` and `JAMB Score` blocks follow `screen1.png`.
- The three gradient tiles mirror `screen3.png`.
- The leaderboard pill mirrors `leader-board-btn.png`.
- The chat/unread badge and dark-mode/logo variants are documented in
  `../NEW_APP_8.2.2_UPGRADES.md` but are not part of this kit.
