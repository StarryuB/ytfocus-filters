# ytfocus-filters

Filter list for [YTFocus](https://github.com/StarryuB/YTFocus), an Android app that filters youtube.com in the browser.

`filters.json` holds the DOM selectors, the hide CSS and the default keyword presets. The app downloads it (at most once a day, using ETag) so selector fixes ship without a new APK. If a download fails or the file does not validate, the app keeps the last good list or the one bundled in the APK.

- `schema`: 1. `version`: integer that only goes up; the app ignores a list that is not newer.
- URL: https://raw.githubusercontent.com/StarryuB/ytfocus-filters/main/filters.json (fallback: https://cdn.jsdelivr.net/gh/StarryuB/ytfocus-filters@main/filters.json)

MIT license. No personal data in this repo.

## Signature
`filters.json.sig` is a base64 DER ECDSA P-256 / SHA-256 signature over the exact bytes of `filters.json`; the public key is `pubkey.pem` (also embedded in the app). The app rejects a list whose signature does not verify.
`./verify.sh` checks it with openssl. `FILTERS_SIGNING_KEY=/path/to/private.pem ./sign.sh` signs after a version bump. The private key is not in this repo.
