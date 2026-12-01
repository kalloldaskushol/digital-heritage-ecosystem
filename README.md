# Digital Heritage Ecosystem — Flutter prototype

## Staff certificate downloads

Open **Approved certificates** in the Admin dashboard or Super Admin Overview. With backend migration 015 applied, the approving Admin can open certificates in their current review area, and verified active Super Admins can open them across areas. The applicant still uses **My Submissions → Submission Details**.

## Local Admin and build cleanup — 1 December 2026

- Old Admin preview links now open the protected dashboard, review, or record directory. Live record and revision links keep their selection. The tests cover the redirects in English and Bangla, with and without a backend connection.
- On Windows, `tool/run_connected.ps1 -Action apk` shows native build warnings and fails when Flutter returns a nonzero exit code. Run `powershell -NoProfile -ExecutionPolicy Bypass -File tool/test_run_connected.ps1` to check warning and failure handling with a local test executable.

## Automatic approval publication and private certificates — local, 1 December 2026

- The configured/connected app now reads Explore, Places/Food/Culture vaults, saved published records and UUID dossiers from the public Supabase catalog. English/Bangla search, canonical pilot-area filters and cursor pages use backend data. Loading/failure/empty states are explicit: bundled samples never fill a live error or empty result. The no-backend sample preview remains unchanged. Private evidence is **not** promoted to public photography; new public cards use a labelled placeholder.
- Admin approval confirms which public fields will be published, retains the existing scoped review command, and refreshes the public catalog after success. The backend transaction creates one approved public snapshot and one certificate outbox job. Private notes, personal information and evidence remain private. Record editing remains permission-protected and creates private revisions, not automatic public updates. Published approval is still not official heritage verification.
- Approved Submission Details shows PDF preparation/retry status and an applicant-only **Download Approval Certificate** action once ready. Names, record title/ID and date come from the immutable approval-time snapshot. A failed renderer/upload retries in the server worker, without asking the Admin to approve again. Downloads recheck the current owner and validate the private path, size, PDF header and SHA-256. Web explicitly downloads a blob; Android uses the system Save document dialog without broad storage permissions.
- Shared-backend prerequisite: migration `20261201001300_public_catalog_and_certificates.sql`, its private certificate Storage setup, and a running server-only PDF worker/scheduler. None were deployed to the hosted pilot here. See the backend sibling README for the local worker and separate rollout prerequisites. Until configured, live catalog failures are shown honestly rather than presenting samples as published records.
- Older approvals remain unpublished and show that a separate publication decision is needed; no automatic backfill or certificate is invented. The backend's read-only `supabase/reports/legacy_publication_candidates.sql` reports those records. Existing fixture classifications and media rights are unchanged.
- Feature tests: `flutter test test/publication_workflow_test.dart` exercises approval through public navigation and applicant download in both languages, all three vaults, filtering, pagination, saved records, certificate ownership/error states, legacy behavior and 320–1280 px layouts at 200% text. Sixteen new phone/desktop snapshots are separate from the unchanged sample-preview references. Related Admin snapshots update publication wording; their tests now wait for SVG decoding instead of capturing empty icons.
- Final local verification: **1,304 Flutter tests passed** with `flutter test --concurrency=2`, including 344 active snapshot comparisons and 39 new feature tests. Twelve reviewed connected-Admin baselines changed and sixteen publication baselines were added; the two previously changed Video snapshots were not overwritten. Analysis, formatting of all 137 project Dart files, 1,930-message localization validation, prototype media rights, connected web release build and debug APK build passed. Release media validation intentionally remains blocked by six prototype-only images. The initial unconstrained parallel run hit an image-decoder resource error; the complete reduced-parallelism rerun passed without changing production code to hide it.
- Manual acceptance still needed: a real Android Save/cancel/reopen, actual hosted Auth/Storage downloads, deployed Edge/cron retries and real concurrent worker sessions. A successful local build or widget test is not hosted deployment.

## Private video evidence — local implementation, 30 November 2026

- Flutter Add now selects MP4/WebM alongside photos and audio. The existing combined limit is three files, 5 MiB per file. Selecting a file alone never uploads it: save an account draft, describe the evidence, attest private-sharing permission, then explicitly upload.
- Citizens and scoped Admin reviewers can open private video evidence and play/pause it. Authenticated downloads retain checksum/container checks; no public/signed media URL is generated. Web playback uses a disposable in-memory blob. Android playback uses app-private temporary cache, deleted on disposal (a terminated process can leave OS-cleanable cache). Files remain UNVALIDATED and prototype-only, not approved for publication. Device/browser codecs vary; MOV/AVI/MKV are not accepted.
- Requires shared backend migration `20261130001200_private_video_evidence.sql`. It widens the reservation/table/private-bucket MIME allowlists only, retaining size/count budgets, ownership, scoped evidence access, audit and review decisions. No hosted deployment is included.
- Next.js UI remains unchanged. Actual hosted upload/playback and Android-device playback need separate acceptance after deployment.
- Local checks: 1,265 Flutter tests and 148 SQL tests passed; Flutter analysis, format, 1,890-message localization coverage, prototype media rights, connected web release build and debug APK build passed. Only the two reviewed English/Bangla Add-middle snapshots were updated for the Video option. Player controls use a test controller in widget tests, not a real codec/device.

## Phase 4 browser acceptance - local, 29 November 2026

- `node tool/smoke_super_admin.mjs` passed against a freshly built app and an ephemeral SQL-backed loopback fixture in the backend sibling. It runs real migrations and permission/command SQL with synthetic Auth/HTTP transport, not hosted Supabase. Browser traffic is blocked outside loopback and the intercepted reserved `.invalid` alias; no project credentials are used.
- Reproduce: build with `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --dart-define=SUPABASE_URL=https://phase4-local.invalid --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_local_fixture_only`, start `node tool/serve_web.mjs 5024`, then run the smoke command. Do not use `run_connected.ps1` for this fixture: that script deliberately selects hosted HTTPS configuration.
- Browser results: Sylhet district 2 registered/14 pending, Jaintiapur 1/13, and district restoration all matched independent SQL; all per-area bars, including successful zeros, matched. People pagination returned 10 then 6. Name/email search and home/unset filters passed. Grant, update and suspend created exactly three audit entries while leaving home and citizen status unchanged. A regular Admin was denied on both screens and by the backend. No browser errors or external requests occurred. Screenshots/results are in ignored `build/phase4-browser/`.
- The browser exposed two real sign-in defects, now fixed with six added tests: the replaying Supabase Auth stream repeatedly invalidated its own subscriber, and Super Admin destinations were missing from the safe Continue allowlist. A stable event-epoch provider prevents the subscription loop without losing sign-out updates. Only the two canonical Super Admin paths were added to the allowlist; query/fragment preservation and external/unknown-path rejection are tested. Screen/backend authorization is unchanged.
- Final verification after these fixes: 1,251 Flutter tests passed, analysis is clean, the web release build passed, and the backend SQL suite passed 141 tests. No golden baselines were changed for the browser fixes. The prepared catalog-only hosted check is `../digital-heritage-app-bilingual/supabase/checks/home_and_super_admin_workspace.sql`; it was tested locally, not run on hosted Supabase.
- Local commits include the previously uncommitted Phase 1-3 foundations required by Phase 4. Hosted data/deployment, pushes, real Supabase Auth/PostgREST concurrency and Android acceptance remain separate.

