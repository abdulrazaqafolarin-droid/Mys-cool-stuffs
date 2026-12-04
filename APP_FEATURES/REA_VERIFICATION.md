# REA verification — MySchool 4.0.2 vs 8.2.2 / 8.2.3

> Shipped-artifact verification performed with **REA 6.10.1** and the
> **JADX headless provider 0.7.1**. The APKs were parsed statically; no app code
> was executed. This file records only facts that are directly supported by
> manifest, DEX, resource, signature or Flutter-asset evidence.
>
> Raw evidence stays outside the published repo. Local working copies are listed
> in §7.

---

## 1. Artifacts and toolchain

| Fact | Old app | New app |
|---|---|---|
| File | `MySchool  '19 PRO.apk` | `Myschool.apk` (base split) · `myschool-live.apk` (universal) |
| SHA-256 | `d4b0aafd5d52da4207d332e8aa4a8a21326279e479d8b00132b26315a1b80d52` | `0d5f24bc1cd3e3e4b57b7661d3f90da2c4b8de8aca20b060410be40521cdac04` · `e5adf8b9ccb0c95dec616bcc9b44c2f00697cc8ed512a43ff19ecdc76bc7a68d` |
| Bytes | 14,757,149 | 8,671,882 · 96,393,998 |
| Package | `com.myschool.cbt` | `com.myschool.cbt` |
| Version | 4.0.2 (19) | 8.2.2 (84) · **8.2.3 (85)** |
| Min / target SDK | 11 / 26 | 24 / 36 |
| Java/Kotlin classes | **2,136** | **5,312** · **5,390** (plugins) |
| Resources | **4,022** | **573** · **1,016** |
| Components | 30 activities, 0 services, 0 receivers, 0 providers | 13 activities, 16 services, 15 receivers, 6 providers |
| App-specific code | 171 `com.myschool.*` classes | `MainActivity` + `R` only |
| Feature logic | Java/DEX | Dart AOT (universal APK only) |

Toolchain used for the verified records:

```text
REA  6.10.1
JADX headless provider  0.7.1
Java 21.0.13
```

REA recorded the bridge and provider JAR hashes in each evidence bundle. Raw
evidence bundles were written to the local `rea-tools` folder, not to this
repository.

---

## 2. New app 8.2.2 — verified facts

### 2.1 Packaging and signing

- The file is a **Play base split**, not a universal APK. Its manifest declares
  `android:requiredSplitTypes="base__abi,base__density"` and
  `com.android.vending.splits.required=true`.
- It contains **no `lib/**/libapp.so`** and **no ABI directories**.
  `identify-flutter-build` reports `flutter_detected:false`, `abis:[]`, because
  there are no native libraries in this split. Flutter is still confirmed by the
  manifest (`flutterEmbedding=2`), the Flutter activity, and
  `assets/flutter_assets/`.
- Signing posture:
  - **v2 and v3 present**, v1 absent, v3.1 absent.
  - Self-consistent: v2 and v3 agree on signer.
  - Certificate: `O=MySchool`, `CN=Chima Ememe`, RSA, valid 2016–2043.
  - Certificate SHA-256: `f59ba957e810ede3c12eeea742c4686a110e78b8eaa4dd30d97a7adb15a1da76`.
  - **Play source stamp present**; source-stamp certificate SHA-256
    `3257d599a49d2c961a471ca9843f59d341a405884583fc087df4237b733bbd6d`.
  - No key-rotation lineage declared.
- The APK is therefore a modern, self-consistent v2/v3-signed Play artifact.

### 2.2 Manifest and configuration

- `application`: label `Myschool`, `android:name="android.app.Application"`,
  `extractNativeLibs=false`, `usesCleartextTraffic=true`,
  `requestLegacyExternalStorage=true`.
- The only app-specific classes are `com.myschool.cbt.MainActivity` and
  `com.myschool.cbt.R`.
- `MainActivity` is a `FlutterActivity`; its only declared method is the
  constructor, which calls `super()`. There are **no custom Java/Kotlin method
  channels, deep links, or notification handlers** in the app code.
- The manifest has **no component deep-link filters** (`VIEW` + `BROWSABLE`).
  Its only launcher filter is `MAIN`/`LAUNCHER`. Notification-to-article routing
  must therefore be done inside Dart from the FCM payload.
- Exact component counts: **13 activities, 16 services, 15 receivers,
  6 providers** (50 total).
- **19 permissions**, including network, legacy external storage, wake lock,
  foreground media playback, notifications, boot, FCM, advertising ID,
  biometrics, billing and the generated dynamic-receiver permission.
- Firebase configuration:
  - `firebase_messaging_auto_init_enabled=false`
  - `firebase_analytics_collection_enabled=false`
  - default notification icon `@drawable/ic_notification`
  - default colour `@color/colorPrimary`
