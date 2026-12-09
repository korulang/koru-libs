// Dictionary correction fixtures — no audio, no network. Plain lines pin the
// backward-compatible canonical-only format; alias lines pin exact mishearing
// correction. The bias seam proves alias syntax is expanded before needle.

import libs/stt
import std/io

libs/stt:dict.correct(json: "{\"text\":\"KOICE is ready.\"}", dict: "KOICE\n"): a |> std/io:print.ln("plain-correct-start: {{ a:s }}") |> std/io:free(content: a)
libs/stt:dict.correct(json: "{\"text\":\"I use KOICE every day.\"}", dict: "KOICE\n"): b |> std/io:print.ln("plain-correct-middle: {{ b:s }}") |> std/io:free(content: b)
libs/stt:dict.correct(json: "{\"text\":\"I use Coise every day.\"}", dict: "KOICE\n"): c |> std/io:print.ln("plain-coise-middle: {{ c:s }}") |> std/io:free(content: c)
libs/stt:dict.correct(json: "{\"text\":\"I use Cois every day.\"}", dict: "KOICE | Cois, Coise\n"): d |> std/io:print.ln("alias-cois-middle: {{ d:s }}") |> std/io:free(content: d)
libs/stt:dict.correct(json: "{\"text\":\"At the end I say Cois.\"}", dict: "KOICE | Cois, Coise\n"): e |> std/io:print.ln("alias-cois-end: {{ e:s }}") |> std/io:free(content: e)
libs/stt:dict.correct(json: "{\"text\":\"Cois should start a sentence.\"}", dict: "KOICE | Cois, Coise\n"): f |> std/io:print.ln("alias-cois-start: {{ f:s }}") |> std/io:free(content: f)
libs/stt:dict.correct(json: "{\"text\":\"I use Coise every day.\"}", dict: "KOICE | Cois, Coise\n"): g |> std/io:print.ln("alias-coise-middle: {{ g:s }}") |> std/io:free(content: g)
libs/stt:dict.correct(json: "{\"text\":\"wispr flow is multiword.\"}", dict: "Wispr Flow\n"): i |> std/io:print.ln("plain-multiword-case: {{ i:s }}") |> std/io:free(content: i)
libs/stt:dict.correct(json: "{\"text\":\"Flow should not match inside airflow.\"}", dict: "Flow\n"): j |> std/io:print.ln("plain-boundary: {{ j:s }}") |> std/io:free(content: j)
libs/stt:dict.bias(dict: "# comment\nKOICE | Cois, Coise\nKoru\n"): h |> std/io:print.ln("bias-begin:{{ h:s }}bias-end") |> std/io:free(content: h)
