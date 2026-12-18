import Foundation
import CryptoKit

struct SubscriptionLogin: Decodable {
    let ok: Bool
    let token: String?
    let expires: String?
    let daysLeft: Int?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case ok, token, expires, error
        case daysLeft = "days_left"
    }
}

struct SubscriptionStatus: Decodable {
    let active: Bool
    let expires: String?
    let daysLeft: Int?

    enum CodingKeys: String, CodingKey {
        case active, expires
        case daysLeft = "days_left"
    }
}

struct GamingServerEntry: Identifiable, Decodable {
    var id: String { name }
    let name: String
    let conf: String?
    let url: String?
    let group: String?
    let displayName: String?
    let country: String?
    let city: String?
    let flag: String?

    enum CodingKeys: String, CodingKey {
        case name, conf, url, group, displayName, country, city, flag
    }
}

struct GamingServerCatalog: Decodable {
    let configs: [GamingServerEntry]
}

struct V2ServerEntry: Identifiable {
    let id: String
    let name: String
    let link: String
    let group: String?
    let country: String?
    let city: String?
}

final class SubscriptionService {
    static let shared = SubscriptionService()
    private let api = URL(string: "https://ezzgame.ir/ezzsub/api.php")!
    private init() {}

    func login(username: String, password: String) async throws -> SubscriptionLogin {
        var components = URLComponents(url: api, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "a", value: "login")]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        let device = deviceIdentifier()
        let values = ["u": username, "p": password, "d": device]
        request.httpBody = values.map { key, value in
            "\(key)=\(formEncode(value))"
        }.joined(separator: "&").data(using: .utf8)
        let result: SubscriptionLogin = try await perform(request)
        guard result.ok, let token = result.token, !token.isEmpty else {
            throw APIError.serverMessage(result.error ?? "ورود ناموفق بود.")
        }
        try KeychainStore.save(token, account: "subscription-token")
        return result
    }

    func status() async throws -> SubscriptionStatus {
        let token = try sessionToken()
        let request = URLRequest(url: endpoint(action: "status", token: token))
        return try await perform(request)
    }

    func gamingServers(file: String) async throws -> GamingServerCatalog {
        let token = try sessionToken()
        let request = URLRequest(url: endpoint(action: "list", token: token, file: file))
        return try await perform(request)
    }

    func v2Servers() async throws -> [V2ServerEntry] {
        let token = try sessionToken()
        let url = endpoint(action: "list", token: token, file: "v2ray.json")
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.invalidResponse
        }
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw APIError.decoding
        }
        var result: [V2ServerEntry] = []
        let configs = root["configs"] as? [[String: Any]] ?? []
        for (index, item) in configs.enumerated() {
            let link = ["link", "uri", "url", "config", "conf", "vless", "vmess", "trojan", "ss"]
                .compactMap { item[$0] as? String }
                .first { $0.contains("://") } ?? ""
            guard ["vless://", "vmess://", "trojan://", "ss://"].contains(where: { link.lowercased().hasPrefix($0) }) else { continue }
            let name = (item["displayName"] as? String).flatMap { $0.isEmpty ? nil : $0 }
                ?? (item["name"] as? String).flatMap { $0.isEmpty ? nil : $0 }
                ?? "V2Gaming \(index + 1)"
            result.append(V2ServerEntry(id: "v2-\(index)-\(name)", name: name, link: link,
                                        group: item["group"] as? String,
                                        country: item["country"] as? String,
                                        city: item["city"] as? String))
        }
        let links = root["links"] as? [String] ?? []
        for (index, link) in links.enumerated() where ["vless://", "vmess://", "trojan://", "ss://"].contains(where: { link.lowercased().hasPrefix($0) }) {
            result.append(V2ServerEntry(id: "v2-link-\(index)", name: "V2Gaming \(index + 1)", link: link, group: nil, country: nil, city: nil))
        }
        return result
    }

    func logout() {
        KeychainStore.delete(account: "subscription-token")
    }

    func sessionToken() throws -> String {
        guard let token = KeychainStore.read(account: "subscription-token"), !token.isEmpty else {
            throw APIError.notAuthenticated
        }
        return token
    }

    private func endpoint(action: String, token: String, file: String? = nil) -> URL {
        var parts = URLComponents(url: api, resolvingAgainstBaseURL: false)!
        var items = [URLQueryItem(name: "a", value: action), URLQueryItem(name: "t", value: token)]
        if let file { items.append(URLQueryItem(name: "f", value: file)) }
        parts.queryItems = items
        return parts.url!
    }

    private func formEncode(_ value: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._*")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
    }

    private func deviceIdentifier() -> String {
        let account = "device-seed"
        let seed: String
        if let existing = KeychainStore.read(account: account) {
            seed = existing
        } else {
            let created = UUID().uuidString
            try? KeychainStore.save(created, account: account)
            seed = created
        }
        let digest = SHA256.hash(data: Data(("ezzgb|" + seed).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        var request = request
        request.timeoutInterval = 15
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 { logout() }
            throw APIError.httpStatus(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}

enum APIError: LocalizedError {
    case notAuthenticated
    case invalidResponse
    case httpStatus(Int)
    case decoding
    case serverMessage(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "ابتدا وارد حساب کاربری شوید."
        case .invalidResponse: return "پاسخ سرور معتبر نیست."
        case .httpStatus(401): return "نشست حساب کاربری منقضی شده است."
        case .httpStatus(let code): return "خطای سرور (HTTP \(code))."
        case .decoding: return "ساختار پاسخ سرور قابل‌خواندن نیست."
        case .serverMessage(let message): return message
        }
    }
}
