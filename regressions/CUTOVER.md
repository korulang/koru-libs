# Regression board — v3 cutover state

`regressions/index.kz` `DirScore` is the Zig-path scorer. Cutover
authorization: t102, 2026-12-06 — covered classes score natively,
bash `run_regression.sh` retained only for the enumerated unscored
set. Reversible: bash is untouched; this branch is additive.

## Invocation

    koruc suite.k test --root ../koru/tests/regression/<category> --category discovered

Category-parallel: test dirs are disjoint, so N `koruc suite.k test`
processes on different categories run concurrently. Warm the backend
build once first (first invocation compiles ~40s; later runs cache-hit).

## Covered (verdict-faithful, evidence below)

- Input selection `input.kz > input.k` (bash `test_entry` parity)
- `MUST_RUN` + `expected.txt` golden (trailing-ws trim, combined
  stdout+stderr via `sh -c 'exec "$@" 2>&1'` — temporal interleave)
- `expected_patterns.txt` ERE-per-line via `grep -Eq`
- `MUST_ERROR` / `EXPECT` negatives: `!compiled_ok` → first-pin-wins
  chain `expected.txt → expected_patterns → EXPECT asserts →
  expected_error.txt` (regression_lib.sh ~968-1108); unpinned
  `error[KORU…]` fails, host errors pass bare; stage ops
  (FRONTEND/BACKEND_COMPILE_ERROR) demand compile failure,
  BACKEND_RUNTIME/EXEC are documentary — compile-OK negatives grade
  at run (crash-N unless EXPECT_TRAP)
- `PARSER_TEST` → `koruc --ast-json` + byte-diff vs `expected.json`
- `post.sh` faithful exec (`KORU_INPUT`, koru-bin PATH, test-dir cwd,
  `post.log`); `actual.txt` materialized; `a.out`→`output` copied;
  `KORU_PROFILE_PATH` for post.sh tests
- `COMPILE_ONLY`, `EXPECT_TRAP`, `EXPECT_TIMEOUT` (5s designed-hang),
  `ARGS`/`STDIN`/`COMPILER_FLAGS` feeds, leak gate on combined output
- Run phase: cwd = repo root (`$test_dir/output` from `$PWD`),
  timeout 30s/5s, env exports `KORU_STDLIB`/`KORU_PATH`
- State markers `TODO`/`SKIP`/`BROKEN`/`BENCHMARK` at test AND
  category level (ancestor walk)

## Unscored — bash retained for these

- `post.sh` scripts reading stage-split stderr (`backend.err`,
  `backend.out`, `compile_kz.err`, `ast.err`) — fused koruc doesn't
  write them; content-grep gate keeps them honestly unscored (~8)
- `EXPECT=COMPILES` — op neither harness recognizes (510_074)
- `.kjs` inputs — RESOLVED as non-issue: all 270 `input.kjs` files
  coexist with `.kz`/`.k` entries; `test_entry` never selects them;
  they are JS-equivalence companions inert on the default Zig board
  (`KORU_CROSS_TARGETS=off`). No node pipeline needed for cutover.

## Evidence — shadow slices, verdict-by-verdict vs bash markers

| slice | scored | result |
|---|---|---|
| 010_BASIC_SYNTAX | 22 | 22/22 identical |
| 220_FLOW_CHECKER | 24 | 24/24 identical |
| 510_NEGATIVE_TESTS | 60 | 60 green + 3 bash-parity unscored |
| 020_EVENTS_FLOWS | 40 | 40 green + 4 bash-parity unscored |
| 440_RESOURCE_BRIDGE | 63 | 63/63 green, zero markers |

~209 scored tests, zero unresolved divergences. Divergences found and
fixed root-caused: pin priority chain, env exports, stage-op semantics,
stream interleaving, run cwd, profiler env (commits through `7fe35f2`).