## Super Admin simplification Phase 4 - local only, 29 November 2026

- The connected Super Admin workspace now has two screens: `/super-admin` (Overview) and `/super-admin/people` (People & Admin Access). Both require a verified active Super Admin on the server; a missing backend, denied request, loading state or error never becomes sample data or a fabricated zero.
- Overview reuses the enabled pilot Division > District > Upazila picker. A selected district shows two horizontal bars for each enabled Upazila; selecting one Upazila shows its two bars. Bars and totals have exact English/Bangla count labels and accessible descriptions. Registry rows count once, including unpublished candidates. Pending includes all SUBMITTED/UNDER_REVIEW submissions by submission area, including the Super Admin's own. The existing Review Queue self-review restriction is unchanged.
- People loads ten accounts per server page, with name/email search, a home-area filter and Area not set. Selecting a person keeps directory filters/page state and uses `?person=UUID`. Home Upazila is separate from actual Admin area assignments. An assignment starts with no area or permissions selected; home area never implies Admin access. Existing grants can be explicitly selected for update or suspension.
- Access changes still call unchanged backend migration 007, with a required literal reason, explicit confirmation, current account version, exact permissions and stable retry key. Uncertain responses lock the proposal until a same-key retry; conflicts require reloading current access. Ineligible accounts and unsupported legacy permissions cannot be silently overridden. Server eligibility and append-only audit remain authoritative.
- Shared-backend [migration 011](../digital-heritage-app-bilingual/supabase/migrations/20261129001100_super_admin_workspace.sql) must follow 010 before connected hosted use. It adds three protected read RPCs and no new table or assignment. This delivery does not deploy either migration, repair hosted history, or alter Next.js UI.
- Retired `/super-admin/requests`, `/requests/:id`, `/administrators` and `/administrators/:id` links redirect to People. Valid account UUIDs preserve person selection, unrelated query parameters and fragments; demo slugs never become real identities. The old sample request/access screens and 42 obsolete snapshots are retired. Copies are retained in ignored `build/phase4-visual-review/before/goldens`.
- Local coverage is in `test/super_admin_repository_test.dart`, `test/super_admin_workspace_test.dart` and backend `supabase/tests/super-admin-workspace.test.mjs`. The new 22 English/Bangla top/middle/bottom, single-Upazila and confirmation snapshots were visually reviewed. All 306 other active snapshots match their Phase 3 working-tree copies exactly. Layout tests cover 320/540/820/1280px, 130%/200% text, and keyboard-safe editing. Snapshot inventory and contact sheets are in ignored `build/phase4-visual-review/`.
- Final local results: 1,245 Flutter tests passed (including 328 active golden snapshots), 137 complete backend SQL tests passed, and the eight new SQL tests also passed through `npm run test:super-admin-workspace`. Analysis reported no issues; formatting changed nothing on the final check; all 1,880 localized messages matched. Prototype media validation passed for nine photos; release mode intentionally failed for six prototype-only photos. Updated browser smoke/capture helpers were syntax-checked only, not executed against a running browser in this phase.
- Real-account hosted RPC/assignment acceptance, Android device back/keyboard behavior, screen-reader use and a live two-account conflict check remain manual. Widget fixtures and disposable SQL do not prove these external outcomes. Existing local-only work from Phases 1-3 is preserved; nothing is pushed or committed by this phase.

## Admin simplification Phase 3 - local only, 29 November 2026

- The connected `/admin` now contains the existing live database totals and Review Queue together. The queue retains its page-level title/pillar/status/area filters and ten-item cursor pagination. Returning from a pushed submission review refreshes both totals and the current queue page without discarding its filters or cursor.
- Submission Review keeps `/admin/review-queue/:id`, existing private evidence checks, literal feedback, explicit confirmations, and approval/rejection/correction commands. Approval and candidate creation are unchanged. Review-only Admins can use their permitted aggregate and queue; they do not gain record maintenance access.
- `/admin/heritage-records` hosts the authorized directory plus its selected record, revision history and editor. Selection uses `?record=UUID`, historical views add `&version=N`, and editing adds `&edit=1` (always the latest revision). Wide layouts show directory and selection together; narrow layouts keep the directory state while showing the selection. Saving refreshes the directory and history. The existing `records.maintain` backend checks, immutable revisions, retry/conflict safeguards and publication boundaries are unchanged.
- Old `/admin/review-queue` links redirect to `/admin`. Old `/admin/heritage-records/:id` and `/:id/edit` links redirect to the matching selection, keeping view revisions and unrelated query parameters. Old Media Library/Detail URLs return to `/admin`; their standalone Dart screens and 36 obsolete snapshots are retired. Saved working-tree snapshot copies are available in ignored `build/phase3-visual-review/before/goldens`. Photo attribution/rights data and evidence inside Submission Review remain available.
- The explicitly labelled sample source remains separate from connected data. Legacy demo record links open `source=demo` within the records workspace; no samples are uploaded or used to fill an empty/denied live response. The Admin menu now has only Dashboard & Review Queue and Heritage Records. Super Admin screens are not consolidated in Phase 3.
- Phone editor actions stay above the keyboard. On short enlarged-text layouts they scroll within a bounded action area; the secondary header strip collapses while the keyboard is open. Confirmation content, including its title/actions, can scroll at 200% text size.
- Reproduce local UI checks with `flutter analyze`, `flutter test`, `dart run tool/check_localizations.dart`, and `dart run tool/check_media_rights.dart`. New coverage is in `test/admin_consolidation_test.dart` and `test/admin_workspace_routes_test.dart`; existing connected review, records and counter tests also verify approval return, permissions, revisions and saves. `integration_test/app_test.dart` replaces the retired media flow with redirects. Device integration and a real-account acceptance pass must be run separately; no such result is implied by widget mocks.
- Visual review compares against the saved Phase 2 working tree, not Git HEAD: 69 expected Admin baselines updated, 20 connected-screen top/bottom baselines added, 36 retired media snapshots removed, and 259 existing images unchanged (including Citizen and Super Admin). Contact sheets and the exact inventory are in ignored `build/phase3-visual-review/`. Historical delivery notes below describe the app at their original date, not current navigation.
- Final local verification: all 1,222 Flutter unit/widget/golden tests passed, including 348 active snapshot comparisons. Formatting (114 Dart files) and analysis pass; 1,825 English/Bangla localization messages match. The shared backend's dashboard-count, records and submission SQL regressions pass all 83 tests in disposable PGlite databases. Prototype media validation passes for nine images; release mode intentionally exits 1 for the six prototype-only images. No device integration, new browser smoke run, or real-account hosted acceptance result is claimed for this phase.
- No backend migrations, hosted changes, Next.js changes, deployment, commit or push are included. Phase 4 Super Admin work remains deferred.

