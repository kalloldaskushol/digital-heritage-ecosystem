# Repository Guidelines

## Project Structure

This repository contains the Digital Heritage Ecosystem Flutter app for Android and web. `lib/main.dart` starts the app, and `lib/app.dart` defines its routes. Put screen changes under `lib/features/`, shared theme code in `lib/core/`, and repository or data changes in `lib/data/`. Localized strings live in `lib/l10n/`. Bundled fixtures, fonts, and photos are under `assets/`. Tests live in `test/` and `integration_test/`, while build and verification helpers live in `tool/`.

## Build, Test, and Development Commands

- `flutter pub get` installs the project's Dart dependencies.
- `flutter run -d web-server` starts the local fixture app for browser review.
- Select **Digital Heritage - Hosted Pilot** and press **F5** to start the connected web app with the standalone chatbot from its sibling repository.
- `node --test tool/start_ask_heritage.test.mjs` checks the shared VS Code launch wiring.
- `flutter analyze` checks the code against the rules in `analysis_options.yaml`.
- `flutter test` runs the unit, widget, and screenshot tests.
- `powershell -File tool/run_connected.ps1 -Action apk` builds an Android debug APK using the sibling Next.js project's public Supabase configuration.

## Coding Style and Localization

Use `dart format` on edited Dart files. Dart uses two-space indentation, `snake_case` filenames, `UpperCamelCase` types, and `lowerCamelCase` variables and methods. Reuse shared widgets and typed repositories. For user-facing copy, update both `lib/l10n/app_en.arb` and `lib/l10n/app_bn.arb`, then run `flutter gen-l10n` and `dart run tool/check_localizations.dart`.

## Testing

Name tests `*_test.dart`. Run a focused suite with `flutter test test/publication_workflow_test.dart`. Cover changed behavior with local fixtures. For UI changes, check English and Bangla at narrow phone and wide layouts, and review changes to `test/goldens/` before updating screenshots. Run device flows with `flutter test integration_test/app_test.dart -d <device-id>`.

## Commits and Pull Requests

Use short, imperative commit subjects such as `Place Admin dashboard totals side by side`. Keep commits focused. In a pull request, describe the behavior change and the checks you ran. Link a related issue when available, and attach before-and-after screenshots for visible changes.

## Configuration

Use a Supabase publishable key for client builds. Keep local `.env` files, server credentials, and generated `build/` output out of Git. Use local fixtures for routine tests and reserve the hosted pilot for intentional testing.
