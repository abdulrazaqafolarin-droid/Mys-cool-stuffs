# MySchool Reverse Engineering & Reusable Code

A private, code-and-documentation repository for the MySchool Android app:
the original **4.0.2 native Java** build and the newer **8.2.2/8.2.3 Flutter**
build. It contains reusable implementations, recovered API/route evidence,
feature inventories and reconstruction notes.

> **If you are an AI coding agent:** read
> [§0 AI-agent entry point](#0-ai-agent-entry-point), then
> [§1 Repository map](#1-repository-map), then
> [§11 AI-agent playbook](#11-ai-agent-playbook). Those three sections tell you
> what is safe to edit, where every feature lives, how to validate changes and
> which files are evidence-only.

---

## Table of contents

- [0. AI-agent entry point](#0-ai-agent-entry-point)
- [1. Repository map](#1-repository-map)
- [2. Provenance and versions](#2-provenance-and-versions)
- [3. Quick start](#3-quick-start)
- [4. Old native app — reusable Android library](#4-old-native-app--reusable-android-library)
- [5. New Flutter app — 8.2.2/8.2.3 reconstruction](#5-new-flutter-app--822823-reconstruction)
- [6. `legacy8` reusable feature modules](#6-legacy8-reusable-feature-modules)
- [7. UI kit](#7-ui-kit)
- [8. Evidence, generated data and docs](#8-evidence-generated-data-and-docs)
- [9. API contract summary](#9-api-contract-summary)
- [10. Feature coverage and known gaps](#10-feature-coverage-and-known-gaps)
- [11. AI-agent playbook](#11-ai-agent-playbook)
- [12. Security, licensing and content rules](#12-security-licensing-and-content-rules)
- [13. Glossary](#13-glossary)
- [14. Complete file index](#14-complete-file-index)
- [15. One-paragraph handoff](#15-one-paragraph-handoff)

---

## 0. AI-agent entry point

### 0.1 What this repository is

- A **reusable Android Java library** for the 4.0.2 app: 53 features, 68 Java
  sources, no Retrofit/Gson/AndroidX/Room/Firebase.
- A **reusable Flutter app** for the 8.2.2/8.2.3 app: 64 Dart files, demo mode
  by default, live adapters where the API is known.
- Nine **self-contained `legacy8` modules**: News, Novels, JAMB brochure, lesson
  notes, video lessons, store, marketplace, connect and dashboard.
- **Evidence and docs**: REA/JADX verification, Dart AOT facts, routes, URLs,
  API contract, feature inventories, upgrade report and validation notes.

### 0.2 What this repository is not

- It is **not** a byte-for-byte decompilation of the Flutter app. The original
  Dart method bodies and widget trees are not recoverable from the AOT
  `libapp.so`; the Flutter app is an evidence-based reconstruction.
- It does **not** include the APK, SQLite question bank, question exports,
  images, raw APK extraction or AI dumps. Those are local-only and excluded by
  `.gitignore`.
- It does **not** include third-party credentials. FCM, OAuth, billing,
  payment gateways, biometrics, live chat and the real AI backend are adapter
  points.

### 0.3 Five-minute orientation

| If you need… | Open |
|---|---|
| The old app's complete feature list | `APP_FEATURES/FEATURES.md` |
| The old app's reusable Java code | `APP_FEATURES/reusable-app/` |
| The new app's feature inventory | `APP_FEATURES/NEW_VERSION_FEATURES.md` |
| The new app's exact routes/endpoints | `APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md` |
| The new app's reusable Flutter code | `APP_FEATURES/new-app-full/` |
| The 9 self-contained feature modules | `APP_FEATURES/new-app-full/lib/features/legacy8/` |
| The API contract | `APP_FEATURES/API_CONTRACT.md` |
| The REA/JADX verification | `APP_FEATURES/REA_VERIFICATION.md` |
| Validation status | `APP_FEATURES/new-app-full/VALIDATION.md` |
| The extracted-dataset index | `INDEX.txt` |

### 0.4 Non-negotiable invariants

1. **Demo mode is the default** for the Flutter app (`DEMO=true`).
2. **No secrets in source.** Never commit API keys, Firebase config, OAuth
   client secrets, payment keys or signing keys.
3. **No proprietary content.** Do not commit the APK, SQLite bank, question
   exports, images, raw extraction or full novel text.
4. **Old app stays dependency-free**: Android SDK + `org.json` + SQLite only.
5. **New modules stay self-contained**: models, repository, screens, route and
   exports in one feature folder.
6. **Evidence files are read-only** unless you are deliberately refreshing the
   evidence with REA/JADX.
7. **Use HTTPS** for new work. The old app used cleartext HTTP; the reusable
   library keeps a cleartext flag only for compatibility.

### 0.5 Suggested prompt for an AI agent

```text
Read README.md, APP_FEATURES/FEATURES.md, APP_FEATURES/API_CONTRACT.md,
APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md and
APP_FEATURES/new-app-full/lib/features/legacy8/README.md.

Then use §11 (AI-agent playbook) to locate the code. Keep demo mode working,
do not commit APKs/DBs/images/raw extraction/secrets, and update the relevant
doc when you add an endpoint or feature. Run the validation commands in §11.4
before claiming a change is complete.
```

---

## 1. Repository map

```text
.
├── README.md                         this guide
├── INDEX.txt                         extracted-dataset + analysis index
├── .gitignore                        excludes APK/DB/images/raw/secrets
└── APP_FEATURES/
    ├── FEATURES.md                   old app: all 53 features + evidence
    ├── API_CONTRACT.md               old + new endpoints, params, shapes
    ├── REA_VERIFICATION.md           exact APK/signature/component checks
    ├── NEW_VERSION_FEATURES.md       new app: feature inventory + remaining work
    ├── NEW_APP_8.2.2_UPGRADES.md     upgrade groups, News deep dive, UI/UX
    ├── NEW_APP_8.2.2_DART_AOT.md     Dart AOT evidence: package, routes, URLs
    ├── EVIDENCE/
    │   └── README.md                 what evidence exists and what is local-only
    ├── GENERATED/
    │   ├── 8.2.2-libapp-facts.json   machine-readable AOT facts
    │   ├── 8.2.2-routes.txt          recovered go_router routes
    │   └── 8.2.2-urls.txt            recovered API URLs
    ├── reusable-app/                 old 4.0.2 Android Java library
    ├── new-app-full/                 new 8.2.2/8.2.3 Flutter reconstruction
    └── new-app-ui-kit/               smaller Flutter UI kit for reference
```

### 1.1 Included vs excluded

**Included**

- Java source, Dart source, Gradle/pubspec files.
- Markdown docs and generated text evidence.
- `novels_combined.json` (public API metadata/summaries).
- `tools/fetch_novels.py` and the `new-app-ui-kit/` reference code.
- `INDEX.txt` (an index of the local extracted datasets; the datasets are not
  in this repo).

**Excluded (local workspace only)**

- `*.apk`, `*.aab`, `*.db`, `*.sqlite`, the question bank.
- Question exports, `JAMB/`, `By_Subject/`, `By_Exam_Body/`.
- Raw APK extraction (`classes.dex`, `resources.arsc`, assets).
- Question images, screenshots, AI dumps.
- API keys, Firebase config, signing keys.

The local workspace paths used during the analysis were:

```text
C:\Users\HP\Downloads\MySchool_ReverseEngineered\
C:\Users\HP\Downloads\rea-tools\
C:\Users\HP\Downloads\myschool-live.apk
C:\Users\HP\Downloads\Mys-cool-stuffs\        (this publish copy)
```

---

## 2. Provenance and versions

### 2.1 Old app

| Fact | Value |
|---|---|
| File | `MySchool  '19 PRO.apk` |
| Package | `com.myschool.cbt` |
| Version | **4.0.2 (19)** |
| Min / target SDK | 11 / 26 |
| Classes | **2,136** |
| Resources | **4,022** |
| Components | 30 activities, 0 services, 0 receivers, 0 providers |
| Signing | v1-only, Android debug certificate |
| SHA-256 | `d4b0aafd5d52da4207d332e8aa4a8a21326279e479d8b00132b26315a1b80d52` |
| Reusable code | `APP_FEATURES/reusable-app/` |

### 2.2 New app

| Fact | Value |
|---|---|
| File | `myschool-live.apk` (official universal download) |
| Package | `com.myschool.cbt` |
| Version | **8.2.3 (85)** — the endpoint/route set is the 8.2.2-era contract |
| Min / target SDK | 24 / 36 |
| Classes | **5,390** |
| Resources | **1,016** |
| Components | 50 (13 activities, 16 services, 15 receivers, 6 providers) |
| Flutter ABIs | `arm64-v8a`, `armeabi-v7a`, `x86_64` |
| Dart package | `package:my_school/` |
| Snapshot hash | `78da37fed6bf1489361a312568249f3f` |
| Signing | v2 + v3, same certificate as 8.2.2 |
| SHA-256 | `e5adf8b9ccb0c95dec616bcc9b44c2f00697cc8ed512a43ff19ecdc76bc7a68d` |
| Reusable code | `APP_FEATURES/new-app-full/` |

### 2.3 Toolchain used

```text
REA                    6.10.1
JADX headless provider 0.7.1
Java                   21.0.13
Dart                   3.5.4 (syntax/analyzer checks only)
Flutter                not installed in the analysis environment
Python                 3.x (novel exporter and validation helpers)
```

---

## 3. Quick start

### 3.1 Old Android library

```bash
cd APP_FEATURES/reusable-app
gradle wrapper --gradle-version 8.7
./gradlew assembleDebug
```

Requirements: JDK 17+, Android SDK 34. The reusable project uses
`minSdk 21`, `targetSdk 34`; the original APK used `minSdk 11`, `targetSdk 26`.

The sample app needs the licensed assets that are excluded from this repo:

```text
APP_FEATURES/reusable-app/app/src/main/assets/Myschool_question_db_2.db
APP_FEATURES/reusable-app/app/src/main/assets/exam_images/
```

If those files are absent, the code still compiles, but exam/study screens
cannot load real questions or images.

### 3.2 New Flutter app

```bash
cd APP_FEATURES/new-app-full
flutter create . --project-name myschool_full --platforms=android
flutter pub get
flutter run               # demo mode is the default
```

Live mode:

```bash
flutter run \
  --dart-define=DEMO=false \
  --dart-define=API_BASE=https://myschool.ng
```

The app currently uses demo data for exams; live auth/news endpoints are
partially migrated (see [§10](#10-feature-coverage-and-known-gaps)).

### 3.3 UI kit

```bash
cd APP_FEATURES/new-app-ui-kit
flutter create . --project-name myschool_ui_kit --platforms=android
flutter pub get
flutter run
```

### 3.4 Documentation-only reading

No build is needed to read:

```text
APP_FEATURES/FEATURES.md
APP_FEATURES/API_CONTRACT.md
APP_FEATURES/NEW_VERSION_FEATURES.md
APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md
APP_FEATURES/REA_VERIFICATION.md
APP_FEATURES/new-app-full/VALIDATION.md
```

---

## 4. Old native app — reusable Android library

Location: `APP_FEATURES/reusable-app/`

### 4.1 Design goals

- Android SDK + `org.json` + SQLite only.
- No AndroidX, Room, Retrofit, Gson, Firebase or Kotlin.
- Programmatic UI (no XML layouts) so the screens can be dropped into any app.
- One package tree: `com.myschool.reusable`.
- All network and database work is synchronous; callers use
  `ApiClient.runAsync(...)` for background work.

### 4.2 Package map

```text
com/myschool/reusable/
├── App.java                     sample Application
├── core/
│   ├── AppConfig.java           all recovered endpoints + constants
│   ├── AppBootstrap.java        one-call init (session, DB, notifications)
│   ├── ApiClient.java           GET/POST/bitmap + async helper
│   ├── ApiResponse.java         {status,message,data} envelope
│   ├── DeviceId.java            SHA-1 device identity
│   ├── SessionManager.java      current user, activation, logout, settings
│   ├── Validation.java          email/username/password/phone/code rules
│   ├── NotificationHelper.java  local news/message/general notifications
│   └── WebViewActivity.java     in-app browser + view_source=mobile
├── db/
│   ├── AppDatabase.java         copies/opens the bundled SQLite bank
│   ├── QuestionDao.java         exam, study, search, sync queries
│   └── SubjectDao.java          question_categories
├── model/
│   ├── User.java                logged-in user
│   ├── CustomSettings.java      white-label app settings
│   ├── Subject.java             subject/category
│   ├── Question.java            question + options + explanation
│   ├── ExamSubject.java         subject + per-subject question limit
│   ├── ExamQuestion.java        exam row
│   ├── ExamContext.java         JAMB/exam/practice/custom context
│   ├── ExamResult.java          score, totals, timing
│   ├── NewsItem.java            news row
│   ├── EventItem.java           event row
│   ├── InboxMessage.java        private message
│   └── OrderInfo.java           order/activation info
├── feature/
│   ├── AuthRepository.java          login/register/logout/activation
│   ├── ActivationRepository.java    activation facade
│   ├── ProfileRepository.java       profile read/update
│   ├── QuestionSyncRepository.java  deleted → new → updated → refs sync
│   ├── ExamRepository.java          load questions + post result
│   ├── ExamEngine.java              timer, navigation, scoring
│   ├── StudyRepository.java         filters, paging, search, explanations
│   ├── SyllabusRepository.java      JAMB/WAEC syllabus URLs
│   ├── NewsRepository.java          news/events/cache/local notification
│   ├── NotificationRepository.java  unread badge, FAQ toggle, message alert
│   ├── MessageRepository.java       inbox/thread/reply/compose/sent/delete
│   ├── PaymentRepository.java       order info + payment config/checkout
│   ├── FaqRepository.java           categories/questions/ask/edit/delete
│   ├── RankingRepository.java       challenge/daily/weekly ranking
│   ├── BrochureRepository.java      faculties/courses (offline + API)
│   ├── ContactRepository.java       dial/email/website
│   ├── ServicesRepository.java      agent/reseller links
│   ├── SettingsRepository.java      version/update/sync date/custom settings
│   ├── ImageRepository.java         question images + bitmap cache
│   └── CalculatorEngine.java        + − × ÷, sqrt, expression parser
└── ui/
    ├── LoginActivity, RegisterActivity, DashboardActivity
    ├── ExamSetupActivity, CustomExamActivity, ExamActivity
    ├── ResultActivity, ReviewActivity
    ├── StudyActivity, NewsActivity, InboxActivity
    ├── RankingActivity, SyllabusActivity, FaqActivity, BrochureActivity
    ├── PaymentActivity, ServicesActivity, ContactActivity
    ├── SettingsActivity, ProfileActivity, CalculatorActivity
    ├── ExamSession.java             in-process exam hand-off
    └── Ui.java                      small programmatic-UI helpers
```

### 4.3 The 53 features

The full evidence-backed table is in `APP_FEATURES/FEATURES.md`. Grouped:

| Group | Features |
|---|---|
| App lifecycle | 1 splash/bootstrap, 2 device identity, 8 session, 46 update check, 50 white-label settings, 52 error handling, 53 remote cache |
| Auth | 3 login, 4 registration, 5 forgot password, 6 logout, 7 activation |
| Exams | 9 dashboard, 10 exam entry, 11 subject selection, 12 JAMB context, 13 offline loading, 14 runner, 15 instructions, 16 result/scoring, 17 post result, 18 ranking, 19 explanations, 20 custom exam |
| Study | 21 past questions, 22 search, 23 syllabus, 49 calculator |
| News/notifications | 24 news feed, 25 news detail, 26 events, 27 PM badge, 28 FAQ alerts, 29 local alerts |
| Messaging | 30 inbox, 31 thread/reply, 32 compose, 33 sent, 34 delete/status |
| FAQ | 35 browse, 36 ask/edit/delete, 37 my questions |
| Account/payments | 38 profile view, 39 profile edit/avatar, 40 order code, 41 payment options/checkout |
| Info/services | 42 brochure, 43 contact, 44 services, 51 web viewer |
| Data/media | 45 question sync, 47 images, 48 offline SQLite |

### 4.4 Integration recipe

1. Copy `com/myschool/reusable/` into your app's `src/main/java/`.
2. Add `org.json` and SQLite usage (both are part of the Android SDK; no
   Gradle dependency is required).
3. Register `App` or call `AppBootstrap.init(application)` from your own
   `Application.onCreate()`.
4. Point `core/AppConfig.BASE_URL` at your backend.
5. Register the activities you need in `AndroidManifest.xml`.
6. Put the licensed `Myschool_question_db_2.db` and `exam_images/` under
   `app/src/main/assets/` if you use exams/study.
7. Call repositories from a worker thread, or use
   `ApiClient.runAsync(Callable, Callback)`.

### 4.5 Reuse one feature without the sample app

Each feature is a repository + optional activity:

```java
SessionManager.init(context);
NewsRepository news = new NewsRepository(context);
ApiClient.runAsync(
    () -> news.fetchNews(25),
    new ApiClient.Callback<List<NewsItem>>() {
      @Override public void onSuccess(List<NewsItem> items) { /* render */ }
      @Override public void onError(Exception e) { /* show error */ }
    });
```

Exam scoring:

```java
ExamEngine engine = new ExamEngine(examContext);
ExamResult result = engine.toResult();
```

Question loading:

```java
ExamRepository exams = new ExamRepository(context);
List<ExamQuestion> questions = exams.loadQuestions(examContext);
```

### 4.6 Data and assets

The reusable code expects this SQLite schema:

```text
questions, question_categories, question_ref,
faculty_info, course_info, comm_info
```

The original bank has 45,938 questions, 15 subjects, 9 faculties and 862
courses. The images live under `exam_images/`. Both are intentionally excluded
from this repository; use your licensed copy.

### 4.7 Threading and errors

- Repository methods perform network or disk I/O.
- `ApiClient.runAsync` returns the result on the main thread.
- `ApiResponse` carries `status`, `message` and `data`.
- `ApiClient` throws/returns an error for non-2xx, timeout or invalid JSON.
- The UI activities show toasts/dialogs; replace them with your own UI layer.

---

## 5. New Flutter app — 8.2.2/8.2.3 reconstruction

Location: `APP_FEATURES/new-app-full/`

### 5.1 Architecture

```text
main.dart
  └── AppController.create()
        ├── SessionStore (shared_preferences)
        ├── AuthService (demo or HTTP)
        ├── NewsRepository (demo or HTTP)
        ├── ExamRepository (demo only today)
        └── NotificationCenter
  └── MySchoolApp
        └── HomeShell (bottom navigation)
              ├── HomeScreen
              ├── SimulatorHubScreen
              ├── NewsScreen
              ├── SocialHubScreen
              └── ProfileScreen
```

- Material 3 light/dark theme.
- Demo mode is the default (`AppConfig.demoMode`).
- `ApiClient` is a small GET client for the recovered `{status,message,data}`
  envelope.
- `legacy8/` contains self-contained feature modules that can be used
  independently of the main shell.

### 5.2 File map

```text
lib/
├── main.dart                         app entry
├── app.dart                          MaterialApp + HomeShell + bottom nav
├── core/
│   ├── app_config.dart               demo flag, base URL, old endpoints, flags
│   ├── app_controller.dart           session/auth/news/exams/notifications
│   ├── api_client.dart               GET client + envelope handling
│   └── session.dart                  shared_preferences session/theme/device id
├── data/
│   └── news_repository.dart          NewsApi, HttpNewsApi, demo, cache
├── design/
│   └── app_theme.dart                colors, spacing, radii, shadows, themes
├── features/
│   ├── ai/                           AI screen + HTTP adapter
│   ├── auth/                         models, screen, demo/live service
│   ├── exams/                        models, engine, demo repository, screens
│   ├── faq/                          FAQ screen
│   ├── home/                         dashboard/home screen
│   ├── info/                         brochure/contact/services
│   ├── legacy8/                      9 reusable feature modules (see §6)
│   ├── media/                        video lessons + documents
│   ├── payments/                     payment methods + checkout adapter
│   ├── profile/                      profile + edit profile
│   ├── social/                       chat, leaderboard, social hub
│   └── study/                        study, syllabus, calculator
├── models/
│   └── news_item.dart                tolerant CMS feed model
├── notifications/
│   └── notification_center.dart      in-app notifications + FCM normaliser
├── screens/
│   ├── news_screen.dart              News & Updates tabs
│   ├── news_detail_screen.dart       WebView reader + share
│   ├── notifications_screen.dart     notification centre
│   └── updates_screen.dart           updates feed
├── utils/
│   └── relative_time.dart            “2h ago” formatting
├── widgets/                          reusable cards, skeletons, badges
├── assets/novels/novels_combined.json  90 novels + 93 summaries
└── tools/fetch_novels.py             regenerates the novel asset
```

### 5.3 Demo vs live

| Mode | How | Behaviour |
|---|---|---|
| Demo | default (`DEMO=true`) | any username/password; activation `123456`; demo exams/news/novels |
| Live | `--dart-define=DEMO=false` | `HttpAuthService`, `HttpNewsApi`, live API base URL |
| Live base URL | `--dart-define=API_BASE=https://myschool.ng` | overrides `AppConfig.baseUrl` |

External feature flags in `app_config.dart`:

```text
GOOGLE_SIGN_IN=false
APPLE_SIGN_IN=false
BIOMETRICS=false
PUSH=false
```

### 5.4 Current live status

- `HttpAuthService` uses the old 4.0.2 paths (`/api/members/login/`,
  `/api/app/validate_code`). The 8.2.2 API uses `/api/members/v2/login`
  (POST) and `/api/app/v2/validate-code`.
- `HttpNewsApi` can parse `{data:{posts:[...]}}`, so it is close to
  `/api/blog/v2`, but its default path is still `/api/blog`.
- `AppController` always constructs `DemoExamRepository()`.
- `legacy8` modules use the recovered 8.2.2 endpoints and are the most
  accurate live API code in the repository.

This is deliberately documented in `VALIDATION.md` and
`NEW_VERSION_FEATURES.md`; do not silently claim full live parity.

### 5.5 Reuse the whole app

1. Copy `APP_FEATURES/new-app-full/` into a new Flutter project.
2. Run `flutter create . --project-name myschool_full --platforms=android` to
   generate platform folders.
3. Run `flutter pub get`.
4. Keep `DEMO=true` for a self-contained demo.
5. Replace the demo services with your backend or set `DEMO=false`.
6. Replace the sample question bank with your licensed content.

### 5.6 Reuse one feature

Each feature folder has models, a repository/service and screens. Example:

```dart
import 'features/exams/exam_repository.dart';

final repository = DemoExamRepository();
final subjects = await repository.subjects();
```

```dart
import 'data/news_repository.dart';

final news = NewsRepository(DemoNewsApi());
final items = await news.news();
```

For the exact import paths, use the file map above; the code is intentionally
plain Dart and does not rely on a service locator.

---

## 6. `legacy8` reusable feature modules

Location: `APP_FEATURES/new-app-full/lib/features/legacy8/`

Each module is self-contained: models, repository, screens and route names.
You can lift one file into another Flutter app without taking the whole shell.

| Feature | File | Main screen | Endpoints |
|---|---|---|---|
| News | `news_module.dart` | `NewsScreen` | `/api/blog/v2`, `/api/blog/v2/notifications` |
| Novels | `novels_module.dart` | `NovelsScreen` | `/api/classroom/novels`, `/api/classroom/novels/chapters` |
| JAMB brochure | `brochure_module.dart` | `BrochureScreen` | `/api/classroom/brochure` |
| Lesson notes | `notes_module.dart` | `NotesScreen` | `/api/classroom/subjects`, `/api/classroom/v2/topic` |
| Video lessons | `videos_module.dart` | `VideoLessonsScreen` | `/api/classroom/videos`, `/api/classroom/v2/topics-questions` |
| Store | `store_module.dart` | `StoreScreen` | `/api/shop/store-data`, `/api/shop/checkout`, `/api/materials` |
| Marketplace | `marketplace_module.dart` | `MarketplaceScreen` | `/api/marketplace`, `/api/marketplace/member/marketplace` |
| Connect | `connect_module.dart` | `ConnectScreen` | `/api/members/friends`, `/api/members/messages`, `/api/groups/member/groups` |
| Dashboard | `dashboard_module.dart` | `DashboardScreen` | `/api/app/home`, `/api/desktop-home-feeds` |

### 6.1 Shared router

```dart
import 'features/legacy8/index.dart';

Navigator.push(
  context,
  Legacy8Router.route(
    key: 'novels',
    api: api,
    demoMode: true,
  ),
);
```

Keys: `news`, `novels`, `brochure`, `notes`, `videos`, `store`, `marketplace`,
`connect`, `dashboard`.

> **Name collisions:** `legacy8/news_module.dart` defines `NewsScreen`,
> `NewsDetailScreen` and `NewsRepository`; the main app has classes with the
> same names in `lib/screens/` and `lib/data/`. Import one with a prefix or
> `show`/`hide` when both are in scope:
>
> ```dart
> import 'features/legacy8/news_module.dart' as legacy8;
> import 'data/news_repository.dart' show NewsRepository, DemoNewsApi;
> ```

Launcher:

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => Legacy8HubScreen(api: api, demoMode: true),
  ),
);
```

### 6.2 Module factory pattern

Every module exposes:

```dart
NewsModule.screen(api: api, demoMode: demo)
NovelsModule.screen(api: api, demoMode: demo)
BrochureModule.screen(api: api, demoMode: demo)
NotesModule.screen(api: api, demoMode: demo)
VideosModule.screen(api: api, demoMode: demo)
StoreModule.screen(api: api, demoMode: demo)
MarketplaceModule.screen(api: api, demoMode: demo)
ConnectModule.screen(api: api, demoMode: demo)
DashboardModule.screen(api: api, demoMode: demo)
```

### 6.3 Novels — the most complete content module

- `assets/novels/novels_combined.json` contains **90 titles** and **93 chapter
  revision summaries**.
- The API returns chapter summaries, not the full published novels.
- `NovelsRepository.chapters(novelId)` filters locally because the chapters
  endpoint returns every chapter and ignores `novel_id`.
- `NovelsModule.screen()` uses the bundled asset automatically in demo mode and
  falls back to three sample novels if the asset is missing.
- Refresh the asset with:

```bash
cd APP_FEATURES/new-app-full
python tools/fetch_novels.py --out novels_export
cp novels_export/novels_combined.json assets/novels/novels_combined.json
```

The exporter writes raw JSON, normalized JSON, Markdown, and cover images. It
uses only the Python standard library.

### 6.4 Wiring the modules into the main shell

The modules are not yet linked from `app.dart`/`HomeShell`. To add them:

1. Import `features/legacy8/index.dart` in `app.dart` or `home_screen.dart`.
2. Add a button/chip/tab that opens `Legacy8HubScreen` or a specific
   `Legacy8Router.route(...)`.
3. Pass the shared `ApiClient` and `AppConfig.demoMode`.

Example chip for `HomeScreen`:

```dart
ActionChip(
  avatar: const Icon(Icons.auto_stories, size: 18),
  label: const Text('8.2.2 modules'),
  onPressed: () => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => Legacy8HubScreen(
        api: ApiClient(),
        demoMode: AppConfig.demoMode,
      ),
    ),
  ),
),
```

---

## 7. UI kit

Location: `APP_FEATURES/new-app-ui-kit/`

The smaller reference kit is kept because it isolates the News & Updates,
notification centre and dashboard components. It is useful when you want the
visual language without the full app shell.

Key files:

| File | Purpose |
|---|---|
| `lib/design/app_theme.dart` | design tokens, light/dark themes |
| `lib/data/news_repository.dart` | news/events API + demo |
| `lib/models/news_item.dart` | tolerant feed model |
| `lib/screens/news_screen.dart` | All/News/Events feed |
| `lib/screens/news_detail_screen.dart` | WebView reader + share |
| `lib/screens/notifications_screen.dart` | notification centre |
| `lib/screens/updates_screen.dart` | updates feed |
| `lib/widgets/news_card.dart` | card anatomy |
| `lib/widgets/skeleton.dart` | shimmer placeholders |
| `lib/widgets/performance_chart_card.dart` | dashboard sparkline |
| `lib/widgets/stat_badge.dart` | score/JAMB badges |

Run it with:

```bash
cd APP_FEATURES/new-app-ui-kit
flutter create . --project-name myschool_ui_kit --platforms=android
flutter pub get
flutter run
```

---

## 8. Evidence, generated data and docs

### 8.1 Documents

| File | What it contains |
|---|---|
| `APP_FEATURES/FEATURES.md` | All 53 old-app features, original classes/methods, reusable class mapping, detailed notes |
| `APP_FEATURES/API_CONTRACT.md` | Old 4.0.2 and new 8.2.2 endpoints, parameters, response shapes, errors |
| `APP_FEATURES/REA_VERIFICATION.md` | Exact package/signature/component/plugin checks for both APKs, old `AppConstants`, signing/migration caveat |
| `APP_FEATURES/NEW_VERSION_FEATURES.md` | New-app feature inventory, implemented vs adapter-only, remaining parity work |
| `APP_FEATURES/NEW_APP_8.2.2_UPGRADES.md` | 14 upgrade groups, News & Updates deep dive, UI/UX inventory, evidence index |
| `APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md` | `package:my_school/` tree, routes, URLs, Bloc/Cubit/model names, novel API behaviour |
| `APP_FEATURES/new-app-full/README.md` | Flutter app overview, file map, build/run, adapter points |
| `APP_FEATURES/new-app-full/VALIDATION.md` | What was checked, counts, limitations |
| `APP_FEATURES/new-app-full/lib/features/legacy8/README.md` | Module-by-module reuse guide |
| `APP_FEATURES/new-app-full/docs/FCM_SETUP.md` | FCM wiring notes |
| `APP_FEATURES/EVIDENCE/README.md` | What evidence is local-only vs published |

### 8.2 Generated evidence

| File | What it contains |
|---|---|
| `APP_FEATURES/GENERATED/8.2.2-libapp-facts.json` | Machine-readable AOT facts |
| `APP_FEATURES/GENERATED/8.2.2-routes.txt` | Recovered go_router routes |
| `APP_FEATURES/GENERATED/8.2.2-urls.txt` | Recovered API URLs |
| `INDEX.txt` | Plain-text index of the extracted question/syllabus datasets and analysis outputs (the datasets themselves are local-only) |

These are evidence, not application code. Do not edit them unless you are
refreshing the evidence from a new APK.

### 8.3 Raw evidence (local only)

The following are deliberately excluded from the publish repo:

```text
APP_FEATURES/EVIDENCE/new_app_8.2.2/raw/
  classes.dex
  resources.arsc
  assets/
  NOTICES.txt
```

The local workspace also contains the question exports, image exports, AI
dumps and the SQLite bank. They are not part of the reusable code.

---

## 9. API contract summary

The full contract is in `APP_FEATURES/API_CONTRACT.md`. The most important
endpoints are:

### 9.1 Old 4.0.2 contract

| Area | Endpoint |
|---|---|
| Login | `GET /api/members/login/` |
| Register | `GET /api/members/register/` |
| Activation | `GET /api/app/validate_code` |
| Profile | `GET /api/members/profile/` |
| Edit profile | `POST /api/members/edit_profile` |
| News | `GET /api/blog?tag=latest_posts&limit=25` |
| Events | `GET /api/events?tag=events&limit=25` |
| PM unread | `GET /api/members/pm/notification_count/` |
| FAQ toggle | `GET /api/questions/change_notification_status` |
| Post result | `GET /api/classroom/exam_result` |
| Ranking | `GET /api/classroom/exam_ranking` |
| Order info | `GET /api/app/order_info` |
| Payment config | `GET /api/orders/payment_config` |
| Brochure | `GET /api/classroom/brochure` |

### 9.2 New 8.2.2/8.2.3 contract

| Area | Endpoint |
|---|---|
| Login | `POST /api/members/v2/login` |
| Google login | `POST /api/members/v2/login/google` |
| Register | `/api/members/v2/register` |
| Logout | `/api/members/v2/logout` |
| Profile | `/api/members/v2/profile` |
| Activation | `/api/app/v2/validate-code` |
| News | `/api/blog/v2` |
| News notifications | `/api/blog/v2/notifications` |
| News filters | `/api/blog/filter-formdata` |
| Ranking | `/api/classroom/v2/exam_ranking` |
| Post result | `/api/classroom/exam_result` |
| Novels | `/api/classroom/novels` |
| Novel chapters | `/api/classroom/novels/chapters` |
| Brochure | `/api/classroom/brochure` |
| Subjects | `/api/classroom/subjects` |
| Topic | `/api/classroom/v2/topic` |
| Topic questions | `/api/classroom/v2/topics-questions` |
| Videos | `/api/classroom/videos` |
| Video page data | `/api/classroom/topics/video_page_data` |
| Store data | `/api/shop/store-data` |
| Checkout | `/api/shop/checkout` |
| Materials | `/api/materials` |
| Marketplace | `/api/marketplace` |
| My marketplace | `/api/marketplace/member/marketplace` |
| Connect/compose | `/api/members/v2/compose` |
| Messages | `/api/members/messages` |
| Friends | `/api/members/friends` |
| Groups | `/api/groups`, `/api/groups/member/groups` |
| AI counsellor | `/api/ai/councellor` |
| AI support | `/api/ai/support` |

Exact query parameters and response shapes are in `API_CONTRACT.md` and
`NEW_APP_8.2.2_DART_AOT.md`.

### 9.3 Important behaviour notes

- `GET /api/classroom/novels/chapters` returns **all** chapters and ignores
  `novel_id`; filter locally.
- `/api/blog/v2` returns `data.posts`, not a bare list.
- `/api/members/v2/login` is **POST**, not GET.
- Most endpoints accept `device_type=mobile`; many also accept `source=mobile`.
- The old app's `ApiClient` wraps responses as `{status,message,data}`.

---

## 10. Feature coverage and known gaps

### 10.1 Coverage summary

| Area | Old app | New app | Notes |
|---|---|---|---|
| Auth/login/register/activation | ✅ complete | ⚠️ demo + old live endpoints | migrate to v2 POST |
| Dashboard | ✅ complete | ✅ reconstructed | demo data |
| Five simulators | ✅ exam engine | ✅ reconstructed | demo question bank |
| Exam result/review/ranking | ✅ complete | ✅ reconstructed | live result posting not wired |
| Study/past questions | ✅ complete | ⚠️ demo | licensed bank needed |
| Syllabus | ✅ complete | ✅ reconstructed | web/API adapter |
| Calculator | ✅ complete | ✅ reconstructed | pure Dart |
| News & Updates | ✅ complete | ✅ reconstructed | v2 parsing ready |
| Notifications | ✅ complete | ⚠️ demo + FCM adapter | credentials needed |
| Video lessons | — | ✅ reconstructed | licensed URLs needed |
| Documents | — | ✅ reconstructed | open-file adapter |
| Payments/store | ✅ complete | ⚠️ adapter | gateway credentials needed |
| Marketplace | — | ✅ reconstructed | demo create/edit |
| Connect/chat | ✅ PM | ⚠️ demo | live chat adapter |
| Leaderboard | ✅ complete | ✅ reconstructed | demo data |
| AI | — | ⚠️ adapter | backend needed |
| FAQ | ✅ complete | ✅ reconstructed | demo |
| Profile/settings | ✅ complete | ✅ reconstructed | live partial |
| Novels | — | ✅ complete API + asset | summaries only |
| JAMB brochure | ✅ complete | ✅ reconstructed | demo/live |
| Lesson notes | — | ✅ reconstructed | demo/live |
| Offline DB | ✅ complete | ❌ not wired | Drift/sqflite needed |
| FCM/OAuth/billing | — | ⚠️ adapter | credentials needed |

### 10.2 Known gaps (priority order)

1. **Wire `legacy8` into navigation.** The modules exist but are not linked
   from `app.dart`/`HomeShell`.
2. **Migrate live endpoints.** Add POST support and move auth/news/activation
   to `/api/members/v2/*`, `/api/blog/v2`, `/api/app/v2/validate-code`.
3. **Live exams.** Replace `DemoExamRepository` with a repository backed by the
   licensed bank or the recovered sync endpoints; add result posting.
4. **Offline cache.** Add Drift/sqflite for questions, news, novels and exam
   logs.
5. **Flutter validation.** Run
   `flutter create . --project-name myschool_full --platforms=android`,
   `flutter pub get`, `flutter analyze`, `flutter test`, and build an APK.
6. **Credentials.** FCM, Google/Apple OAuth, Play Billing, Google Pay,
   Flutterwave, Paystack, biometrics, AI, live chat.
7. **UI parity.** Screenshot comparison against the real 8.2.2 screens.
8. **Tests/CI.** Unit tests for scoring/auth/repositories, widget tests for
   critical screens, and a CI pipeline.
9. **Content licensing.** Question bank, images, videos and full novel text.

---

## 11. AI-agent playbook

### 11.1 Read order

1. `README.md` (this file)
2. `APP_FEATURES/FEATURES.md`
3. `APP_FEATURES/API_CONTRACT.md`
4. `APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md`
5. `APP_FEATURES/NEW_VERSION_FEATURES.md`
6. `APP_FEATURES/REA_VERIFICATION.md`
7. `APP_FEATURES/new-app-full/README.md`
8. `APP_FEATURES/new-app-full/VALIDATION.md`
9. `APP_FEATURES/new-app-full/lib/features/legacy8/README.md`

### 11.2 Search commands

```bash
# All endpoints in the repo
rg -n "/api/" APP_FEATURES

# Old app repositories
rg -n "class .*Repository" APP_FEATURES/reusable-app/app/src/main/java

# New app feature modules
rg -n "class .*Module|class .*Repository" APP_FEATURES/new-app-full/lib

# Legacy8 endpoints and routes
rg -n "Legacy8Endpoints|Legacy8Routes" APP_FEATURES/new-app-full/lib

# Demo/placeholder markers
rg -n "demo|placeholder|adapter|TODO|FIXME" APP_FEATURES/new-app-full/lib

# Novel data
rg -n "novels" APP_FEATURES/new-app-full/lib/features/legacy8
```

### 11.3 Common tasks

| Task | Where to edit |
|---|---|
| Add an old-app endpoint | `reusable-app/.../core/AppConfig.java`, then the repository |
| Add an old-app feature | new `feature/*.java` + `ui/*.java` + manifest entry |
| Add a new-app endpoint | `new-app-full/lib/core/app_config.dart` or `legacy8_core.dart` |
| Add a new-app feature | new folder under `lib/features/` with model/repository/screen |
| Add a legacy8 module | new `*_module.dart`, update `index.dart` + `legacy8_router.dart` |
| Refresh novels | `python tools/fetch_novels.py` |
| Update API docs | `APP_FEATURES/API_CONTRACT.md` |
| Update feature inventory | `APP_FEATURES/FEATURES.md` / `NEW_VERSION_FEATURES.md` |

### 11.4 Validation

```bash
# Python exporter
python -m py_compile APP_FEATURES/new-app-full/tools/fetch_novels.py

# JSON asset
python -c "import json; d=json.load(open('APP_FEATURES/new-app-full/assets/novels/novels_combined.json')); print(len(d), sum(len(x['chapters']) for x in d))"

# Flutter (when SDK is available)
cd APP_FEATURES/new-app-full
flutter pub get
flutter analyze
# flutter test   # add a test/ directory first; this repo has no tests yet

# Android (when SDK/assets are available)
cd APP_FEATURES/reusable-app
./gradlew assembleDebug
```

### 11.5 Do not do

- Do not commit APKs, AABs, SQLite files, question exports, images, raw APK
  extraction, AI dumps or secrets.
- Do not edit `APP_FEATURES/GENERATED/` or `APP_FEATURES/EVIDENCE/` unless you
  are intentionally refreshing evidence.
- Do not claim full live parity; the app still has demo/adapter gaps.
- Do not replace the old app's dependency-free stack with AndroidX/Room unless
  you are deliberately forking it.
- Do not remove the demo mode; it is the default for a reason.

### 11.6 Adding a feature — checklist

**Old app**

- [ ] Add model if needed (`model/`).
- [ ] Add repository (`feature/`), using `ApiClient` and `AppConfig`.
- [ ] Add activity/screen (`ui/`), programmatic UI only.
- [ ] Register the activity in `AndroidManifest.xml`.
- [ ] Add the endpoint to `API_CONTRACT.md`.
- [ ] Add the feature to `FEATURES.md`.

**New app**

- [ ] Add model/repository/screen under `lib/features/<name>/`.
- [ ] Add demo data + live API path.
- [ ] Add route/entry point.
- [ ] Export from `index.dart` if it is a legacy8 module.
- [ ] Document the endpoint in `API_CONTRACT.md`.
- [ ] Run analyzer/tests when SDK is available.

---

## 12. Security, licensing and content rules

- **No secrets.** The repo is private, but still never commit keys.
- **No proprietary content.** The question bank, images, videos and full novel
  text are not licensed for redistribution here.
- **Novels.** The bundled JSON contains public API metadata and revision
  summaries. It is not the full published novel text.
- **Trademarks.** MySchool names/logos belong to their owners; this is an
  independent reverse-engineering/reuse project.
- **Cleartext HTTP.** The old app used HTTP. New work should use HTTPS.
- **Payments.** Always verify payments server-side; never trust a client-only
  success callback.
- **AI.** Never put an AI provider key in the app; use your backend.

---

## 13. Glossary

| Term | Meaning |
|---|---|
| **AOT** | Ahead-of-time Dart snapshot (`libapp.so`); strings and structure are recoverable, source is not |
| **REA** | Reverse Engineering Agent toolchain used for APK/DEX/AOT inspection |
| **JADX** | DEX decompiler used through the REA headless provider |
| **legacy8** | The 9 reusable Flutter modules built from 8.2.2/8.2.3 evidence |
| **PM** | Private messaging |
| **CBT** | Computer-based test |
| **JAMB/WAEC/NECO** | Nigerian exam bodies |
| **Brochure** | Institution/course catalogue |
| **Demo mode** | `DEMO=true`; local sample data, no credentials |
| **Adapter point** | Code that expects a real provider/credential but does not fake it |

---

## 14. Complete file index

### 14.1 Root

| Path | Purpose |
|---|---|
| `README.md` | This guide |
| `INDEX.txt` | Plain-text index of the extracted datasets and analysis outputs (datasets are local-only) |
| `.gitignore` | Excludes APK/DB/images/raw/secrets |

### 14.2 Old app — `APP_FEATURES/reusable-app/`

| Path | Purpose |
|---|---|
| `build.gradle`, `settings.gradle`, `gradle.properties` | Gradle project |
| `app/build.gradle` | Android app module |
| `app/src/main/AndroidManifest.xml` | Activities/permissions |
| `app/src/main/res/values/strings.xml` | App strings |
| `app/src/main/java/com/myschool/reusable/App.java` | Sample Application |
| `core/AppConfig.java` | Endpoints/constants |
| `core/AppBootstrap.java` | Init session/DB/notifications |
| `core/ApiClient.java` | HTTP GET/POST/bitmap/async |
| `core/ApiResponse.java` | Response envelope |
| `core/DeviceId.java` | Device identity |
| `core/SessionManager.java` | User/session/settings |
| `core/Validation.java` | Input validation |
| `core/NotificationHelper.java` | Local notifications |
| `core/WebViewActivity.java` | In-app browser |
| `db/AppDatabase.java` | SQLite open/copy |
| `db/QuestionDao.java` | Question queries |
| `db/SubjectDao.java` | Subject queries |
| `model/User.java` | User model |
| `model/CustomSettings.java` | White-label settings |
| `model/Subject.java` | Subject |
| `model/Question.java` | Question |
| `model/ExamSubject.java` | Exam subject |
| `model/ExamQuestion.java` | Exam question |
| `model/ExamContext.java` | Exam context |
| `model/ExamResult.java` | Result |
| `model/NewsItem.java` | News |
| `model/EventItem.java` | Event |
| `model/InboxMessage.java` | PM |
| `model/OrderInfo.java` | Order |
| `feature/AuthRepository.java` | Auth |
| `feature/ActivationRepository.java` | Activation |
| `feature/ProfileRepository.java` | Profile |
| `feature/QuestionSyncRepository.java` | Sync |
| `feature/ExamRepository.java` | Exam data |
| `feature/ExamEngine.java` | Scoring/timer |
| `feature/StudyRepository.java` | Study |
| `feature/SyllabusRepository.java` | Syllabus |
| `feature/NewsRepository.java` | News/events |
| `feature/NotificationRepository.java` | Notifications |
| `feature/MessageRepository.java` | PM |
| `feature/PaymentRepository.java` | Payments |
| `feature/FaqRepository.java` | FAQ |
| `feature/RankingRepository.java` | Ranking |
| `feature/BrochureRepository.java` | Brochure |
| `feature/ContactRepository.java` | Contact |
| `feature/ServicesRepository.java` | Services |
| `feature/SettingsRepository.java` | Settings/update |
| `feature/ImageRepository.java` | Images |
| `feature/CalculatorEngine.java` | Calculator |
| `ui/LoginActivity.java` | Login |
| `ui/RegisterActivity.java` | Register |
| `ui/DashboardActivity.java` | Dashboard |
| `ui/ExamSetupActivity.java` | Exam setup |
| `ui/CustomExamActivity.java` | Custom exam |
| `ui/ExamActivity.java` | Exam runner |
| `ui/ResultActivity.java` | Result |
| `ui/ReviewActivity.java` | Review |
| `ui/StudyActivity.java` | Study |
| `ui/NewsActivity.java` | News |
| `ui/InboxActivity.java` | PM |
| `ui/RankingActivity.java` | Ranking |
| `ui/SyllabusActivity.java` | Syllabus |
| `ui/FaqActivity.java` | FAQ |
| `ui/BrochureActivity.java` | Brochure |
| `ui/PaymentActivity.java` | Payment |
| `ui/ServicesActivity.java` | Services |
| `ui/ContactActivity.java` | Contact |
| `ui/SettingsActivity.java` | Settings |
| `ui/ProfileActivity.java` | Profile |
| `ui/CalculatorActivity.java` | Calculator |
| `ui/ExamSession.java` | Exam hand-off |
| `ui/Ui.java` | UI helpers |

### 14.3 New app — `APP_FEATURES/new-app-full/`

| Path | Purpose |
|---|---|
| `pubspec.yaml` | Flutter deps + novel asset |
| `README.md` | App overview |
| `VALIDATION.md` | Validation status |
| `docs/FCM_SETUP.md` | FCM wiring |
| `lib/main.dart` | Entry |
| `lib/app.dart` | MaterialApp + HomeShell |
| `lib/core/app_config.dart` | Demo flag/endpoints/flags |
| `lib/core/app_controller.dart` | Session/services |
| `lib/core/api_client.dart` | HTTP client |
| `lib/core/session.dart` | Preferences/session |
| `lib/data/news_repository.dart` | News API/demo/cache |
| `lib/design/app_theme.dart` | Design tokens/themes |
| `lib/features/ai/ai_screen.dart` | AI UI |
| `lib/features/ai/ai_service.dart` | AI adapter |
| `lib/features/auth/auth_models.dart` | User models |
| `lib/features/auth/auth_screen.dart` | Auth UI |
| `lib/features/auth/auth_service.dart` | Demo/live auth |
| `lib/features/exams/exam_engine.dart` | Scoring/timer |
| `lib/features/exams/exam_models.dart` | Exam models |
| `lib/features/exams/exam_repository.dart` | Demo bank |
| `lib/features/exams/exam_screen.dart` | Exam runner |
| `lib/features/exams/result_screen.dart` | Result |
| `lib/features/exams/simulator_hub_screen.dart` | Five simulators |
| `lib/features/faq/faq_screen.dart` | FAQ |
| `lib/features/home/home_screen.dart` | Dashboard |
| `lib/features/info/info_screens.dart` | Brochure/contact/services |
| `lib/features/legacy8/*.dart` | 9 reusable modules (see §6) |
| `lib/features/media/documents_screen.dart` | Documents |
| `lib/features/media/video_lessons_screen.dart` | Video lessons |
| `lib/features/payments/payment_screen.dart` | Payments |
| `lib/features/profile/edit_profile_screen.dart` | Edit profile |
| `lib/features/profile/profile_screen.dart` | Profile |
| `lib/features/social/chat_screen.dart` | Chat |
| `lib/features/social/leaderboard_screen.dart` | Leaderboard |
| `lib/features/social/social_hub_screen.dart` | Social hub |
| `lib/features/social/social_models.dart` | Social models |
| `lib/features/study/calculator_screen.dart` | Calculator |
| `lib/features/study/study_screen.dart` | Study |
| `lib/features/study/syllabus_screen.dart` | Syllabus |
| `lib/models/news_item.dart` | Feed model |
| `lib/notifications/notification_center.dart` | Notifications |
| `lib/screens/news_screen.dart` | News feed |
| `lib/screens/news_detail_screen.dart` | Article reader |
| `lib/screens/notifications_screen.dart` | Notification centre |
| `lib/screens/updates_screen.dart` | Updates feed |
| `lib/utils/relative_time.dart` | Time formatting |
| `lib/widgets/app_card.dart` | Card |
| `lib/widgets/empty_state.dart` | Empty state |
| `lib/widgets/leaderboard_button.dart` | Leaderboard CTA |
| `lib/widgets/news_card.dart` | News card |
| `lib/widgets/notification_badge.dart` | Badge |
| `lib/widgets/performance_chart_card.dart` | Chart card |
| `lib/widgets/section_header.dart` | Section header |
| `lib/widgets/section_tile.dart` | Tile |
| `lib/widgets/simulator_tile.dart` | Simulator tile |
| `lib/widgets/skeleton.dart` | Skeletons |
| `lib/widgets/stat_badge.dart` | Stat badges |
| `assets/novels/novels_combined.json` | 90 novels + 93 summaries |
| `tools/fetch_novels.py` | Novel exporter |

### 14.4 UI kit — `APP_FEATURES/new-app-ui-kit/`

| Path | Purpose |
|---|---|
| `pubspec.yaml` | Flutter deps |
| `README.md` | UI kit overview |
| `VALIDATION.md` | Validation |
| `docs/FCM_SETUP.md` | FCM notes |
| `lib/main.dart` | Entry |
| `lib/design/app_theme.dart` | Tokens/themes |
| `lib/data/news_repository.dart` | News API/demo |
| `lib/models/news_item.dart` | Feed model |
| `lib/notifications/notification_center.dart` | Notifications |
| `lib/screens/home_screen.dart` | Dashboard |
| `lib/screens/news_screen.dart` | News |
| `lib/screens/news_detail_screen.dart` | Reader |
| `lib/screens/notifications_screen.dart` | Notifications |
| `lib/screens/updates_screen.dart` | Updates |
| `lib/utils/relative_time.dart` | Time |
| `lib/widgets/*.dart` | Cards, badges, skeletons |

### 14.5 Docs and evidence

| Path | Purpose |
|---|---|
| `APP_FEATURES/FEATURES.md` | 53 old features |
| `APP_FEATURES/API_CONTRACT.md` | API contract |
| `APP_FEATURES/REA_VERIFICATION.md` | APK verification |
| `APP_FEATURES/NEW_VERSION_FEATURES.md` | New feature inventory |
| `APP_FEATURES/NEW_APP_8.2.2_UPGRADES.md` | Upgrade/UI report |
| `APP_FEATURES/NEW_APP_8.2.2_DART_AOT.md` | AOT evidence |
| `APP_FEATURES/EVIDENCE/README.md` | Evidence policy |
| `APP_FEATURES/GENERATED/8.2.2-libapp-facts.json` | AOT facts |
| `APP_FEATURES/GENERATED/8.2.2-routes.txt` | Routes |
| `APP_FEATURES/GENERATED/8.2.2-urls.txt` | URLs |
| `INDEX.txt` | Extracted-dataset + analysis index |

---

## 15. One-paragraph handoff

If you are picking this up cold: the old app is fully implemented as a
dependency-free Java library in `APP_FEATURES/reusable-app/`; the new app is a
Flutter reconstruction in `APP_FEATURES/new-app-full/` with nine reusable
`legacy8` modules and a bundled novel catalogue. Demo mode works without
credentials. The main remaining work is to wire `legacy8` into the shell,
migrate the main app's live calls to the 8.2.2 v2 endpoints (including POST
login), implement a live exam repository/offline cache, run Flutter
analyze/tests/builds, and add real credentials for FCM/OAuth/billing/payments/
AI/chat. Read `APP_FEATURES/NEW_VERSION_FEATURES.md` for the exact gap list.