## Citizen simplification Phase 2 - local only, 29 November 2026

- Configured Signup requires an enabled pilot home Upazila through the shared Division -> District -> Upazila picker, loaded anonymously. Location failures have a bilingual retry action. Account fields and selected IDs survive language switching. Older accounts still sign in without a home area.
- Profile reads the saved area through the Phase 1 repository, shows `Area not set` only for a successful null, and offers explicit save/cancel actions. It reloads from the repository on reopening; errors never invent an unset area. Only the profile changes, never Admin grants. This requires local backend migration 010; this delivery does not deploy it.
- Removed the citizen Admin-request form and its dead validation helpers. `/request-admin` now falls back to Profile. Removed the standalone Image Credits screen and all UI links; `/image-credits` falls back to Explore. Photograph info controls open local attribution sheets containing the existing creator, license, source, modification and rights metadata. The nine-image register and production-rights blocking remain intact. Admin Media Library and record/review workflows are not consolidated in this phase.
- The existing logo appears during real initialization, without a timer or splash route, then yields immediately to the unchanged language flow. Web shows the same logo before the Flutter first frame. Retryable startup failures do not expose configuration details. Requested paths/query parameters remain intact; the existing branded native Android launch theme is retained.
- Run `flutter test test/citizen_simplification_test.dart`, `flutter analyze`, `dart run tool/check_localizations.dart`, and `dart run tool/check_media_rights.dart`. The new tests capture both forms at 320/390/540/820/1280px under ignored `build/phase2-review/`, and exercise enlarged text/keyboard, validation, retry, locale retention, reopening, retired links, attribution and startup. Local SQL/auth: `npm run test:home-upazila` in the shared-backend repo. No hosted or real-account writes are part of these checks.
- After `flutter build web --release`, `node tool/serve_web.mjs 5016` and `node tool/smoke_phase_two.mjs` check startup/reload/deep-link handling and retirement/attribution in a fresh browser against the unconfigured local build. Real email confirmation, connected device restart persistence and Android cold-start/deep-link acceptance remain manual checks.

### Phase 2 visual review completed locally

- Reviewed all 91 original mismatches: 35 Media Library/Detail snapshots and 56 other Admin/Super Admin snapshots. They reflect photo attribution and removal of the shared Credits link, not Admin consolidation. Removing the 56px footer link/gap also changes proportional middle/bottom scroll positions and the background behind dialogs; this explains large pixel-difference percentages without changes to card geometry.
- The full visual run found 117 additional expected changes on the citizen and earlier record/review screens. Approved changes include required Signup home-area support, Profile's retired Admin-request card, removed Credits navigation, and attribution attached to photos. Existing headers, floating navigation geometry, image crops, descriptions and Admin workflows were retained.
- Updated only the 208 reviewed baseline cases, using exact test-name filters. Another 132 original baselines remain byte-for-byte unchanged. Removed 14 retired Credits/Admin-request baselines and replaced their screen coverage with English/Bangla redirect checks. Added 24 reviewed snapshots for connected Signup and Profile at 390/540/820/1280px, saved Profile areas, lookup errors, attribution sheets, the intentional loading splash, and the ready language selector. There are now 364 active snapshot images.
- Fixed attribution controls overlapping Food bookmarks and Saved removal buttons. Culture cards and the Dhamail hero now let taps pass through decorative gradients. A small related thumbnail remains visible and is itself the attribution target. The attribution Close button is localized. Startup uses the bundled English/Bengali fonts.
- All visual suites now load the same bundled fonts, including Material icons, await local data and decoded photos, and reject accidental startup/spinner frames. Fixed elapsed-time guesses were removed from the citizen capture helper. Deliberately delayed initialization is tested separately; the requested deep link/query survives the logo-to-language transition. These helpers do not replace loading frames with page baselines.
- Actual final checks: `flutter test --reporter expanded` passed **1,239 tests**, including **364 snapshot comparisons**, in 3m21s without `--update-goldens`. `flutter analyze` found no issues. Formatting checked 112 Dart files with no changes. Localization passed with 1,823 matched messages; prototype media rights passed with nine images. Release media validation intentionally exits 1 while six prototype-only photographs remain. No Flutter tests are still failing.
- Before/after images, every reviewed pair, SHA-256 audit and logs are local ignored artifacts under `build/phase2-visual-review/`; open `index.html`. Representative phone-framed pairs are `comparison-en.png` and `comparison-bn.png`, with additional Food/Saved attribution comparisons. Native Android cold start, real email delivery and real-account restart persistence were not re-tested by this snapshot review. No backend, Next.js, hosted data, deployment, commit or push was changed. Phase 3 Admin consolidation has not started.

## Home Upazila foundation - local only, 29 November 2026

- Shared-backend migration `20261129001000_home_upazila.sql` adds an optional citizen home area. `AccountRepository.register` accepts the optional named `homeUpazilaId` and sends it in signup metadata before email confirmation; existing callers omit it. SQL validates the full enabled pilot hierarchy and stores the canonical selection. This area never grants or changes Admin powers.
- `PilotLocationRepository` reuses public `api.list_locations` before sign-in, with the same canonical IDs and bilingual names used by contributions. `pilotLocationRepositoryProvider` is wired for configured builds. Contribution/review/record callers keep their signed-in checks; `PilotLocation` remains re-exported from the contribution repository for compatibility.
- `HomeUpazilaRepository` uses session-owned `read_own_home_upazila` / `update_own_home_upazila` RPCs, guards account changes and returns typed data or safe errors. An explicit null means no home area; errors never fabricate an unset value. Previously selected disabled areas remain readable but are not selectable for a new update.
- **No visible Signup picker or Profile editor is added in Phase 1.** This is data/auth plumbing only. Existing screens, language flow, routes, Admin assignments and dashboard counters are unchanged. Neither repository has deployed this migration to the hosted pilot.
- Run `flutter test test/home_upazila_repository_test.dart test/account_home_transport_test.dart test/account_repository_test.dart test/connected_account_test.dart test/contribution_repository_test.dart` and `flutter analyze`. Dart SDK transport tests use loopback HTTP fixtures; the backend's `npm run test:home-upazila` also exercises migrated SQL and simulated confirmation/first sign-in. Real hosted email delivery, GoTrue/JWT validation and device acceptance remain unverified.

