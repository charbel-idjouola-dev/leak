#!/usr/bin/env bash
# Builds a release APK. Defaults to the "stealth" flavor (no launcher
# icon, ephemeral:// deep link only) - the actual sideload
# distribution build. Pass "dev" to build the flavor that keeps the
# launcher icon for day-to-day testing:
#   android_sideload/build_apk.sh dev
#
# Run android_sideload/generate_keystore.sh once first, or this falls
# back to debug signing (fine for local testing, not for a build
# meant to persist and receive updates).
set -euo pipefail

cd "$(dirname "$0")/.."

FLAVOR="${1:-stealth}"

flutter build apk --release --flavor "$FLAVOR" -t lib/main.dart

APK_PATH="build/app/outputs/flutter-apk/app-${FLAVOR}-release.apk"
echo
echo "APK ready to sideload:"
echo "  $APK_PATH"
echo
echo "Install with: android_sideload/install_apk.sh \"$APK_PATH\""
