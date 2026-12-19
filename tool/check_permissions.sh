#!/bin/sh
# Fails when AndroidManifest.xml requests a permission that is not in the baseline.
set -eu
manifest="android/app/src/main/AndroidManifest.xml"
baseline="android/permission-baseline.txt"
[ -f "$manifest" ] || { echo "manifest not found: $manifest"; exit 1; }
requested=$(grep -o 'android\.permission\.[A-Z_]*' "$manifest" | sort -u || true)
failed=0
for perm in $requested; do
  if ! grep -v '^#' "$baseline" | grep -qx "$perm"; then
    echo "::error::permission '$perm' is not in android/permission-baseline.txt"
    failed=1
  fi
done
[ "$failed" -eq 0 ] || exit 1
echo "permissions ok"
