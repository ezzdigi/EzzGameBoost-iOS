import Foundation

/// API adapter placeholder. Implement using verified panel endpoints and schemas.
actor APIClient {
    static let shared = APIClient()
    private init() {}

    func get<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        throw APIError.notConfigured(path)
    }
}

enum APIError: Error {
    case notConfigured(String)
}