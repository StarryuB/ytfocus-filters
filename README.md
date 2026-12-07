# ytfocus-filters

Filter list for [YTFocus](https://github.com/StarryuB/YTFocus), an Android app that filters youtube.com in the browser.

`filters.json` holds the DOM selectors, the hide CSS and the default keyword presets. The app downloads it (at most once a day, using ETag) so selector fixes ship without a new APK. If a download fails or the file does not validate, the app keeps the last good list or the one bundled in the APK.

- `schema`: 1. `version`: integer that only goes up; the app ignores a list that is not newer.
- URL: https://raw.githubusercontent.com/StarryuB/ytfocus-filters/main/filters.json (fallback: https://cdn.jsdelivr.net/gh/StarryuB/ytfocus-filters@main/filters.json)

MIT license. No personal data in this repo.

## Signature
`filters.json.sig` is a base64 DER ECDSA P-256 / SHA-256 signature over the exact bytes of `filters.json`; the public key is `pubkey.pem` (also embedded in the app). The app rejects a list whose signature does not verify.
`./verify.sh` checks it with openssl and also fails (via check-strings.py, the same rule as the app strOk) on U+2028/2029, bidi controls U+202A-202E and U+2066-2069 or a control character, and fails on a wrapped (multi-line) signature, a BOM or CR in `filters.json`, because the app would reject those. `./test-verify.sh` tests verify.sh with a throwaway key. `.gitattributes` keeps git from changing line endings of the signed files. `FILTERS_SIGNING_KEY=/path/to/private.pem ./sign.sh` signs after a version bump. The private key is not in this repo.

## Fetching rules for the app
- Fetch `filters.json` and `filters.json.sig` from the same base URL, then verify before applying; on any failure try the next base.
- jsDelivr `@main` is cached per PoP and can serve mixed-age files for a while after a push (observed 2026-12-05: fresh `.sig` with a stale `filters.json`, signature fails). This is safe under verification (update is skipped) but means the fallback may lag.
- For an immutable fallback, pin the commit: `https://cdn.jsdelivr.net/gh/StarryuB/ytfocus-filters@<sha>/filters.json` (+ `.sig`), with `<sha>` from `https://api.github.com/repos/StarryuB/ytfocus-filters/commits/main`. Pinned files verify immediately after a push.
