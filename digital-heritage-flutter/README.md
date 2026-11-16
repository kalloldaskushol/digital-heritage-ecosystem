# Digital Heritage Ecosystem — Flutter prototype

Android-first bilingual Flutter migration of the Sylhet pilot. Parts 1–3 cover Explore, Places, Food, Culture, six dossiers, Add, Image Credits and the citizen workspace. Part 4A adds the disconnected Admin Dashboard, Review Queue and fictional Submission Review preview. The two Next.js applications and all Stitch exports remain unchanged; `digital-heritage-app-bilingual` is the current design/content reference.

## Language and local state

- Choose বাংলা or English immediately on cold launch/full web reload. No custom splash, timed sequence, or stored language preference is used.
- The shared footer changes language on the current route without replacing the router or clearing screen state. User edits and restored drafts stay literal.
- ARB files and Flutter-generated typed messages live in `lib/l10n/`; `tool/sync_bilingual_reference.mjs` is a one-way reference importer, not a runtime dependency.
- Both languages are searchable regardless of the selected display language. Bangla wording remains a review draft.
- Invalid saved JSON is preserved. Autosave does not replace it; manual Save Offline Draft or Reset is an explicit replacement action. Storage failures are reported rather than claiming success.
- OS file-selection cancellation/unsupported selection leaves existing attachments untouched. Attachments are memory-only and limited to three.
- All citizen vaults share local bookmarks under `digital-heritage-saved-heritage-v1`, using `{version: 1, ids: [...]}` with language-independent IDs. Late restores merge early user changes; failed storage keeps the session usable. Reads do not delete corrupt stored values; an explicit bookmark change replaces them.
- Dossiers are an immutable, ID-keyed collection of typed place, food and culture records. Related records navigate only when a migrated dossier exists; Seng Kut Snem and Jaintapur Rajbari still show later-step feedback. No missing chronology or coordinates are invented.

## Prototype boundaries

- All heritage descriptions are non-authoritative fixture data.
- There is no backend, authentication, map provider, database, real GPS, upload, or publication workflow.
- Contribution drafts are stored locally under `digital-heritage-contribution-draft-v1`; attachments remain in memory only.
- Six photographs are prototype-only and block a public production release.

## Routes

- `/` Explore
- `/places` Places Vault
- `/places/prithimpasha-zamindar-bari` source-reviewed prototype dossier
- `/places/shah-jalal-dargah-complex`
- `/places/ali-amjad-clock-keane-bridge`
- `/places/irabati-panthashala` (no coordinate-copy control: coordinates remain unconfirmed)
- `/food` and `/food/gopal-mishty-ghor-sylhet` (Under Review candidate)
- `/culture` and `/culture/sylheti-dhamail` (Source Review Pending)
- `/add` and `/add?mode=report` local contribution flow
- `/image-credits` media register
- `/registry` Saved Heritage: shared device bookmarks, bilingual search, category filters and removal
- `/my-submissions` the actual local draft, read-only summary and editing handoff (no fabricated submissions)
- `/submission-status` disconnected tracking and a separately labelled illustrative review/publication journey
- `/profile` citizen workspace links, with no invented identity or account statistics
- `/auth` in-memory Sign In/Register validation previews; no authentication occurs
- `/request-admin` in-memory request/summary preview; no request is sent and no permissions change
- `/admin` disconnected Admin Dashboard, with unavailable counts and no assigned scope
- `/admin/review-queue` disconnected queue; `?preview=samples` explicitly opens three illustrative examples
- `/admin/review-queue/example-place`, `/example-food` and `/example-culture` fictional review examples, not citizen submissions

Both `/places/jaintapur-megalithic-tombs` and `/places/jaintiapur-megalithic-tombs` redirect to the canonical dossier. Unknown URLs use a branded fallback. Native review deep links use `digitalheritage://app/add?mode=report` (or another migrated path).

## Local review

