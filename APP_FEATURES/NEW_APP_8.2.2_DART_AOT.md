# MySchool 8.2.2 / 8.2.3 — Dart AOT evidence

**Source APK:** `C:\Users\HP\Downloads\myschool-live.apk`
**SHA-256:** `e5adf8b9ccb0c95dec616bcc9b44c2f00697cc8ed512a43ff19ecdc76bc7a68d`
**Bytes:** 96,393,998 (96.4 MB, universal APK with native libraries)
**Dart package:** `package:my_school/`
**Snapshot hash (all ABIs):** `78da37fed6bf1489361a312568249f3f`

REA/JADX found **16,647,088-byte arm64-v8a `libapp.so`** containing:
- `_kDartIsolateSnapshotData` (6.4 MB)
- `_kDartIsolateSnapshotInstructions` (10.1 MB)
- 2,821 `package:*` URIs and 46,663 printable strings

This is the exact live download from `https://myschool.ng/downloads/myschool.apk`.
REA reads it as **8.2.3 (code 85)**; the endpoint/route set is the same
8.2.2-era contract used throughout this document.

---

## 1. Dart package and source URIs

The 8.2.2 app declares itself as **`package:my_school/`** — not `package:myschool_full`.

`libapp.so` contains **934 app-owned source-file URIs**. The feature tree is:

| Feature | Source files | Notes |
|---|---|---|
| `core/` | 248 | blocs, cubits, widgets, models, datasources, theme, router |
| `features/ai/` | 26 | AiCubit, conversations, messages, attachments |
| `features/auth/` | 58 | login/signup/OTP, Google/Apple, device activation |
| `features/chat/` | 155 | chat, groups, school questions, activities |
| `features/comment/` | 25 | comments, replies, ratings, reports |
| `features/customization/` | 12 | app customization (white-label) |
| `features/events/` | 16 | events + reminders |
| `features/home/` | 26 | home feeds, app feeds |
| `features/marketplace/` | 29 | classified ads, stock toggling |
| `features/my_account/` | 83 | profile, orders, notifications, connections |
| `features/more/` | 4 | desktop pages |
| `features/news/` | 23 | news feed, filter, details |
| `features/settings/` | 13 | appearance, password, contact, users |
| `features/store/` | 82 | cart, checkout, reseller, CBTV activation |
| `features/study/` | 105 | past questions, videos, novels, syllabus, brochure |
| `features/system_user/` | 29 | device-local multi-user profiles |
| `features/test/` | 96 | exam, ranking, question sync, corrections |

Total: **934** app-owned source URIs (RE-confirmed via string-pool).

---

## 2. Exact app routes

Recovered from the string pool. Full list: `GENERATED/8.2.2-routes.txt`.

| Area | Exact route |
|---|---|
| Auth | `/login`, `/signup`, `/signup/photo`, `/signup/profile`, `/signup/username`, `/signup/completed`, `/otp/:token`, `/otp/verify-auth-otp/:email/:token`, `/reset-password/:token` |
| Main / bottom nav | `/home`, `/main/0`, `/main/2`, `/main/:tab`, `/main/novels`, `/onboard`, `/splash` |
| Exams | `/test`, `/exam/session`, `/test/exam-correction/:id`, `/test/exam-performance/:id`, `/jamb/simulator-page`, `/waec/simulator-page`, `/neco/simulator-page`, `/challenge/simulator-page`, `/custom/simulator-page`, `/custom/setup`, `/custom/instruction`, `/jamb/instruction`, `/waec-neco/instruction` |
| Study | `/study/past-questions`, `/study/jamb-syllabus`, `/study/waec-syllabus`, `/study/jamb-brochure`, `/study/novels`, `/study/novels/summary`, `/study/novels/chapter/summary`, `/study/syllabus/:id/:exam_type`, `/study/brochure/:id/:category_slug/:course_id`, `/study/brochure/course/:id/:category_slug`, `/study/notes/subjects`, `/study/notes/subjects-details/:subject_id`, `/study/notes/content/:topic_id/:topic_title`, `/study/video-lesson/:id`, `/study/video-lessons/:id`, `/study-v/video-lessons` |
| Videos | `/video-details`, `/account/saved-videos`, `/account/offline-video-details`, `/account/video-subscriptions` |
| Store | `/store`, `/store/:id/:category`, `/store/cart`, `/store/checkout`, `/store/cbt-access`, `/store/video-lessons`, `/store/past-questions`, `/store/project-materials`, `/store/reseller`, `/store/reseller/:id/:type/:isMobile`, `/store/payment/:orderId`, `/store/materials/:id`, `/confirm-bank-payment/:id` |
| Account | `/account`, `/account/overview`, `/account/profile`, `/account/profile-edit/:tab`, `/account/settings`, `/account/settings/appearance`, `/account/settings/password`, `/account/settings/users`, `/account/settings/notification`, `/account/device-activation`, `/account/exam-history`, `/account/saved-questions`, `/account/notifications`, `/account/push-notifications`, `/account/reminder`, `/account/activities`, `/account/friends`, `/account/groups`, `/account/marketplace`, `/account/marketplace/create-ads`, `/account/order-history`, `/account/order-history/:id`, `/account/connect`, `/account/test` |
| Social | `/groups`, `/groups/:slug/:id`, `/groups-chats`, `/groups/member/:slug`, `/groups/admin/profile/:id`, `/groups/gallery/:slug`, `/groups/profile/:id/:slug`, `/group/create`, `/chats/:tab`, `/chats/messages/:friendId`, `/connect/chats/:tab`, `/discussions/:id/:type`, `/comment-replies/:id/:startId`, `/comments/replies/`, `/user-profile/:id`, `/user-activities/:id/:tab/:type` |
| Marketplace | `/marketplace`, `/marketplace/:slug`, `/marketplace/member/marketplace/edit/`, `/marketplace/member/marketplace/update-stock/`, `/marketplace/member/marketplace/delete/` |
| AI | `/ai-chat`, `/ai/councellor/messages/` |
| News / events | `/news`, `/news/:id`, `/news/:institution/:category`, `/events`, `/events/:slug`, `/pages/:slug`, `/questions-updates` |
| Leaderboard | `/leadersboard`, `/leadersboard/:id` |
| Misc | `/contact`, `/contact-form`, `/app-settings`, `/quick-links-setup`, `/theme`, `/callback/`, `/page-webview` |