- Billing: `com.google.android.play.billingclient.version=8.0.0`; Google Wallet
  API metadata enabled. The manifest declares
  `ProxyBillingActivity` and `ProxyBillingActivityV2` (not
  `BillingProgramActivity`).
- Declared `<queries>`: `PROCESS_TEXT` (`text/plain`), `VIEW https`,
  `DIAL tel`, and `SEND` (`*/*`).

Because messaging auto-init and analytics collection are disabled, an 8.2.2
reconstruction must explicitly initialise Firebase and opt in to messaging
before relying on token generation or background push delivery.

### 2.3 Runtime Android plugins (exact)

JADX decompiled `io.flutter.plugins.GeneratedPluginRegistrant.registerWith`.
It registers exactly **28** plugins:

| Dart plugin | Android implementation |
|---|---|
| `audioplayers_android` | `xyz.luan.audioplayers.AudioplayersPlugin` |
| `better_player_plus` | `uz.shs.better_player_plus.BetterPlayerPlugin` |
| `device_info_plus` | `dev.fluttercommunity.plus.device_info.DeviceInfoPlusPlugin` |
| `firebase_analytics` | `io.flutter.plugins.firebase.analytics.FlutterFirebaseAnalyticsPlugin` |
| `firebase_core` | `io.flutter.plugins.firebase.core.FlutterFirebaseCorePlugin` |
| `firebase_messaging` | `io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingPlugin` |
| `flutter_inappwebview_android` | `com.pichillilorenzo.flutter_inappwebview_android.InAppWebViewFlutterPlugin` |
| `flutter_plugin_android_lifecycle` | `io.flutter.plugins.flutter_plugin_android_lifecycle.FlutterAndroidLifecyclePlugin` |
| `fluttertoast` | `io.github.ponnamkarthik.toast.fluttertoast.FlutterToastPlugin` |
| `google_sign_in_android` | `io.flutter.plugins.googlesignin.GoogleSignInPlugin` |
| `image_picker_android` | `io.flutter.plugins.imagepicker.ImagePickerPlugin` |
| `in_app_purchase_android` | `io.flutter.plugins.inapppurchase.InAppPurchasePlugin` |
| `jni` | `com.github.dart_lang.jni.JniPlugin` |
| `jni_flutter` | `com.github.dart_lang.jni_flutter.JniFlutterPlugin` |
| `media_store_plus` | `com.snnafi.media_store_plus.MediaStorePlusPlugin` |
| `open_file_android` | `com.crazecoder.openfile.OpenFilePlugin` |
| `package_info_plus` | `dev.fluttercommunity.plus.packageinfo.PackageInfoPlugin` |
| `pay_android` | `io.flutter.plugins.pay_android.PayPlugin` |
| `permission_handler_android` | `com.baseflow.permissionhandler.PermissionHandlerPlugin` |
| `share_plus` | `dev.fluttercommunity.plus.share.SharePlusPlugin` |
| `shared_preferences_android` | `io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin` |
| `sign_in_with_apple` | `com.aboutyou.dart_packages.sign_in_with_apple.SignInWithApplePlugin` |
| `sqflite_android` | `com.tekartik.sqflite.SqflitePlugin` |
| `url_launcher_android` | `io.flutter.plugins.urllauncher.UrlLauncherPlugin` |
| `video_player_android` | `io.flutter.plugins.videoplayer.VideoPlayerPlugin` |
| `wakelock_plus` | `dev.fluttercommunity.plus.wakelock.WakelockPlusPlugin` |
| `webview_flutter_android` | `io.flutter.plugins.webviewflutter.WebViewFlutterPlugin` |
| `workmanager_android` | `dev.fluttercommunity.workmanager.WorkmanagerPlugin` |

This list is narrower and more reliable than the 250-package Dart notice list:
it is the set of native plugins actually linked into the 8.2.2 APK.

### 2.4 Flutter assets, fonts and native assets

`assets/flutter_assets/` contains exactly **116 files**. There is no bundled
question database, no content JSON, and no custom text font in the base split.

