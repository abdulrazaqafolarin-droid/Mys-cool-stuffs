# MySchool Reusable Android Library

> Full repository guide: [`../../README.md`](../../README.md)

Dependency-free Java implementation of every feature recovered from
`MySchool  '19 PRO.apk` (`com.myschool.cbt`, version 4.0.2 / 19).

- Android SDK + `org.json` + SQLite only — no Retrofit, Gson, AndroidX, Room or Firebase.
- Drop the `com/myschool/reusable` package into any Android app, or build this folder as a sample app.
- The shipped question bank (45,938 questions, 15 subjects, 9 faculties, 862 courses) and all 2,709 question images are bundled under `app/src/main/assets/`.
- Feature-by-feature evidence and decompiled sources: [`../FEATURES.md`](../FEATURES.md), [`../API_CONTRACT.md`](../API_CONTRACT.md), [`../REA_VERIFICATION.md`](../REA_VERIFICATION.md), [`../EVIDENCE/`](../EVIDENCE/).

> The supplied source APK is v1-only and re-signed with the Android debug key
> (`BUILD_TYPE=release`, `DEBUG=false`). It is not the Play-signed artifact and
> cannot be updated in place to the v2/v3 8.2.2 build. See
> [`../REA_VERIFICATION.md`](../REA_VERIFICATION.md) §3.2.

---

## 1. Quick start

### 1.1 Build the sample app

```bash
cd APP_FEATURES/reusable-app
# Open in Android Studio, or:
gradle wrapper --gradle-version 8.7
./gradlew assembleDebug
```

Requirements: JDK 17+, Android SDK 34. `minSdk 21`, `targetSdk 34`.

### 1.2 Initialise once

```java
public class App extends Application {
    @Override public void onCreate() {
        super.onCreate();
        AppBootstrap.init(this); // session + SQLite copy + notification channels
    }
}
```

`AppBootstrap.init()` calls `SessionManager.init()`, opens/copies
`assets/Myschool_question_db_2.db`, and creates the notification channels.
It is safe to call more than once.

### 1.3 Point at your backend

All URLs live in `core/AppConfig.java`:

```java
public static final String BASE_URL = "http://myschool.ng/";
```

Change `BASE_URL` (and `API_BASE` if your API is elsewhere). Every repository
builds its URLs from these constants. The original API is HTTP, so the sample
manifest sets `android:usesCleartextTraffic="true"`; remove it if you move to HTTPS.

### 1.4 Manifest

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

<application android:name=".App" ...>
    <activity android:name="com.myschool.reusable.ui.LoginActivity" android:exported="true">
        <intent-filter>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LAUNCHER" />
        </intent-filter>
    </activity>
    <!-- Register the other ui.* activities and core.WebViewActivity. -->
</application>
```

The full working manifest is at `app/src/main/AndroidManifest.xml`.

---

## 2. What is included

```
com/myschool/reusable/
├── App.java                     sample Application
├── core/
│   ├── AppConfig.java           every recovered endpoint + constants
│   ├── AppBootstrap.java        one-call initialisation
│   ├── ApiClient.java           GET/POST/bitmap + async helper
│   ├── ApiResponse.java         {status,message,data} envelope
│   ├── DeviceId.java            SHA-1 device identity
│   ├── SessionManager.java      current user, activation, logout, custom settings
│   ├── Validation.java          e-mail/username/password/phone/code rules
│   ├── NotificationHelper.java  local news/message/general notifications
│   └── WebViewActivity.java     in-app browser + view_source=mobile
├── db/
│   ├── AppDatabase.java         copies/opens the bundled 45k-question SQLite DB
│   ├── QuestionDao.java         exam, study, search, sync queries
│   └── SubjectDao.java          question_categories
├── model/
│   ├── User, CustomSettings, Subject, Question
│   ├── ExamSubject, ExamQuestion, ExamContext, ExamResult
│   ├── NewsItem, EventItem, InboxMessage, OrderInfo
├── feature/
│   ├── AuthRepository.java          login / register / logout / activation code
│   ├── ActivationRepository.java    activation facade
│   ├── ProfileRepository.java       profile read/update
│   ├── QuestionSyncRepository.java  deleted → new → updated → refs sync
│   ├── ExamRepository.java          load questions + post result
│   ├── ExamEngine.java              timer, navigation, scoring
│   ├── StudyRepository.java         study filters, paging, search, explanations
│   ├── SyllabusRepository.java      JAMB/WAEC syllabus URLs
│   ├── NewsRepository.java          news + events + cache + local notification
│   ├── NotificationRepository.java  unread badge, FAQ toggle, message notification
│   ├── MessageRepository.java       inbox/thread/reply/compose/sent/delete/status
│   ├── PaymentRepository.java       order info + payment config/checkout
│   ├── FaqRepository.java           categories/questions/ask/edit/delete/toggle
│   ├── RankingRepository.java       challenge/daily/weekly ranking
│   ├── BrochureRepository.java      faculties/courses (offline + API)
│   ├── ContactRepository.java       dial/e-mail/website
│   ├── ServicesRepository.java      agent/reseller links
│   ├── SettingsRepository.java      version/update/sync date/custom settings
│   ├── ImageRepository.java         question images + bitmap cache
│   └── CalculatorEngine.java        + − × ÷, sqrt, expression parser
└── ui/
    ├── LoginActivity, RegisterActivity, DashboardActivity
    ├── ExamSetupActivity, CustomExamActivity, ExamActivity, ResultActivity, ReviewActivity
    ├── StudyActivity, NewsActivity, InboxActivity
    ├── RankingActivity, SyllabusActivity, FaqActivity, BrochureActivity
    ├── PaymentActivity, ServicesActivity, ContactActivity
    ├── SettingsActivity, ProfileActivity, CalculatorActivity
    ├── ExamSession.java             in-process exam hand-off
    └── Ui.java                      small programmatic-UI helpers