## Connected Admin dashboard totals - 29 November 2026

- `/admin` in a configured build now reads both live totals through the no-argument `api.read_admin_dashboard_counts()` RPC. This requires shared-backend migration `20261129000900_admin_dashboard_counts.sql` from the Next.js repository, after migrations 001-008. The migration is prepared and tested locally, **not deployed to hosted Supabase**. An older hosted backend shows a recoverable unavailable notice, never sample counts or assumed zeroes.
- **Registered heritage records** counts each registry row once in areas authorized for `contributions.review` or `records.maintain`, including unpublished candidates. Review-only access permits this aggregate without opening record details, revisions or edits. **Pending submissions** exactly matches the full Review Queue: SUBMITTED or UNDER_REVIEW, current review permission, assigned enabled pilot areas and no self-review. Existing Super Admin scope is retained. Counts are calculated in SQL, not from the ten-row queue page.
- Null means no authorized area for that metric; only a successful authorized zero displays 0. Loading, permission and error states are distinct. Totals refresh on return from pushed review routes and on dashboard re-entry, with a manual refresh action. English/Bangla labels and digits switch without resetting state or refetching. Sample dashboards and approval commands are unchanged.
- Local SQL tests use synthetic accounts and disposable PGlite databases; Flutter uses injected contract fixtures. Neither proves hosted JWT/PostgREST behavior, concurrent multi-session races or real-account totals. No hosted account, permission, submission or record is changed by these checks.
- Re-run `npm run test:admin-dashboard` in the shared-backend repository, then `flutter test test/admin_dashboard_repository_test.dart test/admin_dashboard_counts_test.dart` and the full Flutter suite here. Current connected captures are generated by `test/connected_review_visual_test.dart` under ignored `build/review-ui/`; existing sample goldens are not regenerated.

## Repository and development status

- Canonical Flutter repository: `kalloldaskushol/digital-heritage-ecosystem`, branch `main`. The current Flutter project is now the repository root; the former combined Next.js/Flutter cloud layout remains in Git history, not in the current source tree.
- Flutter development resumed on 22 November 2026. The current Next.js app is the behavioral reference. Configured builds connect citizen accounts, contribution drafts, private evidence, submission tracking, scoped Admin review and separate record maintenance to the existing Supabase API. Super Admin management remains a disconnected preview.
- Clone as `digital-heritage-flutter` to retain existing tool-folder guards. `flutter pub get`, normal analysis/tests and app builds use this project. Historical comparison/import scripts still require the local sibling Next.js reference; older evidence-audit scripts may require backups or build reports that were intentionally not uploaded. They are not standalone CI checks.
- Dependencies, build output, local environment files, Android signing keys and generated reports are not source deliverables. No cloud workflow or emulator job is launched by this repository move. Existing prototype-media release blocking remains in force.

Android-first bilingual Flutter migration of the Sylhet pilot. Parts 1–3 cover Explore, Places, Food, Culture, six dossiers, Add, Image Credits and the citizen workspace. Part 4A adds the disconnected Admin Dashboard, Review Queue and fictional Submission Review preview. Part 4B adds the Heritage Records directory and local Edit Record preview. The two Next.js applications and all Stitch exports remain unchanged; `digital-heritage-app-bilingual` is the current design/content reference.

## UI corrections - 23 November 2026

- Compared the current Next.js reference with Flutter captures at 390, 540, 820 and 1280 pixels. Preserved the before captures in ignored `build/ui-review-20261123/`; later phases record the corrected screens in both languages.
- Restored the configured account page's hero, secure-access notice, sign-in/register tabs, separate field labels, password visibility controls, full-width actions and readable spacing. Form switching keeps the email; language switching keeps literal inputs and the active session. Restored the centered Profile account panel and its real sign-out action.
- Corrected desktop navigation positioning and account-card widths. Mobile navigation now has the reference width limit, proper active/accent states and keyboard handling. Narrow tablets use compact navigation when enlarged/Bengali text needs more room.
- Corrected Places breakpoints to one/two/four columns, aligned card actions and retained readable descriptions. Local photography is preloaded without blocking navigation, and image repaint boundaries prevent blank card photographs.
- Corrected Culture/Food header controls, search insets and filter spacing; restored a decorative survey grid for the deferred map placeholder. Footers and the language control now use the shared presentation and reserve space for fixed controls.
- Added the Add page's local-evidence introduction and place-type selection. These are presentation/local form changes; live contribution/upload migration remains pending. The four retired manager links no longer appear in the Admin drawer or dashboard tools.
- Synced 24 account/presentation messages from the Next.js Bangla wording, with local translations for the new contribution notice. There are 1,587 matched typed English/Bangla messages.
- Verification: formatting, analysis, all 946 tests, localization/media checks, connected web release and debug APK builds passed. After reference comparison, 169 changed visual baselines were refreshed; all 354 golden comparisons then passed again without update mode. New tests cover loaded desktop photographs, four-column alignment, email preservation and enlarged bilingual account forms with a keyboard. Chromium checks verify opening selection, retained URLs and form switching. No real account was created or signed in during these checks.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`. Local review: `node tool/serve_web.mjs 5001`, then open `http://127.0.0.1:5001`. Live device login and the remaining backend migration are separate acceptance work.

## Connected citizen contributions - 26 November 2026