| Group | Evidence |
|---|---|
| Fonts | `MaterialIcons-Regular.otf`, `CupertinoIcons.ttf`, `flutter_math_fork` KaTeX fonts (20 files) |
| Native assets | `NativeAssetsManifest.json` declares `sqlite3` native assets; consistent with `sqflite`/`sqlite3` and `jni` |
| Security | `assets/certs/isrgrootx1.pem` (ISRG Root X1) |
| Audio | `assets/audio/done.wav` |
| News | `news.webp`, `event.png`, `screen4.png` |
| Simulators | `jamb-simulator.png`, `waec-simulator.png`, `neco-simulator.png`, `challenge-simulator.png`, `custom-simulator.png` |
| Payments/tiers | `paystack.svg`, `flutterwave.svg`, `google-pay.svg`, `bank.svg`, `zenith_bank.*`, `uba.*`, `diamond_bank.png`, `mtn.*`, `bronze.svg`, `gold.svg`, `silver.svg` |
| Auth/profile | `google.*`, `apple.*`, `email.png`, `user.*`, `device.svg`, `mobile.png`, `monitor.png` |
| Media/documents | `video*.png`, `pdf.png`, `doc.png`, `project.png`, `post-utme.png`, `photo`-viewer consumers |
| UI states | `empty.svg`, `empty-sub.svg`, `offline.png`, `completed.png`, `check2.png`, `indicator.png` |
| Branding/backgrounds | `logo*`, `myschool*`, `bg-*`, `screen*`, `overlay-*`, `ipattern.png` |

The base split therefore ships UI artwork and fonts, while question text,
explanations, exam content and app logic must come from the API or from the
missing ABI split.

### 2.5 What is still not recoverable from this file

The exact Dart source, Flutter routes, screen strings, business rules and
notification payload schema are not present. A universal APK or the device's
`split_config.arm64_v8a.apk` is required to obtain `libapp.so`. The previous
reconstruction is therefore evidence-based, not a source-level clone.

---

## 3. Old app 4.0.2 — verified facts

### 3.1 Packaging, components and code

- Package `com.myschool.cbt`, version **4.0.2 (19)**, minSdk 11, targetSdk 26.
- **2,136 classes**, **4,022 resources**, **171 `com.myschool.*` classes**.
- **30 activities**, **0 services, 0 receivers, 0 providers**.
- The 30 activities cover splash, login, registration, activation, dashboard,
  subject selection, exam setup/runner/result/ranking, study, syllabus, news,
  events, PM, FAQ, brochure, contact, services, account/profile and settings.
- This matches the 53-feature catalogue and the `reusable-app/` Java
  implementation.

### 3.2 Distribution/signing anomaly

The supplied old APK is **v1-only** and signed with the standard Android debug
certificate:

- Fingerprint:
  `a40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc`
- Subject/issuer: `O=Android, OU=Android, CN=Android`
- No v2, v3, v3.1 or source stamp.
- `BuildConfig.BUILD_TYPE=release` and `DEBUG=false`, so this is a release
  codebase re-signed with a debug key, not a debug build.

The supplied APK is therefore not the Play-signed artifact. A device with this
exact build installed **cannot update in place** to the v2/v3-signed 8.2.2 build
(same package, different signer); it must be uninstalled first. An official
4.0.2 install may have a different certificate and should be checked separately.

### 3.3 Exact API constants

`com.myschool.config.AppConstants` decompiles to the following base and
endpoints. This is the source used to correct the endpoint table in
`new-app-full/`.

```text
BASE_URL                  http://myschool.ng/
API_URL                   http://myschool.ng/api/
CLASSROOM_API_URL         http://myschool.ng/api/classroom/
MEMBER_API_URL            http://myschool.ng/api/members/
PM_API_URL                http://myschool.ng/api/members/pm/
FAQ_API_URL               http://myschool.ng/api/questions/
APPMANAGER_API_URL        http://myschool.ng/api/app/
```

| Area | Exact endpoint(s) |
|---|---|
| Login / register | `/api/members/login/`, `/api/members/register/` |
| Activation | `/api/app/validate_code` |
| Profile | `/api/members/profile/`, `/api/members/edit_profile` |
| App update / time | `/api/app/app_details`, `/api/server_time` |
| Classroom sync | `/api/classroom/new_question`, `/updated_question`, `/deleted_question`, `/updated_question_ref` (+ `/count`) |
| Question data | `/api/classroom/question_data` |
| Exam result / ranking | `/api/classroom/exam_result`, `/api/classroom/exam_ranking` |
| Brochure | `/api/classroom/brochure` |
| News / events | `/api/blog`, `/api/events` |
| PM unread count | `/api/members/pm/notification_count/` |
| PM inbox/sent/view/reply/compose/delete/contacts | `/api/members/pm/...` (see `API_CONTRACT.md`) |
| FAQ | `/api/questions/categories`, `/category_items`, `/store`, `/edit`, `/delete`, `/change_notification_status`, `/user_questions` |
| Orders | `/api/app/order_info` |
| Payment config | `/api/orders/payment_config` |

`APIRequestHandler` adds `device_type=mobile` to every request; most callers add
`source=mobile`. Responses are read as strings: `status="1"` for success,
`status="0"` for failure, with `data` and `message` keys.

---

## 4. Cross-version impact

