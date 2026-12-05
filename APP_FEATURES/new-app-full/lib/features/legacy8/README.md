# legacy8 — reusable 8.2.2 feature set

Self-contained Dart modules for the screens and APIs recovered from the
live MySchool 8.2.2/8.2.3 APK (`libapp.so`). Each module owns its models,
repository, screens and route names, so you can lift a single feature into
another Flutter app without taking the whole project.

## Modules

| Feature | Module | Main screen | Endpoints |
|---|---|---|---|
| Novels | `novels_module.dart` | `NovelsScreen` | `/api/classroom/novels`, `/api/classroom/novels/chapters` |
| JAMB brochure | `brochure_module.dart` | `BrochureScreen` | `/api/classroom/brochure` |
| Lesson notes | `notes_module.dart` | `NotesScreen` | `/api/classroom/subjects`, `/api/classroom/v2/topic` |
| Video lessons | `videos_module.dart` | `VideoLessonsScreen` | `/api/classroom/videos`, `/api/classroom/v2/topics-questions` |
| Store | `store_module.dart` | `StoreScreen` | `/api/shop/store-data`, `/api/shop/checkout`, `/api/materials` |
| Marketplace | `marketplace_module.dart` | `MarketplaceScreen` | `/api/marketplace`, `/api/marketplace/member/marketplace` |
| Connect | `connect_module.dart` | `ConnectScreen` | `/api/members/friends`, `/api/members/messages`, `/api/groups/member/groups` |
| Dashboard | `dashboard_module.dart` | `DashboardScreen` | `/api/app/home`, `/api/desktop-home-feeds` |
| News | `news_module.dart` | `NewsScreen` | `/api/blog/v2`, `/api/blog/v2/notifications` |

## Quick use

```dart
import 'package:http/http.dart' as http;

import 'features/legacy8/index.dart';

final api = ApiClient(client: http.Client(), baseUrl: 'https://myschool.ng');
final demo = AppConfig.demoMode;

// one feature
Navigator.push(
  context,
  Legacy8Router.route(key: 'novels', api: api, demoMode: demo),
);

// or the launcher for all 9 features
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => Legacy8HubScreen(api: api, demoMode: demo)),
);
```

Each module exposes a `screen()` factory:

```dart
NovelsModule.screen(api: api, demoMode: demo)
BrochureModule.screen(api: api, demoMode: demo)
NotesModule.screen(api: api, demoMode: demo)
VideosModule.screen(api: api, demoMode: demo)
StoreModule.screen(api: api, demoMode: demo)
MarketplaceModule.screen(api: api, demoMode: demo)
ConnectModule.screen(api: api, demoMode: demo)
DashboardModule.screen(api: api, demoMode: demo)
NewsModule.screen(api: api, demoMode: demo)
```

## Route names

`Legacy8Routes` mirrors the recovered 8.2.2 routes, for example:

- `/study/novels`
- `/study/jamb-brochure`
- `/study/notes/subjects`
- `/study/video-lessons/:id`
- `/store`
- `/marketplace`
- `/account/connect`
- `/home`

## Live vs demo

`demoMode: true` uses local sample data and never touches the network.
`demoMode: false` calls the recovered endpoints above. The base URL comes
from `ApiClient` / `AppConfig`, so you can point it at a proxy or mock.

## Novels content

The live endpoints are public and return:

- **90 novel records** from `/api/classroom/novels`
- **93 chapter revision summaries** from `/api/classroom/novels/chapters`

The chapters endpoint returns every chapter in one response and ignores
`novel_id`, so `NovelsRepository.chapters()` filters locally. The API does
**not** contain the full published novels; the chapter records are revision
summaries. The screen says so at the bottom of each chapter.

The app bundles the catalogue at
`assets/novels/novels_combined.json` (90 titles, 93 chapter summaries).
`NovelsModule` uses that asset automatically in demo mode and falls back to
the small built-in sample if the file is missing.

To refresh the asset:

```bash
python tools/fetch_novels.py --out novels_export
cp novels_export/novels_combined.json assets/novels/novels_combined.json
```

Or pass a different file explicitly:

```dart
NovelsModule.screen(
  api: api,
  demoMode: true,
  assetPath: 'assets/novels/novels_combined.json',
)
```

Add the asset to `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/novels/novels_combined.json
```

`NovelsModule.screen()` and `NovelsModule.detailScreen()` both accept
`assetPath`. The JSON format is the script's `novels_combined.json`; the raw
API response is also accepted.

## Notes

- These are **reusable implementations**, not decompiled Flutter source.
- Widget trees are deliberately simple so you can restyle or replace them.
- No MySchool proprietary content, images, or question bank is bundled.
- No secrets or credentials are included.