- With public Supabase configuration, Add Heritage offers explicit **Save account draft** and **Submit for Review** actions. `/my-submissions` loads bounded account pages; `/submission-status?id=UUID` shows the live state, literal content and citizen-visible Admin feedback. `/add?submission=UUID` loads editable drafts and requested corrections. Submission has a separate confirmation; saving a correction never silently resubmits it.
- Account location choices come from the existing enabled pilot hierarchy, not from guessed IDs. Server state/version checks, owner access, RLS and the existing private Storage policies stay authoritative. No database migration, role assignment, service key, raw private-table query or Next.js change is required.
- Offline drafts/bookmarks retain their keys and format. They do not upload automatically. Loaded account drafts never autosave into the device-wide offline draft. Corrupt offline data is preserved. New connected contributions start blank; illustrative fixture photos/audio are not uploadable evidence.
- Select up to three photos/audio files, save an account draft, then explicitly upload each selected file. A description and private-sharing consent are required; creator is optional. Supported files: JPEG, PNG, WebP, MP3, WAV, OGG, M4A, at most 5 MiB each. The server keeps its existing three-slot/lifetime-budget checks.
- Uploads reserve an opaque private object, upload without overwriting, then complete/attach using the current draft version. Header/size/SHA-256 checks are basic container screening only, not malware scanning or verification. Interrupted commands freeze remote editing and retry the same immutable payload/key. Reloaded unfinished reservations can be removed before selecting a replacement. Removing correction evidence does not change immutable review snapshots.
- Private image/audio opening rechecks access and bytes; it creates no public/signed URL. Private audio has play/pause controls. Account changes hide prior account content and discard late responses. Language switching preserves literal edits, selected files and pending commands. GPS remains explicitly simulated/deferred; submission and approval never imply verified or published heritage.
- Presentation uses the existing headers/cards/form/navigation. Legacy unconfigured preview goldens are not regenerated for this delivery. New connected screen captures cover top/middle/bottom at 390/540/820/1280 pixels in both languages under ignored `build/contribution-review/`.
- Read-only live connectivity check: `node tool/check_connected_contributions.mjs`. On 26 November it resolved all five pilot areas and confirmed anonymous session access is denied. It sends no authenticated writes. Contract/widget tests use injected accounts; a real-account device check is still required. Recovery/native confirmation callbacks, live Admin review, record maintenance and Super Admin assignment remain subsequent deliveries.
- Verification: formatting/static analysis, all 1,004 tests (including unchanged legacy goldens), 1,662 matched localization messages, 72 connected visual captures and Chromium startup/direct-route checks passed. Prototype media validation passes; release validation intentionally fails for the six prototype-only photographs. Connected web release and debug APK builds succeed. Existing Gradle/AGP/Kotlin future-support warnings are not build failures and are left for a separate toolchain update. Android real-account login/restart, device file-picker behavior and signed-in end-to-end hosted writes still need the device acceptance checklist below; no Android emulator integration result is claimed for this delivery.

## Connected Admin review - 27 November 2026

- Configured `/admin` opens an account-checked review entry point without invented totals or assigned areas. `/admin/review-queue` loads up to ten authorized pending submissions per cursor page, with title search and pillar/status/area filters explicitly limited to that page. `/admin/review-queue/UUID` reads the last explicitly submitted snapshot, not unfinished citizen corrections. Native/browser back and language changes retain queue filters and literal notes.
- Review uses the existing `api.list_review_queue`, `api.read_review_submission` and `api.transition_submission` functions. SQL remains responsible for active accounts, review grants, area scope, no self-review, version checks and auditing. The role label alone grants no permission. No database migration, service key, role assignment, authenticator requirement, direct private-table access or Next.js change is introduced.
- Begin Review is available for Submitted items. Under Review items allow Approve Contribution, Request Changes or Reject Contribution. Corrections/rejection need citizen-visible feedback. Each decision requires explicit confirmation; internal notes remain private. Approval creates an internal candidate, not a verified/public heritage record. Conflicts preserve notes and require reload; uncertain responses retry the same frozen payload/version/request key instead of issuing a new decision.
- Evidence is read-only and limited to IDs in the submitted snapshot. Opening a file rechecks snapshot/media authorization and uses authenticated private Storage reads; there are no public/signed links, upload or removal controls. Citizen-owner path checks are unchanged. Account changes hide cached private content, close pending confirmations and discard late responses.
- Dummy examples remain available only through the explicit illustrative-samples action or the existing `example-place`, `example-food` and `example-culture` routes. Empty/denied live data never becomes a fictional submission. Unconfigured builds retain the existing preview screens and visual baselines. Other Admin tools remain labelled previews.
- `node tool/check_connected_reviews.mjs` performs anonymous read-only checks. Both review RPCs denied anonymous access on 27 November. Existing Next.js SQL tests ran in a disposable in-memory database: 69 passed, including scope, self-review, revoked access and private evidence rules. No hosted account or submission was changed. This is not a real signed-in hosted review/Storage acceptance result.
- Current connected captures are under ignored `build/review-ui/` at 390/540/820/1280 pixels in both languages, top/middle/bottom. They are review artifacts, not replacements for approved legacy goldens. Browser checks and the acceptance steps below distinguish signed-out route checks from real-account behavior.
- Verification: formatting and analysis passed; all 1,097 unit/widget/golden tests passed without regenerating legacy goldens. After the last wording fixes, all 93 new review tests/capture checks passed again. There are 1,723 matched English/Bangla messages and 72 connected review captures. Checks include 320px layouts, 130%/200% text, keyboard-aware notes/confirmation, safe retries, sign-out during confirmation, private evidence, filters and retained literal inputs. Chromium checks cover signed-out queue/detail routes and preserved sign-in return URLs in both languages. Connected web release and debug APK builds pass with the existing toolchain warnings. Prototype media validation passes; public release remains intentionally blocked by six prototype-only photographs. No real-account Android integration result is claimed.

### Admin device acceptance

1. With a normal citizen account, explicitly submit a Jaintiapur contribution and your own small private evidence file. Do not use another person's credentials.
2. Sign out, then sign in as the separately authorized Jaintiapur Admin (`nirjhasbirthday@gmail.com`). Open Profile > Admin Workspace > Open Review Queue. The Admin's own submissions and submissions outside the assigned area must not be reviewable. An editing-only account does not automatically have review permission.
3. Open the citizen submission, inspect its snapshot/private evidence, enter an internal note, and confirm Begin Review. Test Request Changes with a clear citizen message. The citizen should see the new status/message but never the internal note; edit and explicitly resubmit from the citizen account.
4. Review the resubmitted snapshot. Confirm an approval or rejection only when intended: these are real account writes. Approval must not claim verification or public publication. Switch languages while entering notes, and sign out to confirm private details disappear.
5. Android live account login/restart, file-picker behavior and authenticated end-to-end hosted writes still require device acceptance. Real Auth/Storage behavior is not emulated by injected test accounts or the in-memory SQL suite. Super Admin assignment and native account recovery/callback migration remain later deliveries. Separate record maintenance is described below.

## Connected record maintenance - 27 November 2026

