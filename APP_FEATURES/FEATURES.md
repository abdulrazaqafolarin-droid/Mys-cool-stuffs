# MySchool Android App — Complete Feature Catalogue

**Target:** `MySchool  '19 PRO.apk`
**Package:** `com.myschool.cbt`
**Version:** 4.0.2 (versionCode 19)
**minSdk:** 11 · **targetSdk:** 26
**SHA-256:** `d4b0aafd5d52da4207d332e8aa4a8a21326279e479d8b00132b26315a1b80d52`
**Recovered with:** REA 6.10.1 + JADX headless provider 0.7.1
**Verified size:** 2,136 classes · 4,022 resources · 30 activities (0 services/receivers/providers)
**Signing:** v1-only, standard Android debug certificate; `BUILD_TYPE=release`, `DEBUG=false`.
**Evidence:** 139 decompiled class/method sources in `EVIDENCE/decompiled/`, class/method index in `EVIDENCE/inventory/CLASS_METHOD_INDEX.txt`; exact JADX verification in `REA_VERIFICATION.md`.

> The supplied old APK is a release build re-signed with the Android debug key, not the
> Play-signed artifact. It shares `com.myschool.cbt` with 8.2.2 but not the signer, so a
> device with this exact build cannot update in place; uninstall first. See
> `REA_VERIFICATION.md` §3.2.

Every feature below is implemented in `reusable-app/` as dependency-free Java (Android SDK + `org.json` + SQLite only), so it can be dropped into another Android app.

---

## 1. Feature map (at a glance)

