---
type: belief
id: frag-string-is-not-nul-terminated
provenance: created 2026-11-29 after beji-dispatcher delivered a corrupted subscription URL live — get.string's mid-document subslice typed `string` reached CURLOPT_URL and libcurl read past value_end through the rest of the JSON doc into 0xaa heap before a chance NUL
ts: 2026-11-29
---

# Koru `string` lowers to `[]const u8` — no sentinel, no NUL-termination contract

`string` is len-based slice text. Any proc body handing a `string` (or
`string<*@scoped>`) pointer to a C API that expects a NUL-terminated
`[*:0]const u8` / `char*` must `dupeZ` first — `url.ptr` alone is a
mid-buffer pointer with garbage after `len`.

Measured 2026-11-29, twice in one day:

- `json.gets:get.string` returns `json[value_start..value_end]` — honest
  `[]const u8`, but pointing into the middle of a document. Through
  curl's easy path the subscription URL arrived at the wire as
  `/hook","secret":"s3cr3t",...%aa%aa...` — curl consumed the rest of the
  JSON plus uninitialized heap until a chance zero byte. fmt:ln- and
  env-produced strings survived only because their backing buffers
  happened to terminate soon after.
- The same file already had the right pattern in `multi.add`
  (`dupeZ(u8, url)`); the easy procs (`get`, `post`, `post.with-headers`)
  did not. Fixed 2026-11-29 — dupeZ at every CURLOPT_URL site;
  POSTFIELDS stays bare because CURLOPT_POSTFIELDSIZE pins the count.

The general rule: **the C boundary is where termination is owed, not the
producer.** Any `~proc|zig` passing string text to a C library
(curl, sqlite, zlib, a syscall) audits for `dupeZ`/`allocPrintSentinel`
before trusting `.ptr`. Header strings already did this
(`allocPrintSentinel(..., 0)`); URLs did not.

Open question for the toolchain: whether the surface should grow an
explicit `cstring`/`[*:0]const u8` spelling so C-boundary procs are
checked rather than convention-bound.
