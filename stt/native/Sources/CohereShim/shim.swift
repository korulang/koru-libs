import Foundation
import Darwin
import CohereMetal

// C ABI for the koru `stt` package — needle-flavoured: init once, transcribe
// 16kHz mono f32le PCM, JSON result in a caller out-buffer, last_error for
// diagnostics. One Engine at a time (the model is not re-entrant); koice's
// event loop is serial so the lock is uncontended in practice.

private let lock = NSLock()
private var engine: Engine?
private var errBuf = [CChar](repeating: 0, count: 4096)

private func setError(_ message: String) -> Int32 {
    let bytes = Array(message.utf8)
    let n = min(bytes.count, errBuf.count - 1)
    for i in 0..<n { errBuf[i] = CChar(bitPattern: bytes[i]) }
    errBuf[n] = 0
    return -1
}

@_cdecl("cohere_init")
public func cohereInit(_ folder: UnsafePointer<CChar>?) -> Int32 {
    lock.lock()
    defer { lock.unlock() }
    do {
        let dir = folder.map { URL(fileURLWithPath: String(cString: $0)) } ?? Model.defaultFolder
        engine = try Engine(folder: dir)
        return 0
    } catch {
        return setError("cohere: \(error)")
    }
}

@_cdecl("cohere_shutdown")
public func cohereShutdown() -> Int32 {
    lock.lock()
    defer { lock.unlock() }
    engine = nil
    return 0
}

@_cdecl("cohere_last_error")
public func cohereLastError() -> UnsafePointer<CChar> {
    lock.lock()
    defer { lock.unlock() }
    return errBuf.withUnsafeBufferPointer { $0.baseAddress! }
}

// mode: 0 = clean (default), 1 = verbatim. Result JSON:
// {"engine":"cohere-nano","mode":"clean","text":"...","total_ms":12.3}
@_cdecl("cohere_transcribe")
public func cohereTranscribe(_ samples: UnsafePointer<Float>?, _ count: Int32,
                             _ mode: Int32, _ out: UnsafeMutablePointer<CChar>?,
                             _ outCap: Int32) -> Int32 {
    lock.lock()
    defer { lock.unlock() }
    guard let engine else { return setError("cohere: engine not loaded") }
    guard let samples, count > 0 else { return setError("cohere: bad pcm") }
    guard let out, outCap > 1 else { return setError("cohere: bad out buffer") }
    let audio = Array(UnsafeBufferPointer(start: samples, count: Int(count)))
    do {
        let m: Engine.Mode = (mode == 1) ? .verbatim : .clean
        let result = try engine.transcribe(audio, mode: m)
        let obj: [String: Any] = [
            "engine": "cohere-nano",
            "mode": m.rawValue,
            "text": result.text,
            "total_ms": (result.timing.total * 10000).rounded() / 1000,
        ]
        let utf8 = [UInt8](try JSONSerialization.data(withJSONObject: obj))
        let n = min(utf8.count, Int(outCap) - 1)
        utf8.withUnsafeBufferPointer { memcpy(out, $0.baseAddress, n) }
        out[n] = 0
        return 0
    } catch {
        return setError("cohere: \(error)")
    }
}
