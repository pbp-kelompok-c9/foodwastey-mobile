#!/usr/bin/env bash
set -euo pipefail
: "${KEYSTORE_BASE64:?Missing KEYSTORE_BASE64}" "${STORE_PASSWORD:?Missing STORE_PASSWORD}"
: "${KEY_ALIAS:?Missing KEY_ALIAS}" "${KEY_PASSWORD:?Missing KEY_PASSWORD}" "${API_URL:?Missing API_URL}"
[[ "$API_URL" == https://?* ]] || { echo "API_URL must use HTTPS" >&2; exit 1; }
run_number=${1:?Missing build number}
umask 077
export RELEASE_STORE_FILE
RELEASE_STORE_FILE=$(mktemp)
trap 'rm -f "$RELEASE_STORE_FILE"' EXIT
printf '%s' "$KEYSTORE_BASE64" | base64 --decode > "$RELEASE_STORE_FILE"
# The previous Android previews used version codes up to 3.
flutter build apk --release --build-name="1.1.$run_number" --build-number="$((run_number + 3))" \
  --dart-define="API_BASE_URL=$API_URL"
