#!/usr/bin/env bash
# Uploads the Android signing key and passwords to GitHub Actions secrets.
#
# Prerequisites:
#   1. GitHub CLI installed: https://cli.github.com/
#   2. Logged in: gh auth login
#   3. Run from anywhere inside the project.
#
# The values are read from android/key.properties and are never printed.
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required: https://cli.github.com/" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Run 'gh auth login' first." >&2
  exit 1
fi

KEYSTORE="android/app/upload-keystore.jks"
PROPERTIES="android/key.properties"

if [ ! -f "$KEYSTORE" ] || [ ! -f "$PROPERTIES" ]; then
  echo "Missing $KEYSTORE or $PROPERTIES." >&2
  exit 1
fi

store_password=$(sed -n 's/^storePassword=//p' "$PROPERTIES")
key_password=$(sed -n 's/^keyPassword=//p' "$PROPERTIES")
key_alias=$(sed -n 's/^keyAlias=//p' "$PROPERTIES")

base64 -w0 "$KEYSTORE" | gh secret set ANDROID_KEYSTORE_BASE64
printf '%s' "$store_password" | gh secret set ANDROID_KEYSTORE_PASSWORD
printf '%s' "$key_password" | gh secret set ANDROID_KEY_PASSWORD
printf '%s' "$key_alias" | gh secret set ANDROID_KEY_ALIAS

echo "GitHub Actions signing secrets are set."
