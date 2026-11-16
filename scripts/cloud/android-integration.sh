#!/usr/bin/env bash
set -euo pipefail
task_repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -f "$task_repo_root/.cloud-tools/env.sh" ]]; then source "$task_repo_root/.cloud-tools/env.sh"; fi
[[ -r /dev/kvm && -w /dev/kvm ]] || { echo 'Native integration NOT RUN: this runner needs accessible KVM.' >&2; exit 1; }
task_android_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
task_sdkmanager="$task_android_sdk/cmdline-tools/latest/bin/sdkmanager"
task_avdmanager="$task_android_sdk/cmdline-tools/latest/bin/avdmanager"
"$task_sdkmanager" 'emulator' 'system-images;android-36;google_apis;x86_64'
echo no | "$task_avdmanager" create avd --name heritage_cloud_api36 --package 'system-images;android-36;google_apis;x86_64'
mkdir -p "$task_repo_root/digital-heritage-flutter/build"
"$task_android_sdk/emulator/emulator" -avd heritage_cloud_api36 -port 5554 -no-window -no-audio -no-snapshot -no-boot-anim -gpu swiftshader_indirect > "$task_repo_root/digital-heritage-flutter/build/cloud-emulator.log" 2>&1 &
task_emulator_pid=$!
trap 'kill "$task_emulator_pid" 2>/dev/null || true' EXIT
task_adb="$task_android_sdk/platform-tools/adb"
task_booted=false
for ((task_attempt=0;task_attempt<90;task_attempt++)); do
  if [[ "$("$task_adb" -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; then task_booted=true; break; fi
  sleep 2
done
[[ "$task_booted" == true ]] || { echo 'API 36 emulator did not boot.' >&2; exit 1; }
"$task_adb" -s emulator-5554 shell input keyevent KEYCODE_WAKEUP
"$task_adb" -s emulator-5554 shell wm dismiss-keyguard
cd "$task_repo_root/digital-heritage-flutter"
flutter test integration_test/app_test.dart -d emulator-5554 --reporter expanded 2>&1 | tee build/cloud-android-integration.log
