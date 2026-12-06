---
type: belief
id: frag-board-markers-are-ruled-by-the-harness-not-their-names
provenance: v3-board shadow-runner parity work — three marker-semantics corrections in one census leg (2026-12-05)
ts: 2026-12-05
---

# A board marker's semantics live in regression_lib.sh's check sites, not in its name (belief)

Reading a marker file's name and guessing its gate is how the v3
shadow runner drifted: `BACKEND_RUNTIME_ERROR`/`BACKEND_EXEC_ERROR`
look like stage gates and are never `grep`'d anywhere in the harness —
they are documentary negatives, and the pins (expected_patterns /
CONTAINS / expected_error.txt) do the matching. `LANGUAGES` looks like
a scoring gate and is only a cross-target capability record:
`KORU_CROSS_TARGETS` defaults off, so js/cs entries gate equivalence
checks that never run, while the zig path scores regardless. EXPECT
lines with unrecognized ops are silently ignored, not errors.
`EXPECT_TIMEOUT` inverts the verdict shape — the timeout firing IS the
pass. `SKIP`/`BENCHMARK` are honored at category granularity, not just
test granularity.

The rule for any reimplementation: grep the harness for where each
marker is actually read, and port THAT site. The marker algebra is the
spec, but the spec is the harness's control flow — names alone lie.

Verified 2026-12-05 against koru @ e95b62ccb: 010_BASIC_SYNTAX 24/25
scored-identical, 220_FLOW_CHECKER 24/24, PARSER_TEST ast-json path,
post.sh faithful exec — every divergence traced to a guessed gate the
harness never had.

Second lesson same day, from the 510_NEGATIVE_TESTS slice: pin files
on a negative test are a PRIORITY CHAIN, not a conjunction.
regression_lib.sh ~968-1108 tries expected.txt exact →
expected_patterns → EXPECT asserts → expected_error.txt substring,
first present wins and returns — so a stale secondary pin (legacy
error text, an aspirational CONTAINS) never fires when the golden
matches current reality. And when nothing pins the error, a
error[KORU…] diagnostic FAILS unpinned while a host error passes
bare. Also: run_regression.sh exports KORU_STDLIB/KORU_PATH
globally — module resolution depends on env the scorer must carry,
not just argv.

Third lesson, same slice: the stage ops are documentary ALL the way
down. want_fail gating compile-only was still wrong — a negative
that compiles clean is graded by its RUN (exit code + output pins),
not failed for compiling. 510_081 passes vacuously under bash:
every stage succeeded, actual.txt empty, expected_error.txt only
consulted on stage failure. Explicit compile-stage markers
(FRONTEND/BACKEND_COMPILE_ERROR) are the only ops that demand
compile failure; program death is crash-N unless EXPECT_TRAP, and
bash grades no run-failure output at all.

Fourth lesson, from 020_EVENTS_FLOWS: output capture is a
stream-interleaving contract, not two buffers. `> actual.txt 2>&1`
puts both streams on one fd in temporal order; capturing stdout and
stderr in separate pipes and concatenating reorders mixed-stream
output (020_064 writes "5" to stderr, "51/201" to stdout — golden is
"5\n51\n201", concat gives "51\n201\n5"). The run must exec under
`sh -c 'exec "$@" 2>&1'` so ordering is the kernel's, not mine.

Fifth lesson, from 440_RESOURCE_BRIDGE: the run phase's CWD is part
of the contract. Bash invokes `"$test_dir/output"` from $PWD — repo
root — with no cd; programs resolve repo-relative paths
("tests/regression/...") against it. Running from the test dir
silently breaks every path-shaped program, and worse, programs that
mkdir the repo-relative path create a NESTED tests/ skeleton inside
the test dir that later breaks post.sh's `[ -d "$TD" ]` probe —
pollution that outlives the run. Also PROF_ENV: post.sh tests get
KORU_PROFILE_PATH=<test_dir>/koru_profile.snapshot.json on the run,
with a /tmp/koru_profile.json copy fallback after.

Sixth lesson, at cutover: census the unscored set by ENTRY
SELECTION, not file presence. "~270 .kjs inputs need a node
pipeline" was a miscount — test_entry only ever picks input.kz or
input.k, every input.kjs coexists with a zig entry, and the files
are JS-equivalence companions inert under KORU_CROSS_TARGETS=off.
The unscored class was empty; the real remainder was ~8 stage-split
post.sh scripts and one unknown EXPECT op.
