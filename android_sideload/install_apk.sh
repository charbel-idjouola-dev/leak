#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

APK_PATH="${1:-build/app/outputs/flutter-apk/app-stealth-release.apk}"

if [ ! -f "$APK_PATH" ]; then
  echo "APK not found at $APK_PATH - run android_sideload/build_apk.sh first." >&2
  exit 1
fi

adb devices
adb install -r "$APK_PATH"

echo
echo "Installed. If this is the stealth flavor, there is no launcher"
echo "icon - open it with:"
echo '  adb shell am start -a android.intent.action.VIEW -d "ephemeral://pair"'
