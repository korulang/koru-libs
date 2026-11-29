import std/io
import koru/websocket

koru/websocket:client.connect(host: "ws.postman-echo.com", port: 443, path: "/raw")
    | ok c
        |> koru/websocket:client.send(conn: c, opcode: 1, payload: "hello ws")
        | ok c2
            |> koru/websocket:client.recv(conn: c2)
            | message m
                |> std/io:print.ln("got op={{ m.opcode:d }}")
                |> koru/websocket:client.close(conn: c2)
                | ok
                    |> std/io:print.ln("closed clean")
                | err ce
                    |> std/io:print.ln("close err: {{ ce.msg:s }}")
            | close cl
                |> std/io:print.ln("closed {{ cl.code:d }}")
                |> koru/websocket:client.close(cl.conn)
                | ok
                    |> std/io:print.ln("closed clean")
                | err ce
                    |> std/io:print.ln("close err: {{ ce.msg:s }}")
            | err e
                |> std/io:print.ln("recv err: {{ e.msg:s }}")
                |> koru/websocket:client.close(e.conn)
                | ok
                    |> std/io:print.ln("closed clean")
                | err ce2
                    |> std/io:print.ln("close err: {{ ce2.msg:s }}")
        | err e2
            |> std/io:print.ln("send err: {{ e2.msg:s }}")
            |> koru/websocket:client.close(e2.conn)
            | ok
                |> std/io:print.ln("closed clean")
            | err ce3
                |> std/io:print.ln("close err: {{ ce3.msg:s }}")
    | err e
        |> std/io:print.ln("connect err: {{ e.msg:s }}")
