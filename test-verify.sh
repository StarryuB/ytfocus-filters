#!/usr/bin/env bash
# Self-test of verify.sh with a throwaway key (never the real one). Run: ./test-verify.sh
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
openssl ecparam -name prime256v1 -genkey -noout -out "$w/k.pem" 2>/dev/null
openssl ec -in "$w/k.pem" -pubout -out "$w/pubkey.pem" 2>/dev/null
cp "$here/verify.sh" "$w/verify.sh"; cp "$here/check-strings.py" "$w/check-strings.py"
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

# characters the app refuses (FilterList.strOk), also when written as JSON escapes
for esc in '\u2028' '\u2029' '\u202a' '\u202e' '\u2066' '\u2069' '\u0000' '\u0085' '\ud800'; do
  printf '{\n  "version": 1,\n  "k": ["a%sb"]\n}\n' "$esc" > "$w/filters.json"; sign
  expect bad "refused character $esc"
done
printf '{\n  "version": 1,\n  "k": ["a\xe2\x80\xaeb"]\n}\n' > "$w/filters.json"; sign
expect bad "raw U+202E is refused"
for esc in '\u200b' '\u200c' '\u200d' '\u200e' '\u200f' '\u00ad' '\u2060' '\ufe0f' '\u0301'; do
  printf '{\n  "version": 1,\n  "k": ["a%sb"]\n}\n' "$esc" > "$w/filters.json"; sign
  expect ok "allowed character $esc"
done
printf '{\n  "version": 1,\n  "css": "a\\n\\tb\\r"\n}\n' > "$w/filters.json"; sign
expect ok "css may keep TAB, LF, CR"
printf '{\n  "version": 1,\n  "k": "a\\tb"\n}\n' > "$w/filters.json"; sign
expect bad "TAB outside css is refused"
exit $fail
