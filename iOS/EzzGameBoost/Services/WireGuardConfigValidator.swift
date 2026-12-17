import Foundation

struct WireGuardConfigSummary {
    let addressCount: Int
    let peerCount: Int
    let hasDNS: Bool
    let hasEndpoint: Bool
}

enum WireGuardConfigValidator {
    static func validate(_ text: String) throws -> WireGuardConfigSummary {
        let lines = text.replacingOccurrences(of: "\r", with: "").components(separatedBy: "\n")
        var section = ""
        var interfaceKeys = Set<String>()
        var peerCount = 0
        var peerHasPublicKey = false
        var peerHasEndpoint = false
        var addresses = 0
        var hasDNS = false
        var hasEndpoint = false

        for raw in lines {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix(";") { continue }
            if line.hasPrefix("[") && line.hasSuffix("]") {
                if section == "Peer" && peerHasPublicKey { peerCount += 1 }
                section = String(line.dropFirst().dropLast()).capitalized
                if section == "Peer" {
                    peerHasPublicKey = false
                    peerHasEndpoint = false
                }
                continue
            }
            guard let split = line.firstIndex(of: "=") else { continue }
            let key = line[..<split].trimmingCharacters(in: .whitespaces).lowercased()
            let value = line[line.index(after: split)...].trimmingCharacters(in: .whitespaces)
            if section == "Interface" {
                interfaceKeys.insert(key)
                if key == "address" { addresses += value.split(separator: ",").count }
                if key == "dns" { hasDNS = !value.isEmpty }
            } else if section == "Peer" {
                if key == "publickey" { peerHasPublicKey = !value.isEmpty }
                if key == "endpoint" { peerHasEndpoint = !value.isEmpty; hasEndpoint = hasEndpoint || peerHasEndpoint }
            }
        }
        if section == "Peer" && peerHasPublicKey { peerCount += 1 }
        guard interfaceKeys.contains("privatekey"), addresses > 0, peerCount > 0 else {
            throw WireGuardValidationError.invalidConfiguration
        }
        return WireGuardConfigSummary(addressCount: addresses, peerCount: peerCount, hasDNS: hasDNS, hasEndpoint: hasEndpoint)
    }
}

enum WireGuardValidationError: LocalizedError {
    case invalidConfiguration
    var errorDescription: String? { "فایل WireGuard ناقص یا نامعتبر است." }
}
