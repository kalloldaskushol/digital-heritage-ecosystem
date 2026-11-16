# Digital Heritage Ecosystem — private cloud workspace

This repository moves development off the laptop. Flutter is editable; the bilingual Next.js application is included only as the existing visual/behavioral reference.

| Folder | Role |
| --- | --- |
| `digital-heritage-flutter/` | Canonical Android-first bilingual prototype |
| `digital-heritage-app-bilingual/` | Frozen design/content reference; not a second development project |
| `scripts/cloud/` | Setup, verification and Android tooling |
| `NEXT_TASK.md` | Approved next delivery: Part 4B |
| `CLOUD_SETUP.md` | One-time Codex Cloud setup and private APK builds |

The initial copy contains the current uncommitted source, lockfiles, tests, 166 golden PNGs, photographs, fonts and attribution files. Dependencies, SDKs, build caches, APKs, reports, machine-specific paths, credential files, Git history and backups are excluded. `source-snapshot.json` records the copy's SHA-256 hashes; the original Windows projects were not edited.

## Start remotely

Create a Codex environment for this private GitHub repository, follow `CLOUD_SETUP.md`, and publish the environment only after reviewing its setup checks. Then start the Part 4B task in **Work in > Cloud**. An uploaded repository alone does not move an existing local chat into the cloud.

```bash
bash scripts/cloud/setup.sh --with-reference
source .cloud-tools/env.sh
bash scripts/cloud/check.sh
```

For APKs, the **Flutter private cloud checks and build** GitHub Actions workflow is manual-only. After it succeeds, its private artifact contains a normal debug APK and web review build. Optional native integration needs an appropriate KVM-enabled runner. No workflow runs just because this source is pushed.

## Boundaries

Private/local prototype only. No backend, real account access, maps, server submissions or public publication. Six photographs are prototype-only: release-mode media validation must fail until licensed/replaced. Cloud work must not change those classifications.

The last Windows delivery passed 506 unit/widget/golden tests and four Android integration tests. Cloud/Linux results must be established separately; existing Windows evidence is not passed off as cloud evidence.
