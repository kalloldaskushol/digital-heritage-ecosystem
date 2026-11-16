#!/usr/bin/env bash
set -euo pipefail
task_repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -f "$task_repo_root/.cloud-tools/env.sh" ]]; then source "$task_repo_root/.cloud-tools/env.sh"; fi
cd "$task_repo_root"
node scripts/cloud/check-reference.mjs
cd digital-heritage-flutter
mkdir -p build
dart format --output=none --set-exit-if-changed .
flutter analyze
dart run tool/check_localizations.dart
dart run tool/check_media_rights.dart
if dart run tool/check_media_rights.dart --release > build/cloud-media-release.log 2>&1; then
  echo 'Unexpectedly passed the production media gate. Review rights; do not publish.' >&2
  exit 1
else
  task_rights_exit=$?
  [[ "$task_rights_exit" == 1 ]] && grep -q 'Release blocked: 6 prototype-only images remain.' build/cloud-media-release.log
fi
flutter test --reporter expanded 2>&1 | tee build/cloud-tests.log
cd "$task_repo_root"
node scripts/cloud/check-reference.mjs
