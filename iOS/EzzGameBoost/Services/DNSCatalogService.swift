import Foundation

struct PublicDNSResolver: Decodable, Identifiable {
    var id: String { ip }
    let ip: String
    let countryID: String?
    let reliability: Double?
    let dnssec: Bool?

    enum CodingKeys: String, CodingKey {
        case ip, reliability, dnssec
        case countryID = "country_id"
    }
}

actor DNSCatalogService {
    static let shared = DNSCatalogService()
    private let url = URL(string: "https://public-dns.info/nameservers.json")!

    func loadHealthy(countryCode: String? = nil, minimumReliability: Double = 0.90) async throws -> [PublicDNSResolver] {
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw DNSCatalogError.unavailable
        }
        let all = try JSONDecoder().decode([PublicDNSResolver].self, from: data)
        return all.filter { resolver in
            let validIP = resolver.ip.contains(".") || resolver.ip.contains(":")
            let reliable = (resolver.reliability ?? 0) >= minimumReliability
            let countryMatches = countryCode == nil || resolver.countryID?.uppercased() == countryCode?.uppercased()
            return validIP && reliable && countryMatches
        }
    }
}

enum DNSCatalogError: LocalizedError {
    case unavailable
    var errorDescription: String? { "دریافت فهرست DNS در حال حاضر ممکن نیست." }
}
