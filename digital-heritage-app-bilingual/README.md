# Digital Heritage Ecosystem — Sylhet Pilot UI

## Independent bilingual review copy

- This folder is `digital-heritage-app-bilingual`, independent of the original demo app.
- `npm run dev` opens this copy on **http://localhost:3001**. The original keeps port 3000. Production Playwright uses port 3101.
- Every full page opening/reload asks for বাংলা or English immediately. There is **no splash screen, delay, account preference, cookie, or language storage**. Client-side navigation retains the choice in memory.
- The shared footer changes language without leaving the page or clearing drafts, local evidence, filters, or in-memory Admin/Super Admin proposals. User-entered content and filenames are literal, not translated.
- All page families use local Bangla drafts from `.localization/bn.tsv`, compiled into the typed local catalog. These translations need editorial review and do not upgrade heritage verification or media rights. Source titles, credited names, license identifiers, record IDs, coordinates, URLs, and entered text remain unchanged.
- `npm run check:translations` validates the catalog, the 171-file original snapshot, and unchanged copied assets. `original-copy-manifest.csv` records the pre-change copy hashes.
- Translation uses declarative React render boundaries, not browser DOM replacement or external translation services. Canonical English fixtures and storage contracts remain unchanged; search accepts both languages.
- Run `node scripts/compile-translations.mjs` after editing the Bangla catalog. Migration scripts are guarded to run only in this bilingual folder.
- The npm installation reported **4 dependency vulnerabilities (3 high, 1 critical)**. Versions were deliberately not upgraded as part of this translation task; review them separately before deployment.

### Bilingual verification

- TypeScript, ESLint and the production build pass. Across the full regression run and corrected/focused reruns, all **578 unique checks** pass; generated results are in `playwright-report/`.
- All 76 generated/sample routes were audited in Bangla, with no browser errors or horizontal document overflow. Citizen, dossier, Add, credits, Admin and Super Admin layouts also have 320/820/1280px coverage and 130%/200% text checks. Enlarged Add controls and evidence cards reflow without hiding text.
- The catalog contains 1,474 Bangla entries. Opening choice, reloads, direct URLs/query strings, redirects, bilingual search, dialog keyboard behavior, literal inputs, attachments, draft/bookmark synchronization and local administrative previews are covered.
- Prototype media validation passes for nine photographs. Release validation intentionally fails for the same six prototype-only assets. The original 171-file snapshot and copied public assets remain byte-for-byte unchanged.
- New Add examples start in the opening language; restored drafts and all later edits remain literal. Before adding new interface copy, regenerate the inventory with `node scripts/prepare-localization.mjs`, update `.localization/bn.tsv`, then compile and validate it.

Responsive, accessible Next.js implementation of the supplied Sylhet pilot Stitch screens.

## Important content status

Heritage descriptions, classifications and record metadata remain **non-authoritative prototype fixtures**. A source-reviewed label is not official registry verification. Administrative previews do not establish permissions or change verification/publication status.

## Commands

```bash
npm run dev
npm run typecheck
npm run lint
npm run build
npm run test:e2e
```

The scripts call local Node entry points directly to remain reliable when the project is stored inside a Windows path containing `&`.

## Current boundary

- Implemented: Explore; Places, Food and Culture vaults; the current place, Gopal and Dhamail dossiers; Add with offline drafts and local evidence; Saved Heritage Registry; My Submissions and Submission Status previews; Profile and account/admin-request previews; Admin Dashboard, sample Review Queue, Submission Review, Heritage Records and local record-edit previews; read-only Media Library and Media Detail Preview; Activity & Audit and illustrative event details; Verification Manager and local outcome previews; Status Manager and local publication visibility previews; Tags Manager, illustrative associations and local tag creation/change previews; Image Credits.
- Deferred: real maps and directions, authentication, administrative permissions, backend APIs, server-side submission/media storage, persistent record updates, official verification, publication, media editing and real audit logging.
- Also implemented: the five mobile-derived Super Admin experiences, with illustrative access requests/administrators and local scope/permission/decision previews. These do not implement the deferred authentication or authorization service.

## Heritage Records preview

