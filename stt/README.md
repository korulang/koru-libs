# @korulang/stt

On-device speech transcription for Koru behind one phantom obligation —
two engines, one `*Engines<ready!>` token:

- **Whistle** (Cactus-Compute, `libneedle.dylib`, CPU) — `whistle.cact`
  weights, keyword biasing, 7 languages.
- **Cohere Transcribe 2 Nano** (`libcohere.dylib`, hand-written Metal over
  [BradleyFarquharson/cohere-metal](https://github.com/BradleyFarquharson/cohere-metal),
  GPU) — English clean/verbatim, word-level timestamps upstream.

```koru
import libs/stt

libs/stt:load(whistle: "whistle.cact", cohere: "~/.cache/cohere-metal/nano")
| ready eng |> libs/stt:transcribe(eng, "both", pcm, language: "en")
    | ok json |> ... |> libs/stt:unload(eng)
    | err e |> ... |> libs/stt:unload(eng)
| err e |> ...
```

- `load` reads the `.cact` weights and inits the cohere engine; `unload`
  discharges the token and resets both dylibs. Transcribing with no engine
  loaded is a compile error.
- `transcribe`'s `engine` arg is `"whistle"`, `"nano"`, or `"both"`, each
  accepting a `-verbatim` suffix (nano only). `"both"` runs both engines and
  returns `{"engine":"both","mode":...,"text":<nano>,"whistle_text":<whistle>}`
  — `text` is what you paste, `whistle_text` is the side-by-side record.
- Results are JSON verbatim from each engine (same contract as
  `libs/needle`): whistle gives `{"text","language","ttft_ms","decode_tps"}`,
  nano gives `{"engine","mode","text","total_ms"}`.
- `pcm` is raw 16kHz mono little-endian f32 for both. `language` and
  `keywords` apply to whistle only; nano ignores them today.

- `dict` is a newline-separated user lexicon applied as deterministic
  post-correction to both engines. Plain lines are canonical-only;
  `Canonical | alias, alias` maps exact mishearings to canonical casing, and
  `#` starts a comment. Before whistle keyword biasing, the same lexicon is
  normalized so canonicals and aliases reach needle as individual terms — the
  raw `|` syntax never does. Nano has no engine-native biasing surface, so the
  shared correction pass is its lexicon mechanism.

## Native libraries

`~/.local/lib/libneedle.dylib` (Cactus) and `~/.local/lib/libcohere.dylib`
(this repo's `native/` SwiftPM shim over cohere-metal). Build the shim with
`swift build -c release` in `native/` and copy
`.build/release/libcohere.dylib` to `~/.local/lib/`. The cohere-metal clone
is a sibling of this repo (`~/src/cohere-metal`); its weights export to
`~/.cache/cohere-metal/nano` via `tools/export.py`.