---

## 3. Exact API endpoints

Full list: `GENERATED/8.2.2-urls.txt`. Highlights:

**Auth / account**
- `POST /api/members/v2/login`
- `POST /api/members/v2/login/google`
- `POST /api/members/v2/register`
- `POST /api/members/v2/logout`
- `POST /api/members/v2/profile`
- `POST /api/members/v2/set-personal-profile`
- `POST /api/members/v2/set-contact-profile`
- `POST /api/members/v2/set-schooling-profile`
- `POST /api/members/v2/set-username`
- `POST /api/members/v2/update-email`
- `POST /api/members/v2/set-profile-image`
- `POST /api/members/v2/verify-device-2`
- `POST /api/members/v2/resend-code`
- `POST /api/members/v2/subscribe-phplist`
- `POST /api/members/v2/unsubscribe-phplist`
- `POST /api/members/v2/unsubscribe-sms`
- `POST /api/members/v2/notification-subscription`
- `POST /api/members/v2/block`, `/unblock`, `/is-blocked`, `/blocked-users`
- `POST /api/members/v2/compose`
- `POST /api/members/request-password-reset`
- `POST /api/members/reset-password`
- `POST /api/members/update_password`
- `POST /api/members/contact2`
- `GET  /api/members/start_up_data`
- `GET  /api/members/friends`, `/friend-requests`, `/accept-request`, `/ignore-request`, `/follower-following`, `/friends-stat`

**Activation / device**
- `POST /api/app/v2/validate-code`
- `POST /api/app/check-code`
- `GET  /api/app/app_data?device_type=mobile`
- `POST /api/app/push_notification_registration`
- `GET  /api/app/versions`
- `GET  /api/app/home`

**Classroom / questions**
- `GET /api/classroom`
- `GET /api/classroom/subjects`
- `GET /api/classroom/subjects/without-questions`
- `GET /api/classroom/new_question`, `/new_question/count`
- `GET /api/classroom/updated_question`, `/updated_question/count`
- `GET /api/classroom/updated_question_ref`, `/updated_question_ref/count`
- `GET /api/classroom/deleted_question`, `/deleted_question/count`
- `GET /api/classroom/question_data`
- `GET /api/classroom/get-subject-update-data`
- `GET /api/classroom/exam-completed`
- `GET /api/classroom/v2/topic`
- `GET /api/classroom/v2/topics-questions`
- `GET /api/classroom/v2/topics/video/subscriptions`
- `GET /api/classroom/v2/reported-question-subjects`
- `GET /api/classroom/ai/explanation`
- `GET /api/classroom/videos`, `/video_filter`
- `GET /api/classroom/topics/video_page_data`
- `GET /api/classroom/novels`, `/novels/chapters`
- `GET /api/classroom/brochure`

### Novels API behaviour (verified live)

- `GET /api/classroom/novels` is public and returns **90 titles** with
  `id`, `title`, `description`, `subject_id`, `is_current`, `status`,
  `image`, `updated_at` and `exam_types`.
- `GET /api/classroom/novels/chapters` is public and returns **93 chapter
  summaries** for 9 novels. It returns the whole set in one response and
  ignores `novel_id`, so the client filters by `novel_id` locally.
- Covers are served from `https://myschool.ng/storage/novels/<image>`.
- The chapter `description` is HTML. It is a revision summary, not the full
  published novel text. The app itself says:
  "This is only a summary to help with revision, so candidates should ensure
  they read and understand the entire novel before the exams."
