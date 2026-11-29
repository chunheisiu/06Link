#!/usr/bin/env bash
# Create a new fork release keystore under .private/ (never commit).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
mkdir -p .private
P12=.private/06link-release.p12
PASS_FILE=.private/06link-release-password.txt
ALIAS=06link-release

if [[ -f "$P12" ]]; then
  echo "Already exists: $P12 (delete first if you intend to replace it)" >&2
  exit 1
fi

read -r -s -p "New keystore password: " PASS
echo
read -r -s -p "Confirm password: " PASS2
echo
[[ "$PASS" == "$PASS2" ]] || { echo "Passwords do not match" >&2; exit 1; }

umask 077
printf '%s\n' "$PASS" >"$PASS_FILE"
keytool -genkeypair -keystore "$P12" -storetype PKCS12 -storepass "$PASS" -keypass "$PASS" \
  -alias "$ALIAS" -dname 'CN=06Link Fork Release,O=06Link Fork,C=HK' \
  -keyalg RSA -keysize 2048 -validity 10000 -noprompt
chmod 600 "$P12" "$PASS_FILE"

SHA=$(keytool -list -v -keystore "$P12" -storepass "$PASS" -alias "$ALIAS" \
  | awk -F': ' '/SHA256:/{print tolower($2); exit}' | tr -d ':')
echo "signing_certificate_sha256=$SHA"
printf '%s\n' "{\"signing_certificate_sha256\": \"$SHA\"}" > project.local.json
chmod 600 project.local.json
echo "Wrote project.local.json"
echo
echo "GitHub secret SIXLINK_RELEASE_PASSWORD = the password you chose"
if base64 --help 2>&1 | grep -q GNU; then
  echo "GitHub secret SIXLINK_RELEASE_P12_B64 = $(base64 -w0 "$P12")"
else
  echo "GitHub secret SIXLINK_RELEASE_P12_B64 = $(base64 <"$P12" | tr -d '\n')"
fi
echo "Optional: SIXLINK_SIGNING_CERT_SHA256 = $SHA (workflow can derive this)"