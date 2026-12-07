#!/usr/bin/env bash
# Verifies filters.json.sig against the public key in pubkey.pem, the way the app does:
# the signature must be ONE line of plain base64 (the app uses the basic decoder, which fails on a line break inside),
# and the file must have no BOM and no CR (the signature covers the exact bytes).
set -euo pipefail
cd "$(dirname "$0")"
sig=$(cat filters.json.sig)
if [[ -z "$sig" || "$sig" =~ [[:space:]] ]]; then echo "FAIL: filters.json.sig must be one line of base64 with no spaces or line breaks" >&2; exit 1; fi
if [[ "$(head -c3 filters.json | od -An -tx1 | tr -d ' \n')" == "efbbbf" ]]; then echo "FAIL: filters.json starts with a BOM" >&2; exit 1; fi
if [[ -n "$(tr -cd '\r' < filters.json | head -c1)" ]]; then echo "FAIL: filters.json contains CR (line endings changed)" >&2; exit 1; fi
python3 check-strings.py filters.json || { echo "FAIL: filters.json holds a character the app refuses (control, line separator, bidi control)" >&2; exit 1; }
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
printf '%s' "$sig" | base64 -d > "$tmp"
openssl dgst -sha256 -verify pubkey.pem -signature "$tmp" filters.json