| Area | Verified consequence |
|---|---|
| Install/upgrade | Same package but different signer: the supplied 4.0.2 debug-signed APK must be removed before installing 8.2.2. |
| Transport | Old app is explicit `http://`. New app allows cleartext but bundles ISRG Root X1; HTTPS is the safe default. A packet capture is still needed to prove the live scheme. |
| Content storage | Old app ships a local SQLite bank and images. The 8.2.2 base split ships neither; content is API-driven or inside the missing ABI split. |
| Notifications | Old app has no push service. New app has FCM plumbing, but auto-init and analytics are disabled by manifest metadata; the Dart layer must opt in. |
| Deep links | New app has no Android deep-link filter. Any article/notification routing is Flutter-level. |
| Native surface | New app has no custom Java/Kotlin beyond `MainActivity`; integrations are the 28 registered plugins. |
| Exact source | Still blocked by the missing `libapp.so`. |

---

## 5. Changes made from these findings

- Corrected the reconstructed Flutter endpoint constants to the exact old-app
  values in `new-app-full/lib/core/app_config.dart`:
  - `/api/members/pm/notification_count/`
  - `/api/questions/change_notification_status`
  - `/api/classroom/exam_result`
  - `/api/classroom/exam_ranking`
  - `/api/app/order_info`
  - `/api/orders/payment_config`
- Corrected the endpoint table and leaderboard hint in
  `new-app-full/README.md` and `leaderboard_screen.dart`.
- Corrected the FCM default icon from `@mipmap/ic_notification` to the verified
  `@drawable/ic_notification`.
- Replaced the non-existent `BillingProgramActivity` evidence with the verified
  `ProxyBillingActivity` / `ProxyBillingActivityV2` components.
- Added exact runtime plugin, asset, signature and component facts to the
  new-version documents.

---

## 6. Reproduction

The REA CLI was run with the local JADX provider. Equivalent commands:

```bash
export REA_JADX_MCP_JAR=/path/to/jadx-headless-mcp-0.7.1-all.jar
rea inspect-android-package "Myschool.apk" --detail summary --json
rea inspect-apk-signature "Myschool.apk" --json
rea identify-flutter-build "Myschool.apk" --json
rea search-android-classes "Myschool.apk" "com.myschool.cbt" --json
rea inspect-android-method "Myschool.apk" \
  "io.flutter.plugins.GeneratedPluginRegistrant" "registerWith" --json
```

For the old APK, the same commands plus:

```bash
rea search-android-classes "MySchool  '19 PRO.apk" "com.myschool" --json
rea inspect-android-class "MySchool  '19 PRO.apk" \
  "com.myschool.config.AppConstants" --json
rea inspect-android-class "MySchool  '19 PRO.apk" \
  "com.myschool.BuildConfig" --json
```

No APK was executed and no network traffic was generated by the APK.

---

## 7. Local raw evidence (not committed)

| Evidence | Local path |
|---|---|
| New package/signing/Flutter JSON | `C:\Users\HP\Downloads\rea-tools\myschool-8.2.2-*.json` |
| New decompiled manifest | `C:\Users\HP\Downloads\rea-tools\myschool-8.2.2-AndroidManifest.xml` |
| New extracted assets | `C:\Users\HP\Downloads\rea-tools\myschool-8.2.2-extracted\` |
| New plugin registrant method | `...\method-GeneratedPluginRegistrant-registerWith.json` |
| **Live universal APK with `libapp.so`** | `C:\Users\HP\Downloads\myschool-live.apk` (`e5adf8b9…`, 8.2.3 / code 85) |
| **Extracted `libapp.so`** | `C:\Users\HP\Downloads\rea-tools\libapp.so` (`3d554092…`) |
| **Extracted Dart AOT strings** | `...\libapp-strings.txt` (81,115 strings) |
| **App routes** | `...\app-routes.txt` |
| **Live package summary** | `...\live-package-summary.json` |
| **Live Flutter build facts** | `...\live-flutter-build.json` |
| **Live APK signature** | `...\live-signature.json` |
| Old package summary | `...\myschool-2019-package-summary.json` |
| Old class inventory | `...\myschool-2019-classes.txt` |
| Old `AppConstants` fields | `...\old-AppConstants-fields.txt` |
| Old signature | `...\myschool-2019-signature.json` |

The universal APK was downloaded from the official MySchool distribution
(`https://myschool.ng/downloads/myschool.apk`). It is not a third-party mirror.
It contains all three ABIs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) with
`libapp.so` present in every one. REA reads it as `8.2.3 / code 85`, not 8.2.2:
5,390 classes, 1,016 resources, 50 components (13 activities, 16 services,
15 receivers, 6 providers). It is v2-signed by the same certificate used by the
earlier 8.2.2 build, but has no source stamp and no v3 block.
`package:my_school/` is the real Dart package name and is now recoverable.