```powershell
flutter pub get
flutter gen-l10n
flutter run -d emulator-5554
# Alternative browser review:
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
node tool/serve_web.mjs 5001
```

Review URL: `http://localhost:5001`. The Next.js reference stays on port 3001. API 36 AVD: `Digital_Heritage_API_36` (Pixel 7, Google APIs x86_64). The debug APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`; it is for private prototype review, not public distribution.

## Verification

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/check_localizations.dart
dart run tool/check_media_rights.dart
dart run tool/check_media_rights.dart --release # expected to fail
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
flutter build apk --debug
flutter test integration_test/app_test.dart -d emulator-5554
# Rebuild the normal APK after integration_test replaces the test target.
flutter build apk --debug --target lib/main.dart
```

Verified toolchain: Flutter 3.47.9 / Dart 3.13.7, Java 17, Android API 36. Existing package versions were retained apart from SDK-required localization dependencies/transitive compatibility updates.

`tool/capture_parity.mjs --full` captures both apps in isolated Playwright browsers at 390, 540, 820 and 1280 pixels, in both languages; mobile captures include top/middle/bottom. It uses the reference app's already-installed Playwright package, without editing that app. `tool/smoke_bilingual_web.mjs` checks real reloads, deep URLs and redirects. Widget tests additionally cover 320px and 130%/200% text. Goldens are regression candidates for review, not a claim of teacher approval or exact cross-renderer pixel equality.

For Part 2 use `node tool/capture_parity.mjs --part2 --full`, `node tool/smoke_part_two.mjs`, and `node tool/verify_part_two.mjs`. Part 2 captures/logs are separate from the preserved Part 1 evidence. The 38 existing Part 1 goldens are unchanged; 36 additional Part 2 regression captures cover both languages, mobile top/middle/bottom and representative wider layouts. The full suite includes 233 unit/widget/golden tests plus two Android integration tests. Android file cancellation and launcher failure are injected at the platform boundary in integration tests; local storage and navigation run on the actual API 36 emulator.

Before edits, 121 source/asset/configuration files were backed up to the sibling `digital-heritage-flutter-backup-20261103-213134`, with SHA-256 manifests. The pre-migration baseline had 17 golden mismatches after refreshing stale SDK package metadata; those were not treated as approved visual references.

Before Part 2, 162 Flutter source/asset/configuration files were copied to `digital-heritage-flutter-backup-part2-20261112-210348`, with source and Next.js-reference SHA-256 manifests. All nine photographs and their rights classifications are retained.

## Part 3 citizen workspace

The six citizen routes above reuse the existing repository, nine photographs, bilingual dictionaries, bookmark key and contribution draft format. The registry projects the seven savable pilot records, rather than creating another record collection. Seng Kut Snem remains a deferred dossier.

Draft reads do not create or replace a draft. Successful Add saves refresh the workspace; corrupt/unavailable storage has a distinct recoverable notice. Draft titles, landmarks, descriptions and bearer names remain literal user input in both languages. Attachments are not restored from drafts. Continuing editing replaces the workspace route instead of stacking a second stale Add form.

The status preview is not linked to the saved draft: review outcomes are alternatives, approval is separate from publication, and no tracking IDs, reviewers, dates or decisions are invented. Profile is navigation-only. Account inputs stay in screen memory and are cleared after a valid simulated action or mode change. Language changes retain inputs and validation; leaving through workspace navigation discards form previews. Admin scope is limited to Sylhet Sadar/Jaintiapur in Sylhet and Kulaura in Moulvibazar; changing district clears the dependent upazila. Experience & Motivation is intentionally absent. Nothing is sent, authenticated, granted or published.

Part 3 verification commands:

```powershell
node tool/capture_parity.mjs --part3 --full
node tool/smoke_part_three.mjs
node tool/verify_part_three.mjs
```

