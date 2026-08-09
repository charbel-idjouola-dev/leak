#!/usr/bin/env bash
# Installs the IPA onto a connected iOS device. Requires macOS with
# Xcode 15+ (for `xcrun devicectl`).
set -euo pipefail

cd "$(dirname "$0")/.."

IPA_PATH="${1:-build/ios/ipa/leak.ipa}"
DEVICE_UDID="${2:-}"

if [ ! -f "$IPA_PATH" ]; then
  echo "IPA not found at $IPA_PATH - run ios_sideload/create_ipa.sh first." >&2
  exit 1
fi

if [ -z "$DEVICE_UDID" ]; then
  echo "Usage: $0 [ipa_path] <device_udid>" >&2
  echo "Find your device UDID with: xcrun devicectl list devices" >&2
  exit 1
fi

xcrun devicectl device install app --device "$DEVICE_UDID" "$IPA_PATH"
