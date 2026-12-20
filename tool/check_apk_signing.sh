#!/usr/bin/env bash
# Fails when a built APK is not signed by the certificate recorded in
# tool/apk-signing.sha256. A different key means the tester has to uninstall the
# previous build and lose his data, so it must never ship unnoticed.
#
# Usage: tool/check_apk_signing.sh <apk> [<apk> ...]
set -euo pipefail

if [ "$#" -eq 0 ]; then
  echo "::error::no APK given to check"
  exit 1
fi

expected=$(tr -d '[:space:]' < "$(dirname "$0")/apk-signing.sha256")
if [ -z "$expected" ]; then
  echo "::error::tool/apk-signing.sha256 is empty"
  exit 1
fi

if [ -n "${ANDROID_HOME:-}" ] && [ -d "$ANDROID_HOME/build-tools" ]; then
  apksigner=$(ls -d "$ANDROID_HOME"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -1)
fi
if [ -z "${apksigner:-}" ] || [ ! -x "$apksigner" ]; then
  echo "::error::apksigner not found; cannot verify the signing certificate"
  exit 1
fi

status=0
for apk in "$@"; do
  digest=$("$apksigner" verify --print-certs "$apk" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -1)
  if [ "$digest" != "$expected" ]; then
    echo "::error::$apk is signed by $digest, expected $expected"
    status=1
  else
    echo "$(basename "$apk"): $digest (matches)"
  fi
done
exit "$status"
