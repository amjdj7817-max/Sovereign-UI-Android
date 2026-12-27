#!/usr/bin/env bash
set -euo pipefail

# Unified Android build script for local CLI and CI/CD (GitHub Actions / Codemagic).
# Usage:
#   ./build.sh                  # builds debug APK (default)
#   ./build.sh assembleDebug    # builds debug APK
#   ./build.sh assembleRelease  # builds release APK (requires signing env vars)
#   ./build.sh bundleRelease    # builds release AAB (requires signing env vars)

TASK="${1:-assembleDebug}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

echo "==> Preparing Gradle Wrapper..."
if [ -f "gradlew" ]; then
  sed -i 's/\r$//' gradlew || true
  chmod +x gradlew
else
  echo "ERROR: gradlew not found in $ROOT_DIR" >&2
  exit 1
fi

echo "==> Ensuring debug.keystore exists for debugConfig signing..."
if [ ! -f "debug.keystore" ]; then
  if [ -f "debug.keystore.base64" ]; then
    echo "    Decoding debug.keystore from debug.keystore.base64..."
    tr -d '\r\n ' < debug.keystore.base64 | base64 -d > debug.keystore
  elif command -v keytool >/dev/null 2>&1; then
    echo "    Generating standard Android debug.keystore with keytool..."
    keytool -genkeypair -noprompt \
      -keystore debug.keystore \
      -storepass android \
      -alias androiddebugkey \
      -keypass android \
      -keyalg RSA \
      -keysize 2048 \
      -validity 10000 \
      -dname "CN=Android Debug,O=Android,C=US"
  else
    echo "ERROR: Neither debug.keystore, debug.keystore.base64, nor keytool was found." >&2
    exit 1
  fi
fi

if [ "$TASK" = "assembleRelease" ] || [ "$TASK" = "bundleRelease" ]; then
  if [ -z "${STORE_PASSWORD:-}" ] || [ -z "${KEY_PASSWORD:-}" ]; then
    echo "ERROR: STORE_PASSWORD and KEY_PASSWORD environment variables are required for $TASK." >&2
    exit 1
  fi
fi

echo "==> Running ./gradlew $TASK ..."
./gradlew "$TASK" --stacktrace --no-daemon

echo "==> Build completed successfully. Outputs:"
find app/build/outputs -type f \( -name "*.apk" -o -name "*.aab" \) 2>/dev/null || true