- From Admin Workspace, **Open Account Records** opens `/admin/heritage-records?source=account`. The default directory remains the seven demo records, with explicit Demo Records/Account Records navigation. Live records come only from approved submission candidates; demos are never automatically uploaded, substituted for empty live pages, or converted into database records.
- The account directory uses bounded ten-item cursor pages, bilingual title/location search and pillar filtering limited to the current page. A private record opens at `/admin/heritage-records/UUID`; `?version=N` reads an immutable earlier revision. `/admin/heritage-records/UUID/edit` always loads the latest revision. Historical views do not become editable old versions.
- Seven fields are editable: title, Bangla title, description, historical context, visiting hours, site conditions and visitor etiquette. A change note is required. The confirmation compares saved/proposed text before a real save. Category, geographic scope, evidence, source submission, verification, source-review status and publication cannot be edited. Editing creates a private prototype revision/audit entry, never verification or publication.
- For Admin accounts, SQL rechecks the separate same-area `records.maintain` permission on every request. Being an Admin/reviewer does not grant editing permission; the existing Super Admin master-access rule remains unchanged. Existing accounts/roles/grants, Next.js, Stitch and media assets are unchanged. No database migration, service key, table access or public-record publishing is introduced. Normal sign-in remains sufficient; no authenticator step is added.
- Conflicts retain literal proposals and change notes. Reload updates only the comparison baseline; a new save requires explicit confirmation. Unknown responses freeze editing and retry the identical request key/payload/version. Switching language retains fields and pending saves; sign-out hides private forms, closes confirmations and discards late responses. Account proposals are not saved into device-wide offline drafts.
- Original approved submission content and paginated revision history remain read-only. Current candidates retain Under Review, Source Review Pending, Non-authoritative Prototype and Not Published classifications. The nine bundled photographs and six prototype-only rights blocks remain unchanged. Video remains deferred; evidence stays photo/audio only.
- The 14 existing record SQL tests passed in a disposable in-memory database, covering separate grants, scope, immutable snapshots, audit events and stale versions. All five anonymous review/record read probes returned 401. No hosted account or record was changed by these checks. Signed-in hosted/native acceptance remains separate; no Android emulator integration result is claimed.
- Connected record captures are under ignored `build/record-ui/`, top/middle/bottom in English/Bangla at 390×844, 540×870, 820×1180 and 1280×900. Existing approved preview goldens are preserved.
- Verification: formatting and analysis passed; all 1,170 unit/widget/golden tests passed without replacing existing goldens. After the final validation-focus and sticky-action styling changes, all 50 record widget/capture checks passed again. There are 1,794 matched English/Bangla messages and 72 record captures. Checks cover confirmation/cancellation, conflicts, identical-key retries, original snapshots/history, bilingual filtering, sign-out, 320px layouts, 130%/200% text and keyboard-aware forms. Chromium checked signed-out review and record directory/revision/editor routes in both languages, including preserved return/query URLs and absence of automatic writes. Connected web release and debug APK builds passed; existing Gradle/AGP/Kotlin/SDK warnings remain. Prototype media validation passes; release validation intentionally blocks the six prototype-only photographs.

### Editor acceptance checklist

1. Use a separately approved citizen submission from the same area; approving it creates an internal candidate. Do not copy the demo directory into the database.
2. Sign in with the separate configured editor account (`editor1@gmail.com`) and open Admin Workspace > Open Account Records. A review-only Admin should have no maintenance records/access; records outside the assigned area must remain unavailable.
3. Open a candidate, inspect the original approved snapshot/history, edit a permitted field and enter a change note. Cancel confirmation once to check nothing is saved, then explicitly confirm when ready. Verify the next revision and history; the earlier revision and citizen submission must remain unchanged.
4. Try concurrent editing in two sessions: the stale save must report a conflict, retain your proposal and require a latest-baseline comparison before another confirmation. Switch language while editing; your literal text must not be translated. Sign out and confirm private details disappear.
5. These saves change real account data. Use only intended pilot corrections. No password or code needs to be shared with the coding agent. Super Admin assignment/management is the next disconnected administrative area to migrate; video, maps and public publication remain deferred.

### Citizen device acceptance checklist

1. Build/install the connected debug APK using `powershell -File tool/run_connected.ps1 -Action apk` (or review the connected web build). Sign in with your own confirmed citizen account; restart and confirm session restoration. Never share a password or authentication code.
2. In Add, enter your own title/description and choose an account pilot location. Save the account draft. Check My Submissions, reopen and edit it. Your offline draft must remain separate.
3. Select your own small photo/audio file, add its description, confirm private-sharing permission and upload. Open the private evidence. Test removal before submission if desired.
4. Explicitly submit. Reopen status and refresh it. No verification/publication should be claimed. A separately authorized Admin can now use the Flutter Review Queue to request corrections; edit and explicitly resubmit from the citizen account.
5. Switch English/Bangla while editing and check that your text/files stay unchanged. Sign out and confirm account content is hidden. Repeat with another account without exposing the first account's submissions.

## Language and local state

### Connected account delivery (22 November 2026)

`/auth` now supports real Supabase sign-in, registration, email-confirmation guidance and sign-out when configured. `/profile` reads the signed-in identity. Roles are checked using the existing `api.read_session` SQL function; user metadata never grants access. Existing previews remain available in builds without backend configuration. Registration confirmation currently uses the Supabase project's existing web confirmation URL; native recovery/deep-link setup remains a subsequent step.

Use `powershell -File tool/run_connected.ps1 -Action apk` for a connected debug APK, `-Action web` for a web build, or `-Action run -Device chrome` for review. This helper reads only the two public connection values from the sibling Next.js `.env.local` and passes them to Flutter; it never copies server credentials. On another machine supply `--dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co` and `--dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...` to Flutter. A secret/service-role key is rejected.

If Flutter cannot launch Edge/Chrome, run `powershell -ExecutionPolicy Bypass -File tool/run_connected.ps1` from this folder. The default now uses Flutter's `web-server` target on `http://127.0.0.1:5003`; open that address manually in your browser and keep the terminal running. Use `-Port 5004` if the port is occupied. This keeps the Supabase configuration while avoiding browser-launch failures. Browser debugging is limited in this mode; `-Device chrome` or `-Device edge` remains available for full browser debugging when supported by the machine.

The connected contribution/private-evidence, Admin review and separate record-maintenance deliveries are described above. Super Admin assignment remains pending migration. Existing fixture data and local drafts remain in place. The prototype-era boundaries below describe unconfigured preview builds, not configured account flows.

Verification for this delivery: static analysis, 940 unit/widget/golden checks, focused connected-account tests, localization and prototype-media checks, connected web release build and connected debug APK build passed. A real Chromium check covers language selection, direct URL query preservation, form switching and retained email. Test accounts are injected in widget tests; no real user was registered or signed in by these tests. Android installation/live-login acceptance and recovery migration remain pending. The current screenshots are under ignored `build/account-review/`; existing goldens were not regenerated.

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
- Video was initially deferred; the local video-evidence delivery above adds MP4/WebM without changing private-evidence permissions.
- Unconfigured builds use local previews. Configured builds support the Supabase citizen flows above; maps, real GPS and public publication remain unavailable.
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
- `/add` and `/add?mode=report` local contribution flow plus explicit account saving/submission when configured; `?submission=UUID` edits an account draft/correction
- `/image-credits` media register
- `/registry` Saved Heritage: shared device bookmarks, bilingual search, category filters and removal
- `/my-submissions` actual local draft plus bounded account submissions when configured (no fabricated submissions)
- `/submission-status?id=UUID` connected citizen status/feedback when configured; otherwise disconnected tracking and a separately labelled illustrative journey
- `/profile` citizen workspace links, with no invented identity or account statistics
- `/auth` Supabase Sign In/Register when configured; in-memory validation preview otherwise
- `/request-admin` in-memory request/summary preview; no request is sent and no permissions change
- `/admin` account-checked review entry point when configured; `?preview=samples` retains the disconnected dashboard
- `/admin/review-queue` connected scoped queue when configured; `?preview=samples` explicitly opens three illustrative examples
- `/admin/review-queue/UUID` connected submitted snapshot, private evidence and confirmed review decisions
- `/admin/review-queue/example-place`, `/example-food` and `/example-culture` fictional review examples, not citizen submissions
- `/admin/heritage-records` seven non-authoritative demo records with bilingual search and pillar/area/content-status filters
- `/admin/heritage-records?source=account` connected private directory when configured
- `/admin/heritage-records/UUID` connected record, immutable source snapshot and revision history; `?version=N` reads an earlier revision
- `/admin/heritage-records/UUID/edit` connected text-only record maintenance with separate permissions and confirmation
- `/admin/heritage-records/:demoRecordId/edit` in-memory demo editing preview; no record is saved or published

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

