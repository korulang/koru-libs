// stt probe — load both engines, transcribe a real 16kHz f32le PCM file
// through each, print the JSON verbatim.
//
//   koruc run stt/tests/probe.k      (from the koru-libs repo root)

import libs/stt
import std/io

libs/stt:load(whistle: "/Users/larsde/.cache/cactus-needle/whistle/2.0.0/whistle.cact", cohere: "/Users/larsde/.cache/cohere-metal/nano")
| ready eng |> std/io:read-file(path: "/tmp/stt_probe.f32")
    | ok pcm |> libs/stt:transcribe(eng, engine: "both", pcm, language: "en", dict: "DICTATION\nPipeline")
        | ok json |> std/io:print.ln("both: {{ json:s }}") |> std/io:free(content: json) |> libs/stt:unload(eng)
        | err e |> std/io:print.ln("transcribe err: {{ e:s }}") |> libs/stt:unload(eng)
    | not-found |> std/io:print.ln("probe pcm missing") |> libs/stt:unload(eng)
    | failed e |> std/io:print.ln("read failed: {{ e:s }}") |> libs/stt:unload(eng)
| err e |> std/io:print.ln("load err: {{ e:s }}")
