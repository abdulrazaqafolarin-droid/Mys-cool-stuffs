# Validation record

Run on 2026-12-04 with a minimal Dart SDK extract (Dart **3.14.2** stable, windows_x64).

| Check | Command | Result |
|---|---|---|
| Syntax / parse all kit files | `dart format --output=none lib` | 22 files parsed, **0 syntax errors** (17 files reformatted once, then 0 changed) |
| Pure models | `dart analyze lib/models/news_item.dart lib/utils/relative_time.dart` | **No issues found** |
| Data layer | temp pure-Dart package with `http: ^1.2.0` → `dart analyze lib` (news_item + news_repository) | **No issues found** |

## Not run

`flutter analyze` was not possible in this environment: no Flutter SDK is installed and the
system drive was at 100% capacity. The widget/screen files depend on Flutter, `webview_flutter`
and `share_plus`; those APIs were reviewed against Flutter 3.19+ signatures but not
machine-checked.

To finish validation on a machine with Flutter:

```bash
cd APP_FEATURES/new-app-ui-kit
flutter pub get
flutter analyze
```

The only version-sensitive API used is `SegmentedButton.styleFrom` (Flutter 3.10+) and
`ListenableBuilder` (3.10+); both are available on the declared minimum Flutter 3.19.
