# Recovered API contract

## 4.0.2 legacy contract

Base: `http://myschool.ng/` (the 4.0.2 `AppConstants` values are explicit HTTP).
All requests are **GET** with query parameters unless noted. `APIRequestHandler.makeGetRequest()` always adds `device_type=mobile`; most callers also add `source=mobile`.

> Verified against `com.myschool.config.AppConstants` with REA/JADX. Exact base
> constants and the old-app distribution/signing notes are in
> `REA_VERIFICATION.md` §3. The reconstructed Flutter client defaults to
> `https://myschool.ng` because 8.2.2 bundles ISRG Root X1; the live scheme is
> not traffic-confirmed.

## 8.2.2 exact contract

The live 8.2.2 APK (`C:\Users\HP\Downloads\myschool-live.apk`) contains the
real Dart AOT snapshot. The Dart package is `package:my_school/`. The exact
104-endpoint contract is in `NEW_APP_8.2.2_DART_AOT.md` §3 and
`GENERATED/8.2.2-urls.txt`. Notable differences from 4.0.2:

- Base is `https://myschool.ng/api` (HTTPS, not HTTP).
- Auth is now `/api/members/v2/login`, `/register`, `/profile`, `/logout`.
- Activation is now `/api/app/v2/validate-code` (not `/api/app/validate_code`).
- News is `/api/blog/v2`, not `/api/blog`.
- Ranking is `/api/classroom/v2/exam_ranking`, not `/api/classroom/exam_ranking`.
- PM is now `/api/members/v2/compose` and `/api/members/messages`, not `/api/members/pm/...`.
- The app also calls `/api/analytics/events`, `/api/health`, and
  `https://api.paystack.co/transaction/initialize`.

Response envelope:
```json
{ "status": 1, "message": "...", "data": { } }
```
`status` is read as a string in the original code (`json.getString("status")`); it is `"1"` for success and `"0"` for failure. `data` is a JSON object for most endpoints and a JSON array for sync/news/event endpoints. Some endpoints (the `/count` helpers) return a **raw integer**.

---

## Authentication & account

### Login
`GET /api/members/login/`
| Param | Notes |
|---|---|
| `username` | |
| `password` | plain text in the original app |
| `device_id` | SHA-1 hashed Android ID |
| `source` | `mobile` |

Success `data`:
```json
{
  "user": {
    "id": 123, "first_name": "...", "last_name": "...", "display_name": "...",
    "email": "...", "phone": "...", "gender": "...", "username": "...",
    "created_on": "...", "comm_id": 0, "schooling_status": "...",
    "dept": "...", "is_activated": true
  },
  "custom_settings": {
    "app_name": "...", "company_name": "...", "app_logo": "...",
    "website": "...", "emails": ["..."], "phones": ["..."]
  }
}
```

### Register
`GET /api/members/register/`
`first_name`, `last_name`, `email`, `phone`, `username`, `password`, `source`.
Success `data`: `{ "user_id": 123, "created_on": "..." }`.

### Validate activation code
`GET /api/app/validate_code`
`activation_code`, `user_id`, `device_id`, `source`.
Success may include `data.custom_settings`.

### Profile
`GET /api/members/profile/` (base constant; the app appends the user id).
`POST /api/members/edit_profile` (form encoded) with:
`user_id, first_name, last_name, display_name, phone, username, email, gender,
dob_day, dob_month, dob_year, institution_id, dept, enable_c2m,
schooling_status_id, relationship_status, relationship_interest_id,
about_me, interest, hobbies, image (base64, optional)`.

### App details / update
`GET /api/app/app_details` → `{ "version": "5.0.0", "download_url": "..." }`.

### Server time
`GET /api/server_time` → time string, used only as an online gate before sync.

---

## Question bank

### Sync counts
Each count URL appends `/count` and returns a bare integer:
| Purpose | Endpoint | Param |
|---|---|---|
| New questions | `/api/classroom/new_question/count` | `from_id` |
| Updated questions | `/api/classroom/updated_question/count` | `update_date` |
| Deleted questions | `/api/classroom/deleted_question/count` | `delete_date` |
| Updated references | `/api/classroom/updated_question_ref/count` | `last_update_date` |

### Sync pages
Same URLs without `/count`, with `limit` and `offset` (the app uses 500).
Question object:
```json
{
  "id": 1, "cat_id": 2, "ref_id": 0, "exam_body": "jamb", "exam_year": "2019",
  "question": "...", "option_a": "...", "option_b": "...", "option_c": "...",
  "option_d": "...", "option_e": "...", "correct_answer": "a",
  "explanation": "...", "photo": "file.png",
  "date_added": 1550000000, "date_updated": 1550000000
}
```
Deleted row: `{ "q_id": 123 }`.
Reference row: `{ "id": 1, "content": "...", "update_date": 1550000000 }`.