| # | Feature | Original classes / methods | Reusable implementation |
|---|---------|----------------------------|--------------------------|
| 1 | Splash & app bootstrap | `SplashScreenActivity`, `CustomApplication.onCreate`, `AppSettingsService.initialize`, `CustomSettingsService.initialize` | `core/AppBootstrap.java`, `feature/SettingsRepository.java` |
| 2 | Device identity | `DeviceID.getID`, `generateID`, `getHash` | `core/DeviceId.java` |
| 3 | Login | `LoginActivity.authenticate`, `UserLoginTask.doInBackground` / `onPostExecute`, `UserFunctions.loginUser` | `feature/AuthRepository.java` |
| 4 | Registration | `RegisterActivity.registerUser`, `UserRegisterTask`, `UserFunctions.register` | `feature/AuthRepository.java` |
| 5 | Forgot password | `LoginActivity.forgotPassword` (opens web page) | `feature/AuthRepository.java` |
| 6 | Logout | `CurrentUserService.logout`, `UserFunctions.logout` | `core/SessionManager.java` |
| 7 | Account activation | `ActivationCodeActivity`, `ValidateCodeTask`, `UserFunctions.processValidation`, `CurrentUserService.activateAccount` | `feature/ActivationRepository.java` |
| 8 | Session / current user | `CurrentUserService` (`isLoggedIn`, `getUserID`, `getFirstName`, `isAccountActivated`, `checkLogin`) | `core/SessionManager.java` |
| 9 | Navigation shell / dashboard | `BaseActivity`, `HomeActivity`, `DashboardActivity`, `WelcomeActivity` | `ui/DashboardActivity.java` |
| 10 | Exam module entry | `ExamIndexActivity`, `BaseActivity.startUpExamModule` | `ui/ExamSetupActivity.java` |
| 11 | Subject selection (4 subjects) | `SelectSubjectActivity.gotoExamDetails`, `examMode`, `PracticeMode` | `feature/ExamRepository.java`, `ui/ExamSetupActivity.java` |
| 12 | JAMB exam context | `JambExamContext`, `ExamContext`, `ExamSubjectModel` | `model/ExamContext.java` |
| 13 | Offline question loading | `LoadQuestionTask.doInBackground` | `feature/ExamRepository.java` |
| 14 | Exam runner (timer, navigation, answer sheet) | `ExamActivity` (`loadQuestion`, `createAnswerOptions`, `updateUserAnswer`, `nextQuestion`, `previousQuestion`, `jumpQuestion`, `showSubmitPage`) | `feature/ExamEngine.java`, `ui/ExamActivity.java` |
| 15 | Exam instructions | `ExamDetailsActivity`, `ExamSubmitFragment` | `ui/ExamActivity.java` |
| 16 | Result & JAMB scoring | `ResultFragment.computeResult` / `onCreateView`, `ExamResultActivity` | `feature/ExamEngine.java`, `model/ExamResult.java`, `ui/ResultActivity.java` |
| 17 | Post result to server | `PostExamResultTask.doInBackground` | `feature/ExamRepository.java` |
| 18 | Exam ranking | `ExamRankingActivity`, `ExamRankingFragment`, `ExamRankingTask`, `UserFunctions.getExamRanking(4 args)` | `feature/RankingRepository.java`, `ui/RankingActivity.java` |
| 19 | Answer explanations | `ExamExplanationFragment`, `ViewExplanationDialog` | `feature/StudyRepository.java` |
| 20 | Custom / free exam | `CustomExamActivity`, `CustomExamConfigFragment`, `CustomExamSubjectSelectFragment`, `FreeTestContext` | `model/ExamContext.java`, `feature/ExamRepository.java`, `ui/CustomExamActivity.java` |
| 21 | Study past questions | `StudyPastQuestionActivity`, `StudyQuestionFragment`, `PastQuestionSelectSubjectFragment`, `QuestionQueryFragment` | `feature/StudyRepository.java`, `ui/StudyActivity.java` |
| 22 | Question search | `SearchQuestionFragment`, `QuestionQueryFragment` | `feature/StudyRepository.java` |
| 23 | Syllabus | `SyllabusActivity`, `SyllabusFragment`, `ViewWebContentFragment` | `feature/SyllabusRepository.java`, `ui/SyllabusActivity.java` |
| 24 | News feed | `NewsActivity`, `NewsTask`, `NewsFunctions.latestPosts`, `NewsAdapter`, `UtilityHelper.processNewsData` | `feature/NewsRepository.java`, `ui/NewsActivity.java` |
| 25 | News detail | `ViewNewsActivity` (WebView + `view_source=mobile`) | `core/WebViewActivity.java` |
| 26 | Events | `EventActivity`, `EventTask`, `EventsAdapter` | `feature/NewsRepository.java`, `ui/NewsActivity.java` |
| 27 | Notifications — PM unread badge | `BaseActivity.getInboxNotificationCount`, `updateInboxCounter` | `feature/NotificationRepository.java`, `ui/DashboardActivity.java` |
| 28 | Notifications — FAQ answer alerts | `FaqActivity.changeNotificationStatus` | `feature/NotificationRepository.java`, `ui/FaqActivity.java` |
| 29 | Notifications — local news/message alerts | (added; original app polls / shows badge, no FCM permission) | `core/NotificationHelper.java`, `ui/NewsActivity.java`, `ui/InboxActivity.java` |
| 30 | Private messaging — inbox | `InboxFragment.fetch`, `InboxActivity`, `PM_INBOX_API_URL` | `feature/MessageRepository.java`, `ui/InboxActivity.java` |
| 31 | Private messaging — thread & reply | `ViewInboxFragment.fetch`, `onReplyButtonPressed` | `feature/MessageRepository.java`, `ui/InboxActivity.java` |
| 32 | Private messaging — compose | `ComposeActivity.fetchRecipients`, `sendAction` | `feature/MessageRepository.java`, `ui/InboxActivity.java` |
| 33 | Private messaging — sent items | `SentMessageActivity`, `SentMessageFragment`, `ViewSentFragment` | `feature/MessageRepository.java`, `ui/InboxActivity.java` |
| 34 | Private messaging — delete / status | `PM_DELETE_INBOX_API_URL`, `PM_DELETE_SENT_API_URL`, `PM_CHANGE_MSG_STATUS_API_URL` | `feature/MessageRepository.java`, `ui/InboxActivity.java` |
| 35 | FAQ / Q&A — browse | `FaqActivity`, `FaqCategoriesFragment`, `FaqQuestionListFragment` | `feature/FaqRepository.java`, `ui/FaqActivity.java` |
| 36 | FAQ / Q&A — ask / edit / delete | `FaqPostQuestionFragment`, `FAQ_STORE_API_URL`, `FAQ_EDIT_API_URL`, `FAQ_DELETE_API_URL` | `feature/FaqRepository.java`, `ui/FaqActivity.java` |
| 37 | FAQ / Q&A — my questions | `FaqUserQuestionListFragment`, `FAQ_USER_QUESTION_API_URL` | `feature/FaqRepository.java`, `ui/FaqActivity.java` |
| 38 | Profile — view | `AccountActivity`, `PROFILE_API_URL` | `feature/ProfileRepository.java` |
| 39 | Profile — edit + avatar | `EditProfileActivity.saveAction`, `browseImageAction`, `EDIT_PROFILE_API_URL` | `feature/ProfileRepository.java` |
| 40 | Order / activation code store | `OrderCodeActivity`, `OrderCodeFragment`, `OrderCodeTask`, `UserFunctions.getOrderInfo` | `feature/PaymentRepository.java` |
| 41 | Payment options & checkout | `OrderPaymentOptionsFragment`, `CardPaymentFragment`, `BankPaymentFragment`, `RechargeCardFragment`, `MakePaymentFragment`, `PaymentConfigTask` | `feature/PaymentRepository.java`, `ui/PaymentActivity.java` |
| 42 | Brochure (faculties/courses) | `BrochureActivity`, `BrochureTask`, `FacultyFragment`, `CourseFragment` | `feature/BrochureRepository.java` |
| 43 | Contact | `ContactActivity.makeCall`, `sendMail` | `feature/ContactRepository.java` |
| 44 | Services / agent links | `ServicesActivity.OnSelectService`, `UtilityHelper.getServices` | `feature/ServicesRepository.java` |
| 45 | Question bank sync | `QuestionSynchronizerTask` (`deleteQuestions`, `newQuestions`, `updateQuestions`, `updateQuestionRef`), `MainSettings` | `feature/QuestionSyncRepository.java` |
| 46 | App update check | `AppSettingsService.alertNewAppUpdate`, `AppVersion` | `feature/SettingsRepository.java` |
| 47 | Question images | `QuestionDisplayHandler.getQuestionView`, `APIRequestHandler.downloadBitmap`, `UtilityHelper.saveImage/loadImage` | `feature/ImageRepository.java` |
| 48 | Offline SQLite bank | `assets/Myschool_question_db_2.db` (`questions`, `question_categories`, `question_ref`, `faculty_info`, `course_info`, `comm_info`) | `db/AppDatabase.java`, `db/QuestionDao.java`, `db/SubjectDao.java` |
| 49 | Calculator | `calculator/*` (`CalculatorFragment`, `AddOperation`, `MinusOperation`, `MultipleOperation`, `DivideOperation`, `SqrtOperation`) | `feature/CalculatorEngine.java`, `ui/CalculatorActivity.java` |
| 50 | White-label settings | `CustomSettings`, `CustomSettingsService`, logo/name/contacts from login/activation | `core/AppConfig.java`, `core/SessionManager.java`, `model/CustomSettings.java`, `feature/SettingsRepository.java` |
| 51 | Generic web content viewer | `ViewWebContentFragment`, `CustomWebView` | `core/WebViewActivity.java` |
| 52 | Error / offline handling | `APIRequestHandler.handleError`, `makeGetRequest` | `core/ApiClient.java` |
| 53 | Remote data cache | `RemoteDataService` (news, events, ranking) | `feature/NewsRepository.java`, `feature/RankingRepository.java`, `ui/NewsActivity.java`, `ui/RankingActivity.java` |

