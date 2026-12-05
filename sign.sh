#!/usr/bin/env bash
# Signs filters.json with ECDSA P-256 / SHA-256. Usage: FILTERS_SIGNING_KEY=/path/to/private.pem ./sign.sh
# Output: filters.json.sig = base64 of the DER signature over the exact bytes of filters.json.
# ECDSA signatures are randomised, so two runs give different .sig files; both verify. The key never lives in this repo.
set -euo pipefail
cd "$(dirname "$0")"
: "${FILTERS_SIGNING_KEY:?set FILTERS_SIGNING_KEY to the private key path}"
ver=$(python3 -c 'import json;print(json.load(open("filters.json"))["version"])')
echo "signing filters.json version $ver"
openssl dgst -sha256 -sign "$FILTERS_SIGNING_KEY" -out /tmp/filters.sig.der filters.json
base64 -w0 /tmp/filters.sig.der > filters.json.sig
rm -f /tmp/filters.sig.der
./verify.sh
