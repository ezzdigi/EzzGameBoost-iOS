import Foundation
import Network

struct LatencyResult {
    let host: String
    let milliseconds: Int
}

enum NetworkDiagnostics {
    static func measureHTTPSLatency(host: String, timeout: TimeInterval = 5) async throws -> LatencyResult {
        let cleaned = host.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .split(separator: "/").first.map(String.init) ?? ""
        guard !cleaned.isEmpty, !cleaned.contains(" ") else { throw DiagnosticsError.invalidHost }

        return try await withCheckedThrowingContinuation { continuation in
            let connection = NWConnection(host: NWEndpoint.Host(cleaned), port: 443, using: .tcp)
            let started = DispatchTime.now()
            let lock = NSLock()
            var completed = false

            func finish(_ result: Result<LatencyResult, Error>) {
                lock.lock()
                guard !completed else { lock.unlock(); return }
                completed = true
                lock.unlock()
                connection.cancel()
                continuation.resume(with: result)
            }

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let elapsed = DispatchTime.now().uptimeNanoseconds - started.uptimeNanoseconds
                    finish(.success(LatencyResult(host: cleaned, milliseconds: Int(elapsed / 1_000_000))))
                case .failed(let error):
                    finish(.failure(error))
                case .cancelled:
                    break
                default:
                    break
                }
            }
            connection.start(queue: DispatchQueue.global(qos: .utility))
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
                finish(.failure(DiagnosticsError.timeout))
            }
        }
    }
}

enum DiagnosticsError: LocalizedError {
    case invalidHost
    case timeout
    var errorDescription: String? {
        switch self {
        case .invalidHost: return "دامنه معتبر وارد کنید."
        case .timeout: return "پاسخی از سرور دریافت نشد."
        }
    }
}
