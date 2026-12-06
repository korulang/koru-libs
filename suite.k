// suite.k — koru-libs regression suite (v3: self-describing tests).
//
// Run:  koruc suite test
//
// A case: an `expr` label + a JSON `source` block (the flag.declare idiom).
// This is a RUNNER — cases point at standalone koru test programs; nothing here
// touches the koru toolchain. Expectations live INLINE in each test file, in
// one of two adjacent spellings: declared norun markers collected from the
// test's own AST (koru/regressions:run() / :compile-fail(stage:) / :error(…) /
// :expect(…) / :leaks-allow(…); bare in a pure `.k`, `~`-prefixed in a host-
// embedded `.kz`/`.kjs`), or `//~` comment directives. A file uses one, never
// both. The suite stays pure composition. "kind" here is retired and rejected.

import koru/regressions

koru/regressions:case(gzip round-trip) {
  "file": "gzip/tests/roundtrip.kz"
}

koru/regressions:case(gzip one-shot round-trip) {
  "file": "gzip/tests/oneshot_roundtrip.kz"
}

koru/regressions:case(gzip malformed input is rejected) {
  "file": "gzip/tests/malformed_input.kz"
}

koru/regressions:case(gzip stream round-trip) {
  "file": "gzip/tests/stream_roundtrip.kz"
}

koru/regressions:case(gzip use-after-finish is rejected) {
  "file": "gzip/tests/deflate_use_after_finish.k",
  "category": ["c-libs", "smoke"],
  "tags": ["phantom-obligations"]
}

koru/regressions:case(signal external tick) {
  "file": "signal/tests/external_tick/input.kz",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "external-clock"]
}

koru/regressions:case(signal init surface) {
  "file": "signal/tests/init_surface/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "transform"]
}

koru/regressions:case(signal tick surface) {
  "file": "signal/tests/tick_surface/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "transform"]
}

koru/regressions:case(signal reference surface) {
  "file": "signal/tests/reference_surface/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "transform"]
}

koru/regressions:case(signal tick before init) {
  "file": "signal/tests/tick_before_init/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "error-path"]
}

koru/regressions:case(signal shape surface) {
  "file": "signal/tests/shape_surface/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "shape"]
}

koru/regressions:case(signal model spine) {
  "file": "signal/tests/model_spine/input.k",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "authoring"]
}

koru/regressions:case(signal two models) {
  "file": "signal/tests/two_models/input.kz",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "registry"]
}

koru/regressions:case(signal breath only build) {
  "file": "signal/tests/breath_only_build/input.kz",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "build"]
}

koru/regressions:case(signal two models build) {
  "file": "signal/tests/two_models_build/input.kz",
  "category": ["c-libs", "signal"],
  "tags": ["signal-processing", "build"]
}


koru/regressions:case(qr svg smoke) {
  "file": "qr/tests/svg_smoke.k",
  "category": ["qr"],
  "tags": ["svg", "encoder"]
}

koru/regressions:case(rails signing roundtrip) {
  "file": "rails/tests/signing_roundtrip.kz",
  "category": ["rails"],
  "tags": ["signing", "cookies", "csrf"]
}

koru/regressions:case(std parser smoke) {
  "file": "regressions/tests/stdparser/input.k",
  "category": ["stdlib", "parser"],
  "tags": ["std-parser", "runtime-input", "smoke"]
}

// ---- board side-by-side: koru/tests/regression marker-algebra cases ----
// Scored by DirScore (marker files), not inline expectations.

koru/regressions:case(board 010_002 simple event) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_002_simple_event/input.kz",
  "category": ["board", "core-language"]
}

koru/regressions:case(board 010_005 const typed values) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_005_const_typed_values/input.k",
  "category": ["board", "core-language"]
}

koru/regressions:case(board 010_020 eol comments) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_020_eol_comments/input.k",
  "category": ["board", "core-language"]
}

koru/regressions:case(board 010_062 const array index) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_062_const_array_index/input.k",
  "category": ["board", "core-language"]
}

koru/regressions:case(board 010_060 quoted branch) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_060_quoted_branch_with_space/input.kz",
  "category": ["board", "core-language"]
}

koru/regressions:case(board 010_054 println removed) {
  "file": "../koru/tests/regression/000_CORE_LANGUAGE/010_BASIC_SYNTAX/010_054_println_removed/input.kz",
  "category": ["board", "core-language"]
}