---

## 2. Detailed feature notes and evidence

### 2.1 Bootstrap and white-label configuration
`CustomApplication.onCreate()` initialises `AppSettingsService` and `CustomSettingsService`, then `FlowManager.init(this)` (DBFlow). `AppSettingsService.initialize()` reads the package version and a Gson blob from `app_settings_pref`; `CustomSettingsService.initialize()` reads `custom_settings_pref`. After login or activation, the API returns `data.custom_settings` (`app_name`, `company_name`, `app_logo`, `website`, `emails[]`, `phones[]`), which is persisted and used for the drawer header and contact screen.

**Reusable code:** `core/AppBootstrap.java`, `core/AppConfig.java`, `feature/SettingsRepository.java`.

### 2.2 Device identity
`DeviceID.getID(Context)` reads a persisted SHA-1 hash; `generateID()` uses `Settings.Secure.ANDROID_ID`, falls back to `TelephonyManager.getDeviceId()`, then a random long, and hashes it. The value is sent as `device_id` on login and activation.

**Reusable code:** `core/DeviceId.java`.

### 2.3 Authentication
`LoginActivity.authenticate()` validates the username/password, then `UserLoginTask` calls:

```
GET http://myschool.ng/api/members/login/
    ?username=...&password=...&device_id=...&source=mobile&device_type=mobile
```