- `/admin/heritage-records` searches and filters the seven existing pilot fixtures by pillar, area and content status. Submission-workflow statuses remain separate.
- `/admin/heritage-records/prithimpasha-zamindar-bari/edit` opens the estate example; each directory entry has its own edit URL.
- Edits, optional change notes and Current/Proposed comparisons stay in memory. Explicit confirmation shows a local result only. Reloading or leaving discards edits; nothing is sent to a server or saved to device storage.
- Location, pillar, status, photographs and attribution remain unchanged. Unbuilt public dossiers show later-step feedback; unknown edit URLs show a branded fallback.
- Existing Stitch exports and media files are read-only references. `npm run check:media-rights` passes for prototype use; `npm run check:media-rights:release` intentionally blocks release while prototype-only media remains.

## Media Library preview

- `/admin/media-library` browses the nine existing registered photographs (not the logo), with subject search and All/Places/Food/Culture filters.
- `/admin/media-library/prithimpashaZamindarBari` opens the estate photograph; every photograph has its own detail URL and a full-image contain viewer, readonly metadata, actual usage destinations and an Image Credits link.
- Only the mobile exports from Stitch (20) guide these screens. Content remains a centered, single-column stack on wider screens within the existing shared Admin workspace; no supplied desktop design is implemented.
- Viewing does not verify content or grant permissions. No storage, uploads, replacements, deletion, media editing or backend calls are introduced. Existing fixtures, photographs and attribution remain unchanged; destinations with unbuilt dossiers never create broken record links.

## Activity & Audit preview

- `/admin/activity-audit` keeps the disconnected live-history state separate from three explicitly illustrative examples. Search and All/Record Edits/Contribution Reviews filters apply only to examples; counts never describe live audit events.
- Detail URLs end in `/record-edit`, `/contribution-review` or `/request-changes`. Each opens its own read-only example and real related destinations. Unknown keys have a branded fallback.
- The record-edit example uses generic Current/Proposed wording, not an invented historical narrative, estate opening hours or saved record history. Review examples link to existing sample submission reviews, never unrelated dossiers.
- Examples are static presentation fixtures with `ILLUSTRATIVE_ACTIVITY_ONLY` purpose. Browsing, local review decisions and local record-edit confirmations do not create events, read citizen drafts, write storage, grant access or transmit changes.
- Mobile exports from Stitch (21) guide the stacked layout; the existing Admin chrome remains shared. Invented affiliations, catalogue codes, duplicate bottom navigation and fictional history/access claims in exports are omitted. Stitch, heritage fixtures, media assets and rights metadata remain unchanged.

## Verification preview

- `/admin/verification` searches and filters the seven existing pilot records by pillar and current content status. The three examples from mobile Stitch (22) appear first. Counts describe local fixtures, not a live verification queue.
- `/admin/verification/prithimpasha-zamindar-bari` opens the estate example; each record has its own detail URL, existing photograph and description. Available dossiers and record-edit previews are linked; unbuilt public dossiers show later-step feedback and unknown IDs have a branded fallback.
- Checkboxes start unchecked; no outcome is preselected. Optional notes and checklist selections stay in memory. An explicit proposed outcome opens a summary; Edit Preview preserves inputs and Confirm Local Preview shows a local result only. Leaving or reloading discards everything.
- Contribution approval, verification and publication remain separate. Confirmation changes no record status, permissions, citizen draft, device storage, live queue or activity history. No server submission or real verification is implemented; controls are disabled without JavaScript.
- Mobile exports guide the single-column presentation inside the existing Admin shell. Supplied photos replace export AI images; invented accession codes, dates, gazette claims and institutional affiliations are omitted. Stitch, existing fixtures and media metadata remain unchanged.

## Publication visibility preview

- `/admin/status` searches and filters the seven existing pilot records by pillar and current content status. The mobile Stitch (23) examples appear first. Counts describe local fixtures, never live publication states or a connected queue.
- `/admin/status/prithimpasha-zamindar-bari/publication` opens the estate example; every record has its own preview URL, supplied photograph and unchanged content-status label. Unknown records have a branded fallback.
- Public, Limited, Restricted and Not Published are proposed visibility choices, not existing publication metadata. Nothing is preselected. An explicit choice opens a summary with actual optional notes; Edit Preview preserves inputs, and Confirm Local Preview shows a local result. Leaving or reloading discards the proposal and notes.
- Contribution approval, verification and publication remain separate. Source Reviewed is not official verification. No record, public page, media register, access permission, device storage or audit history changes. No requests are submitted to a server, and preview controls are disabled without JavaScript. Prototype-only media still blocks public production release.
- Mobile exports guide a centered single-column presentation within the existing Admin shell. Filter chips wrap instead of clipping. Invented IDs, accession codes, deployment labels, export AI photos, default notes and premature summary/completion states are omitted. Stitch files, fixtures and media metadata remain unchanged.

