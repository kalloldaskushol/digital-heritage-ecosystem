# One-time cloud setup

## Codex Cloud: coding and checks while the laptop is off

1. In Codex start a new task with **Work in > Cloud > Select environment > Create environment**.
2. Select `kalloldaskushol/digital-heritage-ecosystem`. Connect/authorize GitHub for this private repository if requested.
3. Give the environment this setup prompt:

> Prepare this repository for Flutter development. Follow AGENTS.md. Install Git, Node.js 24 and Java 17 if missing. Run `bash scripts/cloud/setup.sh --with-reference`. Install Playwright Chromium with its Linux dependencies for visual comparisons. Keep both lockfiles and the pinned Flutter 3.47.9 SDK commit. Run `bash scripts/cloud/check.sh` and a private Flutter web build. Check available disk and Android/KVM support before installing an emulator. Do not change either application to hide failed setup checks. Report every failed/not-run check. Do not begin Part 4B during environment setup. Do not publish any app or media publicly.

4. Review the actual setup results. Resolve missing access/tools and failed checks before **Publish**.
5. Start a new Cloud task in the published environment, then send:

> Implement Part 4B from NEXT_TASK.md. Modify Flutter only, use the frozen bilingual Next.js app as the design reference, preserve prior work, verify both languages and deliver a private debug APK. Keep all changes as local previews. Stop for visual review after these two screens.

This is a new remote workspace. Local files/processes are not automatically transferred, and this current local chat is not automatically converted into a cloud task. Once the remote task has started, Codex Cloud can continue while the laptop is asleep.

Official instructions: https://learn.chatgpt.com/docs/environments/cloud-environments

## Network and resources

Allow the project's package/download hosts as needed: `github.com`, `raw.githubusercontent.com`, `codeload.github.com`, `storage.googleapis.com`, `pub.dev`, `registry.npmjs.org`, `dl.google.com`, `maven.google.com`, `dl.google.com`, `repo.maven.apache.org`, `plugins.gradle.org`, `plugins-artifacts.gradle.org`, `services.gradle.org`, `downloads.gradle.org` and required redirected download hosts. Allowlisting a host does not supply credentials.

Flutter is cloned from the verified official 3.47.9 tag/commit rather than assuming an archive URL exists. Source-based installation still downloads Flutter/Dart engine artifacts and Pub packages; verify those downloads in the actual environment. Do not silently upgrade the SDK or dependency lockfile.

Flutter, Node dependencies, Android SDK/NDK, Gradle and emulator images can exceed small cloud disks. Run `df -h` and review capacity. Do not delete user/project data to make room. If Codex lacks Android capacity, use the manual GitHub-hosted build below; coding can remain in Codex Cloud. Native emulator tests require a suitable runner and are not implied by a successful APK build.

## Private GitHub build and download

The repository's workflow **Flutter private cloud checks and build** is `workflow_dispatch` only: pushing code does not start it. It requires no app signing secret and performs no deployment.

1. Open the repository's **Actions** tab and select the workflow.
2. Review your account's Actions quota/billing, then choose **Run workflow** on the desired branch.
3. Leave native integration unchecked for an initial toolchain trial, or enable it for the API 36 test run on a suitable runner. An unchecked integration test is NOT RUN, not passed.
4. Review test/build logs. Download the private `digital-heritage-private-review` artifact after success for `app-debug.apk` and the web review build. Failure artifacts can include golden differences/logs for diagnosis.
5. The workflow rebuilds `lib/main.dart` after any integration test, so the delivered APK is the application, not the test harness.

GitHub-hosted jobs run independently of the laptop but use the account's Actions allowance; nothing is started automatically by this preparation.

## Local commands inside a prepared cloud workspace

```bash
source .cloud-tools/env.sh
bash scripts/cloud/check.sh
cd digital-heritage-flutter
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
cd ..
bash scripts/cloud/android.sh
cd digital-heritage-flutter
flutter build apk --debug --target lib/main.dart
```

For visual comparison, build/start the reference on 3001 and serve Flutter web on 5001 using the existing scripts. Keep previews private. The inherited `verify_part_*.mjs` scripts need old Windows backup artifacts that were intentionally excluded; use current check commands instead.