Success is `status == "1"`. `data.user` is converted into `UserModel` with keys `id`, `first_name`, `last_name`, `display_name`, `email`, `phone`, `gender`, `username`, `created_on`, `comm_id`, `schooling_status`, `dept`, `is_activated`. The app deletes the previous user row, saves the new one, caches it in `CurrentUserService`, optionally saves `data.custom_settings`, and opens `DashboardActivity`.

Registration calls:

```
GET http://myschool.ng/api/members/register/
    ?first_name=&last_name=&email=&phone=&username=&password=&source=mobile&device_type=mobile
```

Success returns `data.user_id` and `data.created_on`; the user is saved locally and sent to the dashboard.

**Reusable code:** `feature/AuthRepository.java`, `core/SessionManager.java`.

### 2.4 Activation
`ActivationCodeActivity.activateUser()` validates a non-empty code of at least 4 characters and runs:

```
GET http://myschool.ng/api/app/validate_code
    ?activation_code=...&user_id=...&device_id=...&source=mobile&device_type=mobile
```

On success the app simply sets `account_status = 1` on the local user and refreshes custom settings. Exam mode and posting results are gated by `UtilityHelper.checkAccountActivated()`.

**Reusable code:** `feature/ActivationRepository.java`.

### 2.5 Exam module
`SelectSubjectActivity` requires exactly four checked subjects, then builds a `JambExamContext`:

* **Exam mode:** 60 English questions, 40 questions for each other subject, 7,200,000 ms (2 hours).
* **Practice mode:** 20 English, 10 others, 2,100,000 ms (35 minutes).
* `JambExamContext` assigns `limit` per subject and `ExamContext.getTotalQuestions()` sums the limits.

`LoadQuestionTask` loads questions from SQLite per subject:

* `cat_id = subject._id`
* `ref_id IS NULL OR ref_id = 0`
* activated accounts: `ORDER BY Random()` and filter by `exam_body` when an exam type is selected
* non-activated accounts: only `exam_body = 'jamb'`, then `Collections.shuffle()`
* `LIMIT subject.limit`

`ExamActivity` keeps `userAnswers: Map<questionIndex, answerIndex>`, a `CountDownTimer`, a question palette, previous/next, and a submit page. `showSubmitPage()` stores questions/answers/time in the `ExamContext` and opens `ExamResultActivity`.

**Reusable code:** `feature/ExamRepository.java`, `feature/ExamEngine.java`, `ui/ExamSetupActivity.java`, `ui/ExamActivity.java`.

