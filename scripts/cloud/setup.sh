#!/usr/bin/env bash
set -euo pipefail
task_repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
task_tools="$task_repo_root/.cloud-tools"
task_sdk="$task_tools/flutter"
task_sdk_commit=c197ca5199e9ee5661e865596c9c07294dfab51c
command -v git >/dev/null
command -v node >/dev/null || { echo 'Install Node.js 24 before setup.' >&2; exit 1; }
mkdir -p "$task_tools"
if [[ ! -d "$task_sdk" ]]; then
  git clone --depth 1 --branch 3.47.9 https://github.com/flutter/flutter.git "$task_sdk"
fi
[[ "$(git -C "$task_sdk" rev-parse HEAD)" == "$task_sdk_commit" ]] || { echo 'Unexpected Flutter revision; do not change SDK silently.' >&2; exit 1; }
export PATH="$task_sdk/bin:$PATH"
printf 'export PATH=%q:$PATH\n' "$task_sdk/bin" > "$task_tools/env.sh"
if [[ -n "${GITHUB_PATH:-}" ]]; then printf '%s\n' "$task_sdk/bin" >> "$GITHUB_PATH"; fi
flutter config --no-analytics --enable-web
flutter precache --web
flutter --version
cd "$task_repo_root/digital-heritage-flutter"
flutter pub get --enforce-lockfile
flutter gen-l10n
cd "$task_repo_root"
if [[ "${1:-}" == --with-reference ]]; then
  (cd digital-heritage-app-bilingual && npm ci --include=dev)
fi
node scripts/cloud/check-reference.mjs
echo 'Tool installation completed. Run cloud/check.sh and review all results before publishing the environment.'