Profile's Admin Workspace Preview opens `/admin`; this is navigation, not an access grant. The shared administrative chrome uses a mobile menu and a 240px desktop sidebar. Citizen navigation and layouts are unchanged. Heritage Records now opens Part 4B below; other unmigrated administrative destinations remain localized later-step feedback.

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

## Part 4B Heritage Records and Edit Record preview

Dashboard and workspace-menu links now open `/admin/heritage-records`. The immutable `AdminRecordsCatalog` projects the same seven Places/Food/Culture records as the bilingual reference into `assets/data/admin_heritage_records.json`. This is not a live administrative registry. Content statuses (`Source Reviewed`, `Source Review Pending`, `Under Review`) remain distinct from contribution-review decisions. Mobile cards and the desktop table share bilingual search, pillar/area/status filters, result counts and clear/empty states. Available dossiers open their existing citizen routes; Khasi Seng Kut Snem provides localized later-step feedback.

Each record has an ID-keyed editing route. Eight literal fields are editable: English/Bangla titles, short description, historical context, access hours, site conditions, visitor etiquette and descriptive alt text. Only English title and short description are required. Pillar, location, content status, photograph and media rights are read-only; missing guidance starts blank. Gopal retains `contain`; other registered photographs retain their reference crops.

These new screens opt into the reference's quiet parchment credits/language footer. Mobile editing reserves footer space around the fixed actions and hides the preview icon below 640px, as the reference CSS does. Existing citizen and Part 4A footers remain unchanged.

Preview Changes compares raw strings, including whitespace and cleared optional fields. The optional change note stays literal. A cancellable confirmation shows an immutable snapshot; Confirm Local Preview displays it in screen memory only. Back to Editing restores inputs. Cancel, leaving or reloading discards the proposal. Language changes preserve inputs, validation and active filters. Unknown IDs and fixture-read failures have recoverable states. Validation focus is restored after a committed blur frame so Flutter web's semantic input bridge remains connected. No administrative screen reads or writes citizen drafts/bookmarks, changes a fixture, alters media credits, changes a queue status or grants permissions.

Part 4B verification commands:

```powershell
node tool/capture_parity.mjs --part4b --full
node tool/capture_record_states.mjs
node tool/smoke_part_four_b.mjs
node tool/verify_part_four_b.mjs
```

Evidence is under `build/parity-part4b/` and `build/part4b-*.log`. Comparisons cover both languages at 390, 540, 820 and 1280px, with mobile top/middle/bottom views and additional confirmation/result captures. Forty new regression candidates cover directory/editor states, Food/Culture variants, empty results, validation, confirmation and results. The original 166 goldens remain unchanged. These artifacts support review; they do not claim exact cross-renderer pixel equality or user approval. Layout tests also cover 320px, 130%/200% text, keyboard insets and enlarged tablet/desktop views.

The suite has 592 unit/widget/golden tests, including 46 record-specific checks, plus five Android integration flows. The API 36 flow covers bilingual record search/editing, validation, native-back confirmation cancellation, a local result, returning to editing, discarding changes, unchanged fixtures and unchanged raw citizen storage. Isolated-browser checks verify actual web typing after validation, switching both languages, Escape cancellation, confirmation, reload/direct routes, unavailable dossiers, no non-GET submissions and no remote image requests. The final normal APK is rebuilt after integration tests; the web review bundles its engine resources locally. The prototype media check passes; public release remains intentionally blocked by six prototype-only photographs.

Before Part 4B, 304 Flutter files were backed up to sibling `digital-heritage-flutter-backup-part4b-20261119`, together with hashes of 361 Next.js-reference files. The final verifier checks those references, the existing goldens, all nine photographs, citizen data, media metadata and review examples. The separate cloud repository is not modified or pushed in this local delivery. Media Library and other administrative work remain deferred for the next review step.

## Part 4C — Media Library (local, read-only)

`/admin/media-library` and `/admin/media-library/:mediaKey` now use the bilingual Next.js Media Library as their presentation and behavior reference. The existing Dashboard tool and workspace navigation open the gallery. Other administrative destinations still give localized later-step feedback.

The register is a typed, immutable projection of the nine existing credited photographs. `assets/data/admin_media_library.json` is imported one-way from the reference by `tool/sync_bilingual_reference.mjs`; it contains subject/pillar/format and actual usage destinations, not uploads or accession claims. Photographs resolve through the unchanged image manifest. The repository validates registered IDs, complete coverage, unique local usage links and supported formats; load failures offer retry, and unknown media keys have branded recovery.

Both languages support subject/alt-text search, composable pillar filters, clear/empty states, opening-language selection, direct URLs with queries, and in-memory language switching. Native/browser back from a pushed detail retains gallery search and filters. The explicit Back to Media Library action opens the default gallery, as in Next.js. Library photographs use 250px contain frames; details use 290px contain frames, preserving the full existing image. The reference intentionally uses a single mobile-derived column at every width, capped at 620px including padding, with the existing adaptive workspace header/sidebar and quiet credits/language footer.

Details show the existing subject, pillar, format, descriptive alt text and actual Used In links, including edit previews. Evidence-only imagery, conditional bookmark uses and related-record photographs are distinguished from built dossiers. Dedicated heritage records and Image Credits are linked where available. This does not verify a heritage record, grant administrative access or change a caption, alt text, file, credit, status or rights classification. Although local caption editing was initially suggested, the approved Next.js reference explicitly defers media editing; this delivery preserves that boundary. No upload controls, replacements, storage writes or backend requests are introduced.

Before editing, 354 Flutter source/asset/test files were backed up in sibling `digital-heritage-flutter-backup-part4c-20261119`, with hashes of 361 read-only Next.js-reference files. The verification audit also checks the original 206 golden images, all nine photographs, citizen fixture data, media metadata, administrative records and review examples. No cloud repository changes or pushes are part of this delivery.

