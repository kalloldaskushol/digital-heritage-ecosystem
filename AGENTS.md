# Digital Heritage Ecosystem: cloud workspace

## Scope and protected source

- Develop only `digital-heritage-flutter/`. It is the canonical application.
- `digital-heritage-app-bilingual/` is a frozen design/content/behavior reference. Do not edit its source, configuration, lockfile, photographs, tests or dictionaries. Installing its existing dependencies/building it for comparison is permitted; do not commit generated files.
- Do not redesign approved citizen screens. Preserve routes, record IDs, English/Bangla wording, real photographs, contain/cover behavior, fixtures, draft/bookmark formats and media classifications.
- `source-snapshot.json` records the initial byte-identical copy. Never rewrite its Next.js hashes to approve a reference change. `node scripts/cloud/check-reference.mjs` must pass.
- Both original Windows applications, Flutter backups, Stitch exports and master documents were deliberately not uploaded wholesale. Do not invent contents from unavailable local files.

## Current state and next task

- Completed: citizen Parts 1-3 and admin Part 4A (Dashboard, disconnected Review Queue, fictional Submission Review).
- Local Windows baseline: 506 unit/widget/golden tests, four API 36 integration tests, nine registered photographs (three cleared, six prototype-only), 1544 matched messages. These are prior local results, NOT a claim of Linux/cloud verification.
- The next approved design delivery is Part 4B: Heritage Records and Edit Record Preview. Read `NEXT_TASK.md`. No other admin/Super Admin screen is authorized by that brief.
- Keep all administrative changes as in-memory previews. No backend, authentication, permission grants, verification/publication changes, maps, real GPS, uploads or production release.

## Setup and checks

1. Read `CLOUD_SETUP.md`; run `bash scripts/cloud/setup.sh --with-reference` when preparing the Codex environment. It pins the existing Flutter 3.47.9 commit and retains lockfiles.
2. Source `.cloud-tools/env.sh` in later shells if Flutter is not on PATH.
3. Run `bash scripts/cloud/check.sh` for formatting, analysis, localization/media validation and all unit/widget/golden tests.
4. Web: `cd digital-heritage-flutter && flutter build web --release --no-web-resources-cdn --no-wasm-dry-run`.
5. Android: Java 17 and the Android SDK are needed. Run `bash scripts/cloud/android.sh`, then `flutter build apk --debug --target lib/main.dart` from the Flutter folder. Never hand off an integration-test APK as the app.
6. The manual GitHub Actions workflow can perform remote checks/builds and optionally API 36 emulator integration. It never publishes the application. Check quota before manually starting it.
7. Run the reference hash check again and inspect `git diff` before committing.

## Verification honesty

- Do not claim a cloud check ran based on a local log. Actually execute and report each result or its blocker.
- Never regenerate goldens to hide mismatches. Linux rasterization can differ from Windows; inspect and report differences before changing any approved baseline.
- The Flutter `tool/verify_part_*.mjs` scripts audit old Windows backup/build evidence which is intentionally excluded. Do not run them as cloud verification or fabricate their missing files.
- Existing browser comparison scripts use ports 3001 (reference) and 5001 (Flutter). Install Playwright Chromium/dependencies when needed; use isolated browser state, never user credentials/storage.
- If an emulator is unavailable (disk/KVM/resources), report native integration as NOT RUN. Do not count widget tests as native integration. Use a suitable remote runner or obtain user direction.
- Media release validation MUST remain blocked while six prototype-only assets remain. Do not remove/skip the guard, upgrade rights statuses or make public previews/releases.
- User-entered data and review notes remain literal across language changes. Preserve corruption-recovery semantics and do not change storage keys.