```

---

## 3. Feature map

| # | Feature | Reusable class |
|---|---------|----------------|
| 1 | Splash / bootstrap / white-label settings | `core/AppBootstrap`, `feature/SettingsRepository` |
| 2 | Device identity | `core/DeviceId` |
| 3 | Login | `feature/AuthRepository.login` |
| 4 | Registration | `feature/AuthRepository.register` |
| 5 | Forgot password | `feature/AuthRepository.forgotPasswordUrl` |
| 6 | Logout | `core/SessionManager.logout` |
| 7 | Activation code | `feature/ActivationRepository`, `AuthRepository.validateActivationCode` |
| 8 | Session / current user | `core/SessionManager` |
| 9 | Navigation shell / dashboard | `ui/DashboardActivity` |
| 10 | Exam entry | `ui/ExamSetupActivity` |
| 11 | Four-subject selection | `ui/ExamSetupActivity`, `model/ExamContext` |
| 12 | JAMB exam context | `model/ExamContext.jamb/exam/practice` |
| 13 | Offline question loading | `feature/ExamRepository.loadQuestions` |
| 14 | Exam runner | `feature/ExamEngine`, `ui/ExamActivity` |
| 15 | Exam instructions / submit | `ui/ExamActivity` |
| 16 | Result and JAMB scoring | `feature/ExamEngine.score/toResult`, `ui/ResultActivity` |
| 17 | Post result | `feature/ExamRepository.postResult` |
| 18 | Exam ranking | `feature/RankingRepository`, `ui/RankingActivity` |
| 19 | Answer explanations | `feature/StudyRepository.explanation`, `ui/ReviewActivity` |
| 20 | Custom / free exam | `ExamContext.custom`, `ExamRepository.customExam`, `ui/CustomExamActivity` |
| 21 | Study past questions | `feature/StudyRepository`, `ui/StudyActivity` |
| 22 | Question search | `StudyRepository.search` |
| 23 | Syllabus | `feature/SyllabusRepository`, `ui/SyllabusActivity` |
| 24 | News feed | `feature/NewsRepository.fetchNews`, `ui/NewsActivity` |
| 25 | News detail | `core/WebViewActivity` |
| 26 | Events | `feature/NewsRepository.fetchEvents` |
| 27 | PM unread badge | `feature/NotificationRepository.unreadCount` |
| 28 | FAQ answer alerts | `NotificationRepository.setFaqNotification` |
| 29 | Local news/message alerts | `core/NotificationHelper`, `NewsRepository.notifyNews` |
| 30 | Inbox | `feature/MessageRepository.inbox`, `ui/InboxActivity` |
| 31 | Thread and reply | `MessageRepository.inboxThread/reply` |
| 32 | Compose | `MessageRepository.compose` |
| 33 | Sent items | `MessageRepository.sent/sentThread` |
| 34 | Delete / status | `MessageRepository.deleteInbox/deleteSent/changeStatus` |
| 35 | FAQ browse | `feature/FaqRepository`, `ui/FaqActivity` |
| 36 | FAQ ask/edit/delete | `FaqRepository.ask/edit/delete` |
| 37 | My questions | `FaqRepository.userQuestions` |
| 38 | Profile view | `feature/ProfileRepository.loadProfile` |
| 39 | Profile edit + avatar | `ProfileRepository.updateProfile` (`image` base64) |
| 40 | Order / activation store | `feature/PaymentRepository.orderInfo` |
| 41 | Payment options / checkout | `PaymentRepository.paymentConfig`, `ui/PaymentActivity` |
| 42 | Brochure | `feature/BrochureRepository`, `ui/BrochureActivity` |
| 43 | Contact | `feature/ContactRepository`, `ui/ContactActivity` |
| 44 | Services / agent links | `feature/ServicesRepository`, `ui/ServicesActivity` |
| 45 | Question-bank sync | `feature/QuestionSyncRepository` |
| 46 | App update check | `feature/SettingsRepository.checkForUpdate` |
| 47 | Question images | `feature/ImageRepository` |
| 48 | Offline SQLite bank | `db/AppDatabase`, `QuestionDao`, `SubjectDao` |
| 49 | Calculator | `feature/CalculatorEngine`, `ui/CalculatorActivity` |
| 50 | White-label settings | `core/AppConfig`, `SessionManager.getCustomSettings` |
| 51 | Generic web viewer | `core/WebViewActivity` |
| 52 | Error / offline handling | `core/ApiClient`, `core/ApiResponse` |
| 53 | Remote data cache | `NewsRepository` prefs/memory cache, `RankingRepository` paging |

---

## 4. Usage recipes

> **Threading:** every synchronous repository method performs network or disk I/O.
> Call them from a worker thread. `ApiClient.runAsync(Callable, Callback)` delivers
> the result on the main thread.

### 4.1 Login and activation

```java
SessionManager.init(context);
AuthRepository auth = new AuthRepository(context);

