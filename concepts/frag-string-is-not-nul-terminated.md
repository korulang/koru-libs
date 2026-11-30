---
type: belief
id: frag-string-is-not-nul-terminated
provenance: created 2026-11-29 after beji-dispatcher delivered a corrupted subscription URL live — get.string's mid-document subslice typed `string` reached CURLOPT_URL and libcurl read past value_end through the rest of the JSON doc into 0xaa heap before a chance NUL
ts: 2026-11-29
provenance-appended: 2026-11-29 audit widened the blast radius — same-day sweep of every koru-libs C boundary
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

Audit 2026-11-29 across koru-libs — same-day sweep, all `.ptr`-to-C sites:

- **curl** easy procs fixed (ec27540). **sqlite3**: `open`/`exec` already
  dupeZ'd; `open.pooled` and `prepare_cached` (`nByte=-1` reads to NUL)
  were the misses — fixed. **pq**: the whole package assumed termination —
  conninfo/sql/col/stmt-name/param values all dupeZ'd now (libpq has no
  length-carrying variant for most of these APIs). Verified by compiling
  `pq/tests/exec_query.k` against real libpq.
- **Audited safe**: yyjson, evp (HMAC/EVP all take ptr+len), gzip/zlib
  (avail_in/next_in), enet/udp (packet len), needle (already sentinel-aware
  via `sb[0..len :0]` casts), flat (internal pointers, not C text).
- **Not yet audited**: bcrypt, sse, docker, fly, vercel, mini, commander,
  kbd, svg, vaxis, raylib (`DrawText` ptrCasts look sentinel-shaped but
  unverified), ai, unikraft/*.
- **Adjacent defect, same family, FIXED same day**: pq's `err string` arms
  returned `std.mem.span(PQerrorMessage(...))` — conn-owned borrows that
  dangle on the next operation, and `get-result`'s `PQresultErrorMessage`
  arm was a live use-after-free (span taken, then `PQclear(res)`, then
  returned). All 11 arms now dupe-before-return; verified by compiling
  `pq/tests/exec_query.k` against real libpq. Termination and lifetime are
  sibling contracts — an audit for one should sweep for the other. Still
  open: `result.error`/`conn.error` accessors return live borrows by
  design (obligation-tracked), and the un-audited packages remain.

Open question for the toolchain: whether the surface should grow an
explicit `cstring`/`[*:0]const u8` spelling so C-boundary procs are
checked rather than convention-bound.