Part 4C QA commands:

```powershell
flutter test test/admin_media_test.dart
flutter test
node tool/capture_parity.mjs --part4c --full
node tool/smoke_part_four_c.mjs
node tool/verify_part_four_c.mjs
```

Evidence is generated under `build/parity-part4c/` and `build/part4c-*`. New Part 4C regression candidates are separate from all existing goldens and are not a claim of user approval or exact cross-renderer pixel equality. Widget checks cover both languages, all nine detail routes, safe recovery, immutable data, navigation, bilingual search, storage isolation, 320–1280px layouts and 100%/130%/200% text. The Android integration flow exercises real text input, language/filter preservation, native back and dossier navigation. Prototype-media checks retain the public-release blocker for six prototype-only photographs.

Review Media Library before beginning the next administrative migration slice (Verification Manager).

Final Part 4C checks: 690 unit/widget/golden tests, including 62 media-specific tests and 36 new regression candidates; six Android integration flows; clean formatting and analysis; 1,551 matched localization messages; local-engine web release and normal `lib/main.dart` debug APK builds. The normal APK was installed and cold-deep-linked to Media Library on the API 36 emulator. Browser smoke passed without page errors, non-GET submissions or remote image requests. The 64 comparison cases cover both languages at 390/540/820/1280px, and all 16 mobile comparisons confirm distinct top/middle/bottom scroll captures. Final machine-readable evidence is `build/part4c-verification.json`; the release-mode media check intentionally fails while the six prototype-only photographs remain.

## Remaining eight steps — administrative prototype migration

The seven remaining management areas are implemented together, followed by the eighth step of cross-app regression and packaging. Next.js, Stitch exports and master documents remain read-only. The source backup for this delivery is sibling `digital-heritage-flutter-backup-remaining-20261119`: 399 files plus hashes for 361 Next.js reference files. No cloud repository or GitHub push is involved.

| Area | Review routes | Local behavior |
| --- | --- | --- |
| Verification Manager | `/admin/verification`, `/admin/verification/:recordId` | Seven pilot records, bilingual search/pillar/status filters, optional four-part checklist and notes, three explicit proposed outcomes, inline summary and confirmation. Nothing officially verifies a record. |
| Status Manager | `/admin/status`, `/admin/status/:recordId/publication` | Four publication-visibility proposals, no initial selection, optional notes, inline preview. Content status, contribution approval and publication remain separate. |
| Tags Manager | `/admin/tags`, `/admin/tags/:tagId` | Three illustrative tags, search/pillar filters, raw-string edit comparison, new-tag bottom sheet, validation, cancel/edit/confirmation. No tag is created or assigned. |
| Activity & Audit | `/admin/activity-audit`, `/admin/activity-audit/:exampleKey` | Three static examples, category/search filters, read-only comparison and links to actual pilot/sample screens. Viewing previews never manufactures an audit event. |
| Super Admin Dashboard | `/super-admin` | Unavailable live counts, access-management notice, directory links and access principles. Not a permission grant. |
| Admin Access Requests | `/super-admin/requests`, `/super-admin/requests/:exampleId` | Three illustrative applicants. Approval requires an explicitly selected pilot district/upazila; requested scope is not assumed. Rejection skips hidden scope controls. No permissions are automatically checked. |
| Administrators | `/super-admin/administrators`, `/super-admin/administrators/:exampleId` | Three example baselines, scope/permission/access-status comparisons, no-op detection, immutable snapshots and confirmation. Notes alone are not an access change. |

`FixtureAdminExamplesRepository` decodes `assets/data/administration_examples.json`, imported one-way from the bilingual reference. It validates IDs, classifications, local target links, pilot scopes, permission choices and coverage against the existing typed record/media catalog. Access snapshots canonicalize permissions in policy-display order. Controllers remain above layout and locale changes: user-entered values are never translated. Notes are trimmed for workflow summaries, but access/tag edit strings retain the reference's literal behavior. Search works across English and Bangla independently of the display language.

All new routes retain opening-language selection, direct URLs/query parameters, recoverable unknown-ID/load-error states, accessible labeled controls, keyboard dismissal, native-back/modal cancellation and the shared language footer. Access actions remain visible without covering scrollable content; large text and keyboard layouts reflow safely. Super Admin uses the reference's centered 620px layout; administrative screens retain the adaptive workspace shell. No management feature reads or writes citizen drafts/bookmarks or changes a fixture, media credit, publication status, access policy or live queue.

Local review starts at `http://localhost:5001/admin` or `http://localhost:5001/super-admin` after `node tool/serve_web.mjs 5001`. The normal Android artifact is `build/app/outputs/flutter-apk/app-debug.apk`; it must be rebuilt from `lib/main.dart` after integration tests, which temporarily build a test-listener APK.

QA tools for the complete slice:

```powershell
flutter test test/administration_test.dart
flutter test
node tool/capture_parity.mjs --remaining --full
node tool/smoke_remaining.mjs
node tool/review_remaining.mjs
node tool/verify_remaining.mjs
```

Evidence lives under `build/parity-remaining/` and `build/remaining-*`. New golden candidates are separate from all 242 earlier baseline images. The comparison matrix covers 13 route types, both languages and 390/540/820/1280px, with distinct mobile top/middle/bottom views. Additional automated layouts exercise 320px, 130%/200% text and keyboard insets. The new Android flows check verification/publication/tag previews, approval scope, permission diffs, language/native back and unchanged citizen storage; earlier Android flows are retained. New goldens support regression review, not user approval or exact cross-renderer pixel equality. The machine-readable verifier checks current-build provenance, protected-reference hashes, photographs, fixtures, regression results and normal APK launch.

This completes the planned prototype UI areas, not a production backend. Authentication, real authorization, submission services, maps, authoritative verification/publication and real audit logging remain deferred. The nine-photo register remains three cleared and six prototype-only, and public release is intentionally blocked by the media-rights validator.

Final regression results for this slice: 936 unit/widget/golden tests, including 134 new workflow checks and 112 new golden candidates, plus eight passing API 36 Android integration flows. Formatting and static analysis are clean, and 1,565 English/Bangla messages match. All 208 comparison cases completed without reported browser errors; all 52 mobile cases confirm distinct top/middle/bottom views. The web interaction smoke check passed with no non-GET submissions or remote image requests. SHA-256 checks confirm all 361 Next.js reference files and all 242 earlier golden files are unchanged. Build, artifact-launch, photograph/fixture-preservation and prototype/release-rights evidence is recorded by `tool/verify_remaining.mjs` in `build/remaining-verification.json`.

The installed Flutter tool reports Gradle/AGP/Kotlin compatibility/deprecation warnings during the successful debug build. Those existing Android project versions were not changed as part of this UI migration.