### Question data (legacy single fetch)
`GET /api/classroom/question_data`

---

## Exams

### Post result
`GET /api/classroom/exam_result`
`tag=exam_result`, `user_id`, `is_full_exam` (true when total > 50), `subjects` (JSON array of subject ids), `questions` (JSON array of question ids), `answers` (JSON array of `a`–`e`), `total_questions`, `num_attempted`, `num_correct`, `exam_total_duration` (seconds), `time_spent` (seconds).

### Ranking
`GET /api/classroom/exam_ranking`
`limit`, `offset`, `view_option`, `user_id`.
`view_option` is the `AppEnums.ViewOptions` enum value. The fragment appends pages when `offset > 0` and renders a user header.

---

## News, events, notifications

### News
`GET /api/blog?tag=latest_posts&limit=25`
`data` is an array of `{ "title", "date_posted", "url" }`.

### Events
`GET /api/events?tag=events&limit=25`
`data` is an array of `{ "title", "event_date", "news_url" }`.

### PM unread count
`GET /api/members/pm/notification_count/?user_id=...` → `data.count`.

### FAQ notification toggle
`GET /api/questions/change_notification_status?question_id=&user_id=&send_notification=0|1`.

---

## Private messages

| Operation | Endpoint | Params | Data |
|---|---|---|---|
| Inbox | `/api/members/pm/inbox_messages/` | `user_id, limit, offset, status?` | `data.messages[]` |
| View thread | `/api/members/pm/inbox_messages/view/` | `message_id, user_id` | `data.thread_messages[]` |
| Reply | `/api/members/pm/reply/` | `message_id, message, user_id` | `data.message` |
| Compose | `/api/members/pm/compose/` | `username, subject, message, user_id` | — |
| Sent | `/api/members/pm/sent_messages/` | `user_id, limit, offset` | `data.messages[]` |
| View sent | `/api/members/pm/sent_messages/view/` | `message_id, user_id` | `data.thread_messages[]` |
| Contacts | `/api/members/pm/get_contact_list/` | `user_id` | `data.list` |
| Delete inbox | `/api/members/pm/inbox_messages/delete/` | `message_id, user_id` | — |
| Delete sent | `/api/members/pm/sent_messages/delete/` | `message_id, user_id` | — |
| Change status | `/api/members/pm/change_message_status/` | `message_id, user_id, status` | — |

`InboxMessage` fields used by the UI: `id`, `subject`, `message`, `sender`, `date`, `is_system`, `status`, `showActionMenu`.

---

## FAQ / Q&A

| Operation | Endpoint | Params |
|---|---|---|
| Categories | `/api/questions/categories` | — |
| Category items | `/api/questions/category_items` | `category_id` |
| Question | `/api/questions/{id}` | — |
| My questions | `/api/questions/user_questions` | `user_id` |
| Ask | `/api/questions/store` | `question, category_id, user_id, ...` |
| Edit | `/api/questions/edit` | `question_id, question, user_id` |
| Delete | `/api/questions/delete` | `question_id, user_id` |
| Notification | `/api/questions/change_notification_status` | `question_id, user_id, send_notification` |

A question object contains at least `id`, `question`, `url`, `answer`, `send_notification`.

---

## Orders and payments

### Order info
`GET /api/app/order_info?tag=order_info&user_id=&source=mobile`
Expected `data`: order id, order code, activation amount, status.

### Payment configuration
`GET /api/orders/payment_config?order_id=&pay_type=&user_id=`
`pay_type` ∈ `paystack`, `voguepay`, `cashenvoy`.
Expected `data`: `{ "payment_url": "https://...", "config": { ... } }`.
The hosted page is opened as `payment_url + "?" + urlencode(config)` in Chrome or a WebView.

### Activation amount / order code (local cache)
Stored under `order_code_pref`: `order_ID` (int), `order_code` (string), `activation_amount` (string).

---

## Brochure
`GET /api/classroom/brochure`
The original parses faculties, courses and communities into local tables. The local DB already ships 9 faculties, 862 courses and 408 communities.

---

## Contact / services
No API. Contact lists come from `custom_settings.emails` / `custom_settings.phones`.
Services are ten hard-coded links (see `feature/ServicesRepository.java`).

---

## Errors
Non-2xx or no connection → `"An error occurred."` / `"No internet connection."` toast in the original. The reusable `ApiClient` returns `ApiResponse.failure(...)` with the same semantics and never throws on the main thread.