Part 3 evidence lives in `build/parity-part3/` and `build/part3-*.log`. All 74 pre-existing goldens remain unchanged; 50 additional regression candidates cover the six screens in both languages, mobile top/middle/bottom, wider layouts, populated collections/drafts and alternate form/workflow views. They are review artifacts, not a claim of exact cross-renderer pixel equality or user approval. The current suite has 370 unit/widget/golden tests and three Android integration tests; browser smoke checks use fresh isolated Chromium and UI-only setup, not the user's browser or stored data.

Before Part 3, 276 Flutter files were backed up to sibling `digital-heritage-flutter-backup-part3-20261112-222830`, together with a hash manifest for 363 Next.js reference files. No existing golden was regenerated to hide a difference.

Beyond the three Part 4A screens below, administrative workspaces, maps, real account access and server services remain deferred. Unmigrated Admin/Super Admin links show localized later-step feedback instead of opening broken routes. No content verification or media permission status is upgraded by this migration.

## Part 4A administrative review preview

Profile's Admin Workspace Preview opens `/admin`; this is navigation, not an access grant. The shared administrative chrome uses a mobile menu and a 240px desktop sidebar. Citizen navigation and layouts are unchanged. Other administrative destinations remain localized later-step feedback.

The dashboard is disconnected: there are no invented users, assigned areas, live counts, activity events or permissions. Its Review Queue starts disconnected too. Only an explicit **View illustrative samples** action enables the three example place/food/culture contributions. English/Bangla search, pillar/status/area filters and clear/empty states operate on those immutable examples. Specific upazila filters do not fabricate locally assigned samples.

`assets/data/admin_review_preview.json` is separate from citizen fixtures. `AdminReviewRepository` and its fixture implementation decode typed examples with `ILLUSTRATIVE_WORKFLOW_ONLY` and `NON_AUTHORITATIVE_PROTOTYPE` invariants. No administrative screen reads or writes citizen drafts/bookmarks. The one-way importer copies the reference examples without modifying either Next.js app.

Submission Review provides photo/audio **placeholder disclosures**, not documentary evidence, an optional checklist, literal reviewer notes and approve/request-changes/reject previews. Request Changes and Reject require a nonblank reason. Confirmation is cancellable; confirming creates an immutable in-memory result snapshot only. Editing restores the same notes/checks; language switches retain them. Leaving/reloading discards the preview. Original example statuses, citizen submissions, heritage verification, publication and permissions never change. Unknown example URLs have an accessible unavailable state and a safe queue link.

Part 4A verification commands:

```powershell
node tool/capture_parity.mjs --part4a --full
node tool/smoke_part_four_a.mjs
node tool/verify_part_four_a.mjs
```

Evidence lives in `build/parity-part4a/` and `build/part4a-*.log`. The existing 124 golden files remain unchanged; 42 additional Part 4A regression candidates cover both languages, mobile top/middle/bottom, representative wider layouts, menu/evidence/confirmation dialogs and all three decision outcomes. These captures support visual review, not a claim of exact cross-renderer pixel equality or user approval. Automated layouts additionally cover 320px, 130%/200% text, keyboard insets and desktop scaling.

The full suite has 506 unit/widget/golden tests and four Android integration tests. The new integration flow runs on the actual API 36 emulator and checks native back, evidence cancellation, required reasons, Bangla switching, decision confirmation and unchanged raw citizen storage. Isolated browser smoke checks verify reloads, direct/query routes, search preservation, evidence/decision dialogs and no non-GET submissions. Builds and prototype media checks pass; the public-release media check remains intentionally blocked by six prototype-only photographs.

Before Part 4A, 255 Flutter source/asset/configuration/test files were backed up to sibling `digital-heritage-flutter-backup-part4a-20261116-145938`, with SHA-256 manifests for that baseline and 363 Next.js reference files. The verifier also checks that all nine photographs, citizen fixture data, media metadata and all pre-existing goldens retain their baseline hashes.
