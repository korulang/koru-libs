import std/io
import koru/websocket

// Connect, send nothing, recv.timeout(800) — postman echo won't speak
// unsolicited, so the timeout branch must fire with the conn intact.
koru/websocket:client.connect(host: "ws.postman-echo.com", port: 443, path: "/raw")
    | ok c
        |> koru/websocket:client.recv.timeout(conn: c, ms: 800)
        | timeout c2
            |> std/io:print.ln("timeout fired — conn survived")
            |> koru/websocket:client.close(conn: c2)
            | ok
                |> std/io:print.ln("closed clean")
            | err ce
                |> std/io:print.ln("close err: {{ ce.msg:s }}")
        | message m
            |> std/io:print.ln("unexpected message op={{ m.opcode:d }}")
            |> koru/websocket:client.close(m.conn)
            | ok
                |> std/io:print.ln("closed clean")
            | err ce2
                |> std/io:print.ln("close err: {{ ce2.msg:s }}")
        | close cl
            |> std/io:print.ln("server closed {{ cl.code:d }}")
            |> koru/websocket:client.close(cl.conn)
            | ok
                |> std/io:print.ln("closed clean")
            | err ce3
                |> std/io:print.ln("close err: {{ ce3.msg:s }}")
        | err e
            |> std/io:print.ln("recv err: {{ e.msg:s }}")
            |> koru/websocket:client.close(e.conn)
            | ok
                |> std/io:print.ln("closed clean")
            | err ce4
                |> std/io:print.ln("close err: {{ ce4.msg:s }}")
    | err e
        |> std/io:print.ln("connect err: {{ e.msg:s }}")