ApiClient.runAsync(() -> auth.login(username, password), new ApiClient.Callback<ApiResponse>() {
    @Override public void onSuccess(ApiResponse r) {
        if (r.ok) startActivity(new Intent(this, DashboardActivity.class));
        else toast(r.message);
    }
    @Override public void onError(Exception e) { toast(e.getMessage()); }
});
```

Activation:

```java
ApiResponse r = new ActivationRepository(context).activate(code);
boolean activated = SessionManager.get().isAccountActivated();
```

### 4.2 Sync the question bank

```java
QuestionSyncRepository.SyncResult result = new QuestionSyncRepository(context).sync();
// result.ok, result.added, result.updated, result.deleted, result.references
```

Order is exactly the APK's: deleted → new → updated → references, paged at 500.
`/count` endpoints return a bare integer; the repository handles that separately.

### 4.3 Start a practice or full exam

```java
List<Subject> subjects = new ExamRepository(context).subjects(); // pick exactly 4
ExamContext ctx = ExamContext.practice(subjects);   // 20 English / 10 others / 35 min
// or ExamContext.exam(subjects);                   // 60 English / 40 others / 2 h
ctx.setExamType(null);                              // null = all bodies, or "jamb"

List<ExamQuestion> questions = new ExamRepository(context).loadQuestions(ctx);
ctx.questions = questions;

ExamEngine engine = new ExamEngine(ctx);
engine.select(2);                 // answer index 0..4 for the current question
engine.next();                    // previous(), goTo(n)
long left = engine.remainingMs();
ExamEngine.Score score = engine.score(); // correct/wrong/skipped/jambScore/percentage
ExamResult payload = engine.toResult();
new ExamRepository(context).postResult(payload);
```

`ExamEngine` is pure logic; `ui/ExamActivity` shows one way to render it.

Custom/free exam (any subjects, questions per subject, duration and exam body):

```java
ExamContext custom = ExamContext.custom(
        subjects, 10, 45 * 60_000L, "jamb"); // 10 questions each, 45 minutes
List<ExamQuestion> questions = new ExamRepository(context).loadQuestions(custom);
custom.questions = questions;
```

`ui/CustomExamActivity` is the working screen for this mode.

### 4.4 Study past questions

```java
StudyRepository study = new StudyRepository(context);
Subject maths = study.subjects().get(0);
List<Question> page = study.page(maths, "jamb", "2019", 1); // 5 per page
int pages = study.totalPages(maths, "jamb", "2019");
List<String> years = study.years(maths, "jamb");
List<Question> found = study.search("quadratic", 20);
String explanation = study.explanation(page.get(0));
```

### 4.5 News, events and notifications

```java
NewsRepository news = new NewsRepository(context);
List<NewsItem> items = news.fetchNews(25);       // GET /api/blog?tag=latest_posts
List<EventItem> events = news.fetchEvents(25);   // GET /api/events?tag=events
news.openNews(activity, items.get(0));           // WebView + view_source=mobile

// The APK has no FCM/push service. These are local notifications.
// On Android 13+ the host app must request POST_NOTIFICATIONS at runtime:
NotificationHelper.requestPermission(activity);
news.notifyNews(items.get(0));

