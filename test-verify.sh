#!/usr/bin/env bash
# Self-test of verify.sh with a throwaway key (never the real one). Run: ./test-verify.sh
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
openssl ecparam -name prime256v1 -genkey -noout -out "$w/k.pem" 2>/dev/null
openssl ec -in "$w/k.pem" -pubout -out "$w/pubkey.pem" 2>/dev/null
cp "$here/verify.sh" "$w/verify.sh"
fail=0
expect() { # expect ok|bad name
  if "$w/verify.sh" >/dev/null 2>&1; then got=ok; else got=bad; fi
  if [[ "$got" == "$1" ]]; then echo "PASS $2"; else echo "FAIL $2 (wanted $1, got $got)"; fail=1; fi
}
sign() { openssl dgst -sha256 -sign "$w/k.pem" -out "$w/s.der" "$w/filters.json" && base64 -w0 "$w/s.der" > "$w/filters.json.sig"; }
printf '{\n  "version": 1\n}\n' > "$w/filters.json"; sign
expect ok "one-line signature verifies"
fold -w 40 "$w/filters.json.sig" > "$w/wrapped"; cp "$w/wrapped" "$w/filters.json.sig"
expect bad "wrapped signature is rejected (the app would reject it)"
sign; echo "{}" > "$w/filters.json"
expect bad "edited file fails"
printf '\xef\xbb\xbf{\n  "version": 1\n}\n' > "$w/filters.json"; sign
expect bad "BOM is rejected even when signed"
printf '{\r\n  "version": 1\r\n}\r\n' > "$w/filters.json"; sign
expect bad "CRLF is rejected even when signed"
exit $fail
