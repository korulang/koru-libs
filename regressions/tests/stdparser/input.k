// std/parser smoke for the koru-libs runner: strict whole-input success and
// furthest-failure behavior on literals, plus runtime text obtained through
// std/fs:read-lines and parsed inside the line effect. This pins the pure .k
// self-describing regression path, module resolution, parser generation,
// runtime-file input, nested branch delivery, output pins, and leak gate.

import koru/regressions

koru/regressions:run()
koru/regressions:expect(text: "literal v=42")
koru/regressions:expect(text: "literal err 1:4")
koru/regressions:expect(text: "file v=42")
koru/regressions:expect(text: "file v=7")

import std/parser
import std/io
import std/fs

std/parser:grammar(nums)
! value v |> std/parser:match(v)
    | `-?[0-9]+` n -> n
    | array a -> a
! array a |> std/parser:match(a)
    | `\[` _ |> std/parser:sub(value): v |> std/parser:lit("]") -> v

std/parser:parse("[42]", grammar: nums)
| value { leaf } |> std/io:print.ln("literal v={{ leaf:s }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("literal err {{ line:d }}:{{ col:d }} expected {{ expected:s }} found {{ found:s }}")

std/parser:parse("[42", grammar: nums)
| value { leaf } |> std/io:print.ln("literal v={{ leaf:s }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("literal err {{ line:d }}:{{ col:d }} expected {{ expected:s }} found {{ found:s }}")

std/fs:read-lines(path: "input.txt")
! line l |> std/parser:parse(l, grammar: nums)
    | value { leaf } |> std/io:print.ln("file v={{ leaf:s }}")
    | parse-error { line, col, expected, found } |> std/io:print.ln("file err {{ line:d }}:{{ col:d }} expected {{ expected:s }} found {{ found:s }}")
| done _ |> _
| failed e |> std/io:print.ln("FAILED {{ e:s }}")
