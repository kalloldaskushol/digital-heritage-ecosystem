<img src="assets/images/heritage-logo.png" width="88" alt="Digital Heritage Ecosystem emblem">

# Digital Heritage Ecosystem

A bilingual Flutter app for discovering and documenting Bangladesh’s heritage. The Sylhet pilot brings together places, food, and living traditions on Android and the web. People can explore the public catalog in **English** or **বাংলা**, then sign in to contribute a record and follow its review.

## What you can do

| Area | Features |
| --- | --- |
| **Explore** | Browse the Places, Food, and Culture vaults, filter by Upazila, find sites on the Heritage Map, and save records to your collection. |
| **Ask Heritage** | Ask about public heritage records or get travel suggestions grounded in the pilot catalog. Guests can use it when the chat service is enabled. |
| **Contribute** | Save a draft, attach photo, audio, or video evidence, submit it for review, and track feedback in My Submissions. |
| **Admin** | Review submissions and maintain heritage records in assigned areas. The dashboard shows registered records and pending submissions in those areas. |
| **Super Admin** | Compare area totals and manage Admin assignments in People & Admin Access. |

A new approval publishes the record’s public fields and queues a private PDF certificate. The applicant, eligible approving Admin, and Super Admins can download the certificate. Evidence and reviewer notes stay private.

## Run locally

Install Flutter with Dart 3.11 or later and run `flutter doctor` to check your setup. Use a browser for web development and the Android SDK for APK builds.

```sh
git clone https://github.com/kalloldaskushol/digital-heritage-ecosystem.git digital-heritage-flutter
cd digital-heritage-flutter
flutter pub get
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=5001
```

Open [the local preview](http://127.0.0.1:5001). This mode uses bundled examples and previews the account forms.

### Connect to Supabase

Use a Supabase environment prepared with the [shared backend migrations](https://github.com/kalloldaskushol/digital-heritage-app/tree/main/supabase/migrations) and storage setup. Automatic PDF generation also requires the [certificate worker](https://github.com/kalloldaskushol/digital-heritage-app/tree/main/supabase/functions/approval-certificates) and its [schedule](https://github.com/kalloldaskushol/digital-heritage-app/blob/main/supabase/operator/schedule_approval_certificates.sql).

On Windows, clone the [backend repository](https://github.com/kalloldaskushol/digital-heritage-app) beside Flutter as `digital-heritage-app`. In the backend’s `.env.local`, set the project’s `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`. The helper also accepts a sibling folder named `digital-heritage-app-bilingual`.

Run from the Flutter folder, including in the VS Code terminal.

```powershell
powershell -NoProfile -File tool/run_connected.ps1 -Action run -Port 5003
```

Open [the connected app](http://127.0.0.1:5003). To run without the Windows helper, pass the same public project values directly to Flutter.

```sh
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=5003 \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Use the Supabase publishable key in the app. Keep service-role keys and worker secrets on the server.

### Enable Ask Heritage in VS Code

Open two PowerShell terminals. In the **backend** folder, start the chatbot with Node.js.

```powershell
$env:HERITAGE_CHAT_WEB_ORIGINS = 'http://127.0.0.1:5003'
node --env-file=.env.local chatbot/server.mjs
```

In the **Flutter** folder, start the connected app with the chatbot address.

```powershell
powershell -NoProfile -File tool/run_connected.ps1 -Action run -Port 5003 -ChatUrl http://127.0.0.1:8787
```

Keep both terminals running. Open [the connected app](http://127.0.0.1:5003), choose a language, and select **Ask Heritage** in the navigation bar. Try *I want to visit Sylhet. What places do you suggest?*

If your workspace already has the **Digital Heritage - Hosted Pilot** launch profile, you can select it in VS Code’s **Run and Debug** panel. The terminal commands above work on a fresh clone. For questions that need the optional local model or for phone access over HTTPS, see the [Ask Heritage deployment guide](https://github.com/kalloldaskushol/digital-heritage-app/blob/main/docs/chatbot/CHATBOT_DEPLOYMENT_GUIDE.md).

## Build and test

From the Flutter folder, run the commands below to check the code, tests, translations, and bundled media.

```sh
flutter analyze
flutter test
dart run tool/check_localizations.dart
dart run tool/check_media_rights.dart
```

For device tests, get the device ID with `flutter devices`, then run `flutter test integration_test/app_test.dart -d <device-id>`.

With connected configuration in place, build the Android debug APK or web bundle.

```powershell
powershell -NoProfile -File tool/run_connected.ps1 -Action apk
powershell -NoProfile -File tool/run_connected.ps1 -Action web
```

The APK is saved to `build/app/outputs/flutter-apk/app-debug.apk`. Web output goes to `build/web/`. Run `node tool/serve_web.mjs 5001` to preview the web build locally.

## Repository layout

| Path | Contents |
| --- | --- |
| [`lib/features/`](lib/features/) | Citizen, Admin, and Super Admin screens |
| [`lib/core/`](lib/core/) and [`lib/data/`](lib/data/) | Shared UI, app state, repositories, and backend access |
| [`lib/l10n/`](lib/l10n/) and [`assets/`](assets/) | English and Bangla strings, fonts, photos, and fixtures |
| [`test/`](test/) and [`integration_test/`](integration_test/) | Unit, widget, screenshot, and device tests |
| [`tool/`](tool/) | Build, launch, and verification scripts |

## Pilot release and contributions

Approval certificates document a decision within the pilot. Before public distribution, resolve prototype-only photos in the [media register](assets/data/heritage_images.json) and run `dart run tool/check_media_rights.dart --release`.

See [Repository Guidelines](AGENTS.md) for how to contribute and [development history](https://github.com/kalloldaskushol/digital-heritage-ecosystem/blob/d568b65d9b30dcc17d3f1dc0c221869597ab6e29/README.md) for earlier verification notes.
