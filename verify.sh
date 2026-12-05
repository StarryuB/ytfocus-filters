#!/usr/bin/env bash
# Verifies filters.json.sig against the public key in pubkey.pem.
set -euo pipefail
cd "$(dirname "$0")"
base64 -d filters.json.sig > /tmp/filters.sig.check
openssl dgst -sha256 -verify pubkey.pem -signature /tmp/filters.sig.check filters.json
rm -f /tmp/filters.sig.check
