# @korulang/websocket

WebSocket client over TLS (`wss://`) — RFC 6455 handshake, masked client
frames, server-frame parsing with continuation reassembly, auto-pong on
ping, clean close. Built for the Beji dispatcher Phase 2 (Discord gateway +
Nostr relays); the WS client is the shared primitive both need.

v0: `wss://` only (no plain-TCP client exists yet), no permessage-deflate
(Discord's `compress` is application-layer zlib-stream, consumer-side),
`Sec-WebSocket-Accept` not validated, `message` payload borrows conn buffers.

```k
import koru/websocket

koru/websocket:client.connect(host: "gateway.discord.gg", port: 443,
    path: "/?v=10&encoding=json")
    | ok c
        |> koru/websocket:client.send(c, opcode: 1, payload: "{}")
        | ok c2
            |> koru/websocket:client.recv(conn: c2)
            | message m |> … m.opcode / m.payload …
            | close cl |> …
            | err e |> …
    | err e |> …
```

`examples/01_echo.k` — live echo against `wss://ws.postman-echo.com/raw`.