NotificationRepository notifications = new NotificationRepository(context);
int unread = notifications.unreadCount();        // PM badge
notifications.setFaqNotification(questionId, true);
notifications.notifyMessage(message, openIntent);
```

To add real push later, keep the same `NotificationHelper.show(...)` call from your
FCM service.

### 4.6 Private messaging

```java
MessageRepository pm = new MessageRepository(context);
List<InboxMessage> inbox = pm.inbox(50, 0, null);
List<InboxMessage> thread = pm.inboxThread(inbox.get(0).id);
pm.reply(inbox.get(0).id, "Thanks!");
pm.compose("username", "Subject", "Message");
List<InboxMessage> sent = pm.sent(50, 0);
Map<String, String> contacts = pm.contacts(); // username -> display name
pm.deleteInbox(id);
pm.changeStatus(id, "read");
```

### 4.7 FAQ / Q&A

```java
FaqRepository faq = new FaqRepository(context);
List<JSONObject> categories = faq.categories();
List<JSONObject> items = faq.categoryItems(categoryId);
JSONObject question = faq.question(questionId);
faq.ask(categoryId, "Why...?");
faq.edit(questionId, "Updated question");
faq.delete(questionId);
faq.setNotification(questionId, true);
List<JSONObject> mine = faq.userQuestions();
```

### 4.8 Payment / activation store

```java
PaymentRepository pay = new PaymentRepository(context);
OrderInfo order = pay.orderInfo();          // order_code, amount, status
PaymentRepository.PaymentConfig cfg = pay.paymentConfig(PaymentRepository.PAYSTACK);
String url = cfg.checkoutUrl();             // payment_url + config query

Intent i = new Intent(activity, WebViewActivity.class);
i.putExtra(WebViewActivity.EXTRA_URL, url);
i.putExtra(WebViewActivity.EXTRA_PAYMENT, true); // do not append view_source
activity.startActivity(i);
```

### 4.9 Ranking, brochure, services, contact

```java
RankingRepository.RankingPage daily =
        new RankingRepository(context).fetch(RankingRepository.DAILY, 50, 0);
// daily.rows, daily.user, daily.hasMore

BrochureRepository brochure = new BrochureRepository(context);
List<JSONObject> faculties = brochure.facultiesFromDb(); // 9
List<JSONObject> courses = brochure.coursesForFaculty(facultyId); // 862 total

ServicesRepository services = new ServicesRepository();
services.open(activity, services.services().get(0));

ContactRepository contact = new ContactRepository(context);
contact.dial(activity, contact.phones().get(0));
contact.sendEmail(activity, contact.emails().get(0));
```

### 4.10 Images and calculator

```java
ImageRepository images = new ImageRepository(context);
Bitmap q = images.questionImage(question);   // assets/exam_images/question/<name>.png
Bitmap a = images.answerImage(question);     // assets/exam_images/answer/<name>.png
Bitmap remote = images.download(url);
images.saveCached(remote, "cached.png");

double v = CalculatorEngine.apply(CalculatorEngine.Op.MULTIPLY, 6, 7); // 42
double s = CalculatorEngine.sqrt(81);                                 // 9
double e = CalculatorEngine.evaluate("(2+3)*4 - sqrt(16)");            // 16
```

---

## 5. Recovered behaviour notes

- **Exam mode:** 60 English + 40 per other subject, 2 hours.
  **Practice:** 20 English + 10 per other subject, 35 minutes. Exactly 4 subjects.
- **Question selection:** `ref_id IS NULL OR ref_id = 0`. Activated users get random
  order and an optional `exam_body` filter; non-activated users get only
  `exam_body = 'jamb'`, loaded by id then shuffled.
- **Scoring:** `round(correct / total * 400)`, percentage `jambScore / 400 * 100`.
  `is_full_exam` is `totalQuestions > 50`.
- **Ranking `view_option`:** recovered enum values are `challenge`, `daily`, `weekly`
  (`AppEnums$ViewOptions`).
- **News detail:** `view_source=mobile` is appended with `?` or `&`.
- **No push service:** the APK declares no FCM/GCM permission, service or receiver.
  The only notification features are the PM unread badge, the FAQ e-mail toggle and
  the update dialog. `NotificationHelper` adds local news/message notifications for
  apps that want them.
- **HTTP:** the original API is cleartext HTTP. The sample manifest enables cleartext;
  production apps should use HTTPS and remove that flag.

---

## 6. Evidence

- `../FEATURES.md` — 53-feature catalogue with original classes/methods.
- `../API_CONTRACT.md` — endpoints, parameters, response shapes.
- `../REA_VERIFICATION.md` — exact manifest, signature, class counts and
  `AppConstants` endpoint extraction.
- `../EVIDENCE/decompiled/` — 139 REA/JADX class/method sources.
- `../EVIDENCE/inventory/CLASS_METHOD_INDEX.txt` — class/field/method index.
- `../EVIDENCE/inventory/DB_SCHEMA.txt` — exact SQLite schema and row counts.

Recovered with REA 6.10.1 + JADX headless provider 0.7.1 from the shipped APK.