### 2.6 Scoring
`ResultFragment.computeResult()` compares the selected answer index (0–4 → `a`–`e`) with `Question.correct_answer`. The JAMB score is:

```
jambScore = round(correct / total * 400)
percentage = (int)((jambScore / 400.0) * 100)
```

It also reports total, attempted, skipped, correct and incorrect. `PostExamResultTask` sends:

```
GET http://myschool.ng/api/classroom/exam_result
    ?tag=exam_result&user_id=&is_full_exam=&subjects=[...]&questions=[...]
    &answers=[...]&total_questions=&num_attempted=&num_correct=
    &exam_total_duration=&time_spent=&device_type=mobile
```

`is_full_exam` is `totalQuestions > 50`.

**Reusable code:** `feature/ExamEngine.java`, `feature/ExamRepository.postResult`, `model/ExamResult.java`.

### 2.7 Ranking
```
GET http://myschool.ng/api/classroom/exam_ranking
    ?limit=&offset=&view_option=<ViewOptions>&user_id=&device_type=mobile
```
The fragment appends pages when `offset > 0`, and renders a header from the user's own ranking object.

**Reusable code:** `feature/RankingRepository.java`.

### 2.8 Study past questions
`StudyQuestionFragment` queries SQLite with conditions built by `QuestionQueryFragment` (subject, exam body, year), orders by `_id`, and pages **5 questions per page**. `loadQuestion(offset, startNumber)` returns `QuestionModel` objects with their display number. The screen supports next/back, goto page, search, and a full-screen question list.

**Reusable code:** `feature/StudyRepository.java`, `ui/StudyActivity.java`.

### 2.9 Syllabus
`SyllabusActivity.onSelectSyllabus()` builds `http://myschool.ng/classroom/jamb-syllabus/{subject.slug}` and opens it in `ViewWebContentFragment`. `SyllabusFragment` lists subjects from the local `question_categories` table.

**Reusable code:** `feature/SyllabusRepository.java`.

### 2.10 News and events (required by user)
`NewsFunctions.latestPosts(limit)`:

```
GET http://myschool.ng/api/blog?tag=latest_posts&limit=25&device_type=mobile
```

`NewsTask` extracts `data` as a `JSONArray`. `UtilityHelper.processNewsData()` binds a `NewsAdapter`; each row shows `title` and `date_posted`; tapping opens `ViewNewsActivity` with the item's `url`. `ViewNewsActivity` appends `view_source=mobile` (using `?` or `&`) and loads the page in a JavaScript-enabled `WebView`.

`NewsFunctions.getEvents(limit)`:

```
GET http://myschool.ng/api/events?tag=events&limit=25&device_type=mobile
```

`EventActivity` shows `title` and `event_date`; if `news_url` is non-empty the row shows a forward arrow and opens the same web viewer. Results are cached in `RemoteDataService` (`NEWS`, `EVENTS`) so returning to the screen is instant.

**Reusable code:** `feature/NewsRepository.java`, `model/NewsItem.java`, `model/EventItem.java`, `core/WebViewActivity.java`, `ui/NewsActivity.java`, `core/NotificationHelper.java`.

### 2.11 Notifications (required by user)
The APK has **no push/FCM service or permission** (`INTERNET`, `ACCESS_NETWORK_STATE`, `GET_ACCOUNTS`, `READ_PROFILE`, `READ_CONTACTS`, `CALL_PHONE` only; the manifest declares 30 activities and no receivers/services). Notifications are therefore:

1. **Unread private-message badge** — `BaseActivity.getInboxNotificationCount()` calls
   ```
   GET http://myschool.ng/api/members/pm/notification_count/
       ?user_id=...&device_type=mobile
   ```
   and `data.count` is written into the `nav_inbox` action view. `ViewInboxFragment.fetch()` refreshes it after opening a thread.
