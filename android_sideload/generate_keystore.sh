#!/usr/bin/env bash
# Generates a release signing keystore for local sideloading. Run this
# ONCE, then keep android/leak-release.jks and android/key.properties
# private - both are gitignored already. Losing them means future
# release builds can no longer update an already-installed copy on a
# device (Android requires matching signatures for in-place updates).
set -euo pipefail

cd "$(dirname "$0")/.."

KEYSTORE_PATH="android/leak-release.jks"
KEY_PROPERTIES_PATH="android/key.properties"
KEY_ALIAS="leak"

if [ -f "$KEYSTORE_PATH" ]; then
  echo "Keystore already exists at $KEYSTORE_PATH - refusing to overwrite it." >&2
  exit 1
fi

keytool -genkeypair -v \
  -keystore "$KEYSTORE_PATH" \
  -alias "$KEY_ALIAS" \
  -keyalg RSA -keysize 2048 -validity 10000

read -rsp "Re-enter the keystore password you just chose (for key.properties): " STORE_PASSWORD
echo
read -rsp "Re-enter the key password you just chose (usually the same): " KEY_PASSWORD
echo

cat > "$KEY_PROPERTIES_PATH" <<EOF
storePassword=$STORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=$KEY_ALIAS
storeFile=../leak-release.jks
EOF

echo "Wrote $KEY_PROPERTIES_PATH (gitignored). Release builds will now be signed for real."