- `new-app-full/assets/novels/novels_combined.json` stores the catalogue and
  summaries; `new-app-full/tools/fetch_novels.py` regenerates it.

**AI**
- `GET/POST /api/ai/councellor`
- `POST /api/ai/councellor/chat`
- `GET  /api/ai/councellor/conversations`
- `POST /api/ai/support`
- `POST /api/ai/support/chat`
- `POST /api/ai/support/chat/attachment`

**News / blog / events**
- `GET /api/blog/v2`
- `GET /api/blog/v2/notifications`
- `POST /api/blog/filter-formdata`
- `POST /api/events/set-reminder`
- `GET  /api/events/member/event/reminder`

**Notifications**
- `GET  /api/notification_count`
- `GET  /api/blog/v2/notifications`
- `GET  /api/comments/v2/notifications`

**Comments**
- `GET  /api/comments/v2/p/report`
- `GET  /api/comments/v2/p/rate_post` (the `R` at the end is a string-pool artifact)

**Payments / store**
- `POST /api/shop/checkout`
- `GET  /api/shop/store-data`
- `GET  /api/shop/store-data/video-lessons-subscription`
- `GET  /api/orders/member/orders?limit=50`
- `GET  /api/marketplace`, `/api/marketplace/member/marketplace`, `/api/marketplace/member/marketplace/create`
- `POST /api/materials`, `/api/materials/downloads`, `/api/materials/post-utme-past-questions`
- `POST /api/analytics/events`
- `GET  /api/health`

**Third-party**
- `https://api.paystack.co/transaction/initialize`
- `https://api.paystack.co/transaction/verify/`
- `https://api.ravepay.co/v3/sdkcheckout/`
- `https://myschool-213905.firebaseio.com`

**Firebase / device check**
- `https://captive.apple.com/internet-check`
- `https://icanhazip.com`

---

## 4. Exact app architecture (Bloc/Cubit layer)

| Layer | Class |
|---|---|
| Core blocs | `AppBloc`, `AuthBloc`, `ChatBloc`, `CommentBloc`, `EventBloc`, `FeaturedGroupBloc`, `GroupBloc`, `HomePageFeedBloc`, `MyQuestionBloc`, `NewsBloc`, `NovelsBloc`, `OfflineTrackerBloc`, `QuestionBloc`, `BatchQuestionBloc`, `RankingBloc`, `SchoolQuestionBloc`, `StoreDataBloc`, `SystemUserBloc`, `UserActivityBloc`, `VideoBloc` |
| Core cubits | `ActionCubit`, `AiCubit`, `AppCustomizationCubit`, `AppDataCubit`, `AppThemeCubit`, `AppUserCubit`, `BlockCubit`, `BrochureCubit`, `ClassroomCubit`, `CommentActionCubit`, `CommentReplyCubit`, `ConnectionCubit`, `DesktopActiveRouteCubit`, `DeviceCubit`, `ExamCubitCubit`, `ExamPerformanceCubit`, `ExamSubmitterCubit`, `FilterdataCubit`, `GroupDetailsCubit`, `HomePageCubit`, `InAppPurchaseCubit`, `MarketplaceAccountCubit`, `MarketplaceCubit`, `MemberAccountCubit`, `MessageCubit`, `NotificationsCubit`, `NovelsBloc`, `OfflineVideosCubit`, `PastQuestionsCubit`, `SaveQuestionCubit`, `SchoolQuestionBloc`, `StoreItemCubit`, `StoreMaterialCubit`, `StoreOrderCubit`, `SubjectsCubit`, `SyllabusCubit`, `SystemUserCubit`, `TopicCubit` |

---

## 5. What this proves

- The 8.2.2 app uses `package:my_school/` internally, not `myschool_full`.
- It uses **go_router** with `main/:tab`, not Navigator 1.0.
- It uses **drift + sqlite3** for local persistence (blog, questions, videos, novels, exam logs).
- It uses **BetterPlayer** and **YouTube iframe** for video.
- It uses **firebase_messaging** with manual init.
- It uses **flutter_inappwebview** for news/article and `webview_flutter` for checkout.
- It uses **flutterwave_standard** and **pay_with_paystack**.
- It uses **secure_storage** (`myschool_token`, `myschool_user`, `myschool_points`).
- The `myschool_user` and `myschool_token` keys are the real session keys.
- The app uses **country_picker**, **dropdown_search**, **multi_select_flutter** (from URIs).
- It uses `flutter_math_fork` for LaTeX in question text.
- It uses **get_it** for DI (via `get_it` URIs).
- It uses `flutter_secure_storage` (via `flutter_secure_storage_platform_interface` URI).

---

## 6. What this does not give

- Full Dart method bodies (AOT compilation discloses no function source).
- Exact widget tree/spacing inside each screen.
- Exact business-rule math (scoring, sync offsets).

For those, inspect `GENERATED/8.2.2-libapp-strings.txt` and the `package:my_school/...` file names; they give exact screen names, class names, and API paths.