2. **FAQ answer notifications** — `FaqActivity.changeNotificationStatus()` calls
   ```
   GET http://myschool.ng/api/questions/change_notification_status
       ?question_id=...&user_id=...&send_notification=0|1&device_type=mobile
   ```
3. **App-update alert** — `AppSettingsService.alertNewAppUpdate()` shows a dialog when the server version is newer.

The reusable library keeps the same three, and adds a `NotificationHelper` so a host app can raise local notifications for new news, events and inbox messages (useful when the app is open or polling). No server change is required.

**Reusable code:** `feature/NotificationRepository.java`, `core/NotificationHelper.java`, `ui/InboxActivity.java`.

### 2.12 Private messaging
Endpoints (all GET, `device_type=mobile` added):

| Operation | Endpoint | Parameters |
|---|---|---|
| Unread count | `/api/members/pm/notification_count/` | `user_id` |
| Inbox | `/api/members/pm/inbox_messages/` | `user_id`, `limit`, `offset`, `status?` |
| View thread | `/api/members/pm/inbox_messages/view/` | `message_id`, `user_id` |
| Reply | `/api/members/pm/reply/` | `message_id`, `message`, `user_id` |
| Compose | `/api/members/pm/compose/` | `username`, `subject`, `message`, `user_id` |
| Sent | `/api/members/pm/sent_messages/` | `user_id`, `limit`, `offset` |
| View sent | `/api/members/pm/sent_messages/view/` | `message_id`, `user_id` |
| Contacts | `/api/members/pm/get_contact_list/` | `user_id` |
| Delete inbox | `/api/members/pm/inbox_messages/delete/` | `message_id`, `user_id` |
| Delete sent | `/api/members/pm/sent_messages/delete/` | `message_id`, `user_id` |
| Change status | `/api/members/pm/change_message_status/` | `message_id`, `user_id`, `status` |

Inbox rows deserialize from `data.messages`; a thread from `data.thread_messages`; contacts from `data.list`; a reply from `data.message`.

**Reusable code:** `feature/MessageRepository.java`, `model/InboxMessage.java`, `ui/InboxActivity.java`.

### 2.13 FAQ / Q&A
Endpoints: `/api/questions/categories`, `/api/questions/category_items`, `/api/questions/{id}`, `/api/questions/user_questions`, `/api/questions/store`, `/api/questions/edit`, `/api/questions/delete`, `/api/questions/change_notification_status`. The app opens a question's `url` in the web viewer.

**Reusable code:** `feature/FaqRepository.java`.

### 2.14 Profile
`EditProfileActivity.saveAction()` POSTs a large form to `/api/members/edit_profile` including name, display name, phone, username, email, gender, date of birth, institution, department, `enable_c2m`, schooling status, relationship fields, about me, interests, hobbies, and an optional base64 `image`.

**Reusable code:** `feature/ProfileRepository.java`.

### 2.15 Orders, activation codes and payments
`OrderCodeTask` → `UserFunctions.getOrderInfo(userID)`:

```
GET http://myschool.ng/api/app/order_info
    ?tag=order_info&user_id=&source=mobile&device_type=mobile
```

`PaymentConfigTask`:

```
GET http://myschool.ng/api/orders/payment_config
    ?order_id=&pay_type=<paystack|voguepay|cashenvoy>&user_id=&device_type=mobile
```

The response supplies `payment_url` plus a config map. `CardPaymentFragment.processData()` serialises the map and opens the URL in Chrome; `MakePaymentFragment` embeds the same URL in a WebView. Bank payment shows account instructions; recharge card is a separate form.

**Reusable code:** `feature/PaymentRepository.java`, `ui/PaymentActivity.java`.

### 2.16 Brochure, contact, services
* Brochure: `GET /api/classroom/brochure`; local tables `faculty_info` (9), `course_info` (862), `comm_info` (408).
* Contact: `ACTION_DIAL` for phones and `ACTION_SEND` for emails, using the white-label contact lists.
* Services: ten static agent/product links returned by `UtilityHelper.getServices()`.

