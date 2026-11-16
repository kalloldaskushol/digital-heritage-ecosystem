# Part 4B — Heritage Records and Edit Record Preview

The user approved the existing Next.js screens and requested the next Flutter delivery. Implement only these two experiences in `digital-heritage-flutter/`; do not rebuild or modify Next.js.

## Read-only design and behavior references

- `digital-heritage-app-bilingual/src/components/heritage-records-screen.tsx`
- `digital-heritage-app-bilingual/src/components/edit-heritage-record-screen.tsx`
- `digital-heritage-app-bilingual/src/components/admin-records-shared.tsx` (or the corresponding imported shared module)
- `digital-heritage-app-bilingual/src/lib/admin-heritage-records.ts`
- Corresponding English/Bangla dictionaries and routes under `src/app/admin/heritage-records/`.

Inspect the actual imports/models before implementing. Reuse the existing Flutter admin scaffold, repositories, localization importer, nine photos, bundled fonts/icons and test helpers. Keep canonical IDs and routes.

## Deliver

1. `/admin/heritage-records`: current pilot records, bilingual title/location search, pillar/area/status filters, result counts, clear/empty states, current photograph fitting, available dossier links and Edit Preview actions. Use real fixture counts only; do not fabricate submissions or permissions.
2. `/admin/heritage-records/:recordId/edit`: current-record summary; editable titles, description, historical context, visitor guidance and alt text supported by the reference; unchanged read-only pillar, location and status; current photo; optional literal change note.
3. Match reference validation, before/after changes, cancellable confirmation, result preview and Back to Editing behavior. Inspect the source rather than inventing validation rules. Changing language retains literal user edits, validation and notes. Reload/leaving discards proposals as in the reference.
4. No actual record, photograph, media credit, draft, bookmark, queue state, verification, publication or permission is changed. Unavailable record IDs get a branded safe fallback. No backend or persistent administrative proposals.
5. Connect the currently deferred Heritage Records navigation. Keep all other unmigrated admin/Super Admin actions deferred. Preserve Parts 1-4A.

## Acceptance

- Compare against the reference at 390, 540, 820 and 1280px; inspect long forms at top/middle/bottom.
- Check 320px, 130%/200% text, Bangla shaping, focus, keyboard overlap, navigation and modal containment.
- Add typed decoding/filter/diff/validation tests, route/form/language-preservation tests and native integration for the new flow. Verify citizen data/media/source-reference hashes stay unchanged.
- Run cloud checks, prototype and expected-failing release media validation, web build, normal debug APK build and supported emulator integration. Report unavailable checks explicitly.
- Do not refresh existing golden baselines merely to hide a regression or cross-platform difference. Add reviewed Part 4B candidates separately.
- Hand off for visual review before Media Library or further administrative work.