## Tag interface previews

- `/admin/tags` searches and filters three `ILLUSTRATIVE_TAG_ONLY` examples: Historic Estates, Sweet Shops and Folk Dance. These are not existing record taxonomy or live tag assignments. Counts refer only to the three examples.
- Detail URLs end in `/historic-estates`, `/sweet-shops` or `/folk-dance`. Each shows its own baseline and illustrative association with the existing estate, Gopal or Dhamail record, using its actual local photograph and built dossier link. Unknown examples have a branded fallback.
- Editing previews only changed name, optional Bangla name and optional description fields. Pillar remains read-only. A missing name gets normal validation; unchanged input gives no-change feedback. Cancel restores the example. Edit Preview retains inputs; Confirm Local Preview shows a local result, not a saved edit.
- Preview New Tag opens a keyboard-accessible bottom sheet with an explicit name/pillar choice and optional Bangla name/description. Summary and confirmation use actual inputs without adding a tag to the directory or assigning any record. Escape, Cancel, close and backdrop discard sheet state and restore focus to the opener.
- All inputs remain in memory and are discarded on leaving/reloading. No server requests, device storage writes, audit events, verification/publication changes or new record classifications are created. JavaScript-disabled previews cannot transmit fields. Fixtures and the nine-image media register remain unchanged.
- Mobile exports from Stitch (24) guide the existing Admin presentation. Clipped chips, sample-update/reset controls, invented tag/record IDs, gazette date, chronology, Ministry rules and deployment labels are omitted. Optional tag Bangla names start empty; no export translation is silently adopted as an official taxonomy term. Stitch exports remain untouched.

## Super Admin access previews

- Mobile Stitch (25) guides five experiences: `/super-admin`, `/super-admin/requests`, request details such as `/super-admin/requests/applicant-c`, `/super-admin/administrators`, and administrator details such as `/super-admin/administrators/administrator-a`. All three examples in each directory have their own detail route; unknown examples have branded native return links. Profile provides a clearly labelled Super Admin Workspace Preview entry, never an access grant.
- Shared mobile-derived chrome has three real destinations, wrapped navigation, an accessible menu and deterministic citizen return. Example names and badges wrap instead of adopting the export's truncation. Wider screens retain the same centered stack, not a new desktop design. Dashboard live counts are unavailable, not fabricated zeroes.
- Scroll offsets track the header's measured height. If enlarged text or a short viewport makes the header take more than 35% of available height, it scrolls naturally instead of pinning over form controls. Sticky actions reserve scroll padding; bottom sheets remain internally scrollable.
- Requests and administrators are separate, explicitly illustrative fixture sets; they do not read or promote the citizen request form into a submitted application. Request decision, approved district/upazila and permissions start blank. Approval validates an explicit pilot scope; rejection omits hidden approval settings. No permission or review-note minimum is invented. District changes clear incompatible upazilas.
- Administrator proposal fields initialize from their own labelled example baseline. Scope, the six illustrative permission choices, and Active/Suspended access settings are not connected authorization policy or heritage content status. Permission order is not a change. Comparisons show only actual changed fields and permission additions/removals; notes alone do not fabricate changes. Cancel restores the example.
- Keyboard-accessible bottom sheets show actual proposals, optional literal notes, editable previews and explicit local-only results. Escape, close and backdrop discard the summary and restore focus/scrolling. Reloading or leaving discards proposals. No account, scope, permission, application, citizen draft, media register, record status, authentication session or audit event changes; nothing is read from private storage or submitted to a server. Without JavaScript, native navigation remains available but proposal controls are disabled and cannot submit fields.
- Supplied exports remain read-only. Export-only IDs, profile roles, expanded applicant motivations, preselected approval/scope/permissions, fictional policy standards, premature completion, loading simulations and duplicate disconnected notices are omitted. No maps, authentication, account creation/deletion, invitations, role promotion or real authorization is implemented. Existing photographs, source metadata and media-rights checks remain unchanged.