**Reusable code:** `feature/BrochureRepository.java`, `feature/ContactRepository.java`, `feature/ServicesRepository.java`.

### 2.17 Question bank synchronisation
`QuestionSynchronizerTask` uses the server time as a gate, then four phases:

1. **Deleted** — `GET /api/classroom/deleted_question/count?delete_date={lastSync}` then pages of 500; deletes by `q_id`.
2. **New** — `GET /api/classroom/new_question/count?from_id={maxId}` then pages; each item is a full question.
3. **Updated** — `GET /api/classroom/updated_question/count?update_date={max date_updated}` then pages.
4. **References** — `GET /api/classroom/updated_question_ref/count?last_update_date={max update_date}` then pages of `question_ref` rows.

The count endpoint returns a **raw integer**, not JSON. Question fields: `id`, `cat_id`, `ref_id`, `exam_body`, `exam_year`, `question`, `option_a..e`, `correct_answer`, `explanation`, `photo`, `date_added`, `date_updated`. `ref_id` values other than 0/null exclude a question from exams.

**Reusable code:** `feature/QuestionSyncRepository.java`, `db/AppDatabase.java`, `db/QuestionDao.java`.

### 2.18 App settings and update
`MainSettings` shows the last sync date from `synchronization_pref`. `AppSettingsService.alertNewAppUpdate()` calls `/api/app/app_details`, parses `{version, download_url}`, compares major/minor/build and offers the Play Store. `AppVersion.parse` splits a dotted version.

**Reusable code:** `feature/SettingsRepository.java`.

### 2.19 Images
Question images live in `assets/exam_images/question/{file}` inside the APK; the API field is `photo`. `QuestionDisplayHandler` scales the bitmap 2× and adds it above a MathJax-rendered question. Network images are downloaded with `HttpURLConnection` and cached with `UtilityHelper.saveImage/loadImage` in `context.getDir(...)`.

**Reusable code:** `feature/ImageRepository.java`.

### 2.20 Local database
The APK ships a 13 MB SQLite database (`assets/Myschool_question_db_2.db`) with 45,938 questions, 15 subjects, 193 references, 9 faculties, 862 courses and 408 communities. Exact schema is documented in `EVIDENCE/inventory/DB_SCHEMA.txt` and reproduced by `db/AppDatabase.java`.

### 2.21 Calculator
`CalculatorFragment` plus operation classes implements add, subtract, multiply, divide and square root, with history. The reusable `CalculatorEngine` provides a safe expression evaluator using the same operations.

### 2.22 Generic web viewer
`ViewWebContentFragment` / `CustomWebView` load syllabus, FAQ answers, services and news detail. The reusable `WebViewActivity` supports a title, URL, JavaScript and a progress bar.

---

## 3. What was intentionally not claimed
* There is no FCM/GCM push notification implementation in this APK. Notifications are the PM badge, FAQ e-mail notification toggle, and update dialog, as documented above.
* No payment SDK is embedded: payments are completed on the provider's hosted page (Paystack, VoguePay, Cashenvoy) inside Chrome or a WebView.
* No offline exam-result queue: `PostExamResultTask` posts only when the user taps the button and the account is activated.
* The app targets API 26 and uses legacy `android.support.*`; the reusable code uses only framework APIs so it works on modern AndroidX projects without migration.

---

## 4. New 8.2.2 feature implementation

The newer Flutter feature set is implemented separately in
`APP_FEATURES/new-app-full/` (52 Dart files): login/activation, dashboard, five
simulators, study/syllabus/calculator, News & Updates, notifications, video,
documents, payments, chat, leaderboard, AI tutor, FAQ, brochure/contact and
profile/settings. External services (FCM, OAuth, Play Billing, gateways,
biometrics, AI) are adapter points that require the user's own credentials.
See `APP_FEATURES/NEW_VERSION_FEATURES.md` and
`APP_FEATURES/new-app-full/README.md`.
