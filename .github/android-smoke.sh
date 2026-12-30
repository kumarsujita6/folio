#!/usr/bin/env bash
set -euo pipefail
# Ephemeral emulator with no accounts or financial fixtures.
gradle -p android :app:installDebug -Ptarget-platform=android-x64
app=com.folio.finance
adb shell svc wifi disable
adb shell svc data disable
adb shell am start -W -n "$app/.MainActivity" | grep 'Status: ok'
sleep 12
adb shell pidof "$app"
adb shell dumpsys package "$app" > "$RUNNER_TEMP/installed.txt"
grep 'android.permission.READ_SMS: granted=false' "$RUNNER_TEMP/installed.txt"
grep 'android.permission.RECEIVE_SMS: granted=false' "$RUNNER_TEMP/installed.txt"
adb shell uiautomator dump /sdcard/overview.xml
adb pull /sdcard/overview.xml "$RUNNER_TEMP/overview.xml"
grep -q 'Overview' "$RUNNER_TEMP/overview.xml"

# Retry only adb transport failures. An app failure must still fail the job.
second_start() {
  local attempt output attempts=$1
  for ((attempt=1; attempt<=attempts; attempt++)); do
    echo "Second cold start ($attempt/$attempts)"
    if timeout 20s adb wait-for-device; then
      if output=$(timeout 15s adb shell am force-stop "$app" 2>&1 &&
                  timeout 45s adb shell am start -W -n "$app/.MainActivity" 2>&1) &&
          grep -q '^Status: ok' <<< "$output"; then
        sleep 8
        if output=$(timeout 15s adb shell pidof "$app" 2>&1) &&
            grep -Eq '^[[:digit:]]+([[:space:]]+[[:digit:]]+)*[[:space:]]*$' <<< "$output"; then
          return 0
        fi
      fi
      echo "$output" >&2
      grep -Eqi 'error: (closed|device offline)|device .*not found|no devices/emulators found|transport error|connection reset by peer' <<< "$output" || return 1
    fi
    sleep "$attempt"
  done
  return 1
}
second_start "${1:-3}"
