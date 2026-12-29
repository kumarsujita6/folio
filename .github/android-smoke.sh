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
adb shell am force-stop "$app"
adb shell am start -W -n "$app/.MainActivity" | grep 'Status: ok'
sleep 8
adb shell pidof "$app"
