#!/usr/bin/env python3
"""Mirror of the app's FilterList.strOk on every decoded JSON string of filters.json (escapes like \\u2028 count).
Refused: Cc controls (U+0000-001F, 007F-009F; the css string may keep TAB, LF, CR), unpaired surrogates,
U+2028, U+2029, U+202A-202E, U+2066-2069. Allowed: other Cf (ZWSP/ZWNJ/ZWJ, LRM/RLM, 00AD, 2060, FE0F), Mn.
Keep in sync with FilterList.strOk in YTFocus. Usage: check-strings.py filters.json; exit 1 and a list on failure."""
import json, sys, unicodedata

def bad_char(c, allow_ws):
    o = ord(c)
    if unicodedata.category(c) == "Cc" and not (allow_ws and c in "\n\t\r"): return "control U+%04X" % o
    if 0xD800 <= o <= 0xDFFF: return "unpaired surrogate U+%04X" % o
    if o in (0x2028, 0x2029) or 0x202A <= o <= 0x202E or 0x2066 <= o <= 0x2069: return "line separator or bidi control U+%04X" % o
    return None

def walk(v, path, out, allow_ws=False):
    if isinstance(v, str):
        for i, c in enumerate(v):
            m = bad_char(c, allow_ws)
            if m: out.append("%s[%d]: %s" % (path, i, m)); break
    elif isinstance(v, dict):
        for k, x in v.items():
            walk(k, path + "{key}", out)
            walk(x, path + "." + str(k), out, allow_ws=(path == "$" and k == "css"))
    elif isinstance(v, list):
        for i, x in enumerate(v): walk(x, "%s[%d]" % (path, i), out)

def check(text):
    out = []
    walk(json.loads(text), "$", out)
    return out

if __name__ == "__main__":
    errs = check(open(sys.argv[1], encoding="utf-8").read())
    for e in errs: print("FAIL:", e, file=sys.stderr)
    sys.exit(1 if errs else 0)
