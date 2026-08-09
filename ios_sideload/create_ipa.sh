#!/usr/bin/env bash
# Must run on macOS with Xcode installed - iOS builds cannot happen on
# Windows/Linux (see PROGRESS.md, this is a known blocker on this
# machine). Before running: open ios_sideload/ExportOptions.plist and
# replace REPLACE_WITH_YOUR_APPLE_TEAM_ID with your Apple Developer
# team ID.
set -euo pipefail

cd "$(dirname "$0")/.."

flutter build ios --release --no-codesign

xcodebuild -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -sdk iphoneos \
  -configuration Release \
  -archivePath build/ios/archive/Runner.xcarchive \
  archive

xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportOptionsPlist ios_sideload/ExportOptions.plist \
  -exportPath build/ios/ipa

echo
echo "IPA ready to sideload:"
echo "  build/ios/ipa/leak.ipa"
echo
echo "Install with: ios_sideload/install_ipa.sh"
