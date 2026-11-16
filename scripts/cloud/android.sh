#!/usr/bin/env bash
set -euo pipefail
task_android_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
[[ -d "$task_android_sdk" ]] || { echo 'Install Android SDK command-line tools and set ANDROID_HOME in this cloud runner.' >&2; exit 1; }
java -version
task_sdkmanager="$task_android_sdk/cmdline-tools/latest/bin/sdkmanager"
if [[ ! -x "$task_sdkmanager" ]]; then task_sdkmanager="$(command -v sdkmanager || true)"; fi
[[ -x "$task_sdkmanager" ]] || { echo 'sdkmanager is unavailable.' >&2; exit 1; }
set +o pipefail
yes | "$task_sdkmanager" --licenses >/dev/null
task_license_exit=${PIPESTATUS[1]}
set -o pipefail
[[ "$task_license_exit" == 0 ]] || exit "$task_license_exit"
"$task_sdkmanager" 'platform-tools' 'platforms;android-36' 'build-tools;35.0.0' 'build-tools;36.0.0' 'ndk;28.2.13676358'
flutter doctor -v
