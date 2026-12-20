//
//  APIClient.swift
//  CalendarDemo
//

import Foundation

/// Sends requests to the backend. Knows about HTTP and JSON, not about calendars.
nonisolated protocol APIClient: Sendable {
    func get<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response
}

nonisolated struct Endpoint: Hashable, Sendable {
    let path: String
    var queryItems: [URLQueryItem] = []
}

nonisolated enum APIError: Error, Equatable {
    case invalidResponse
    case unexpectedStatus(Int)
}

nonisolated struct URLSessionAPIClient: APIClient {
    let baseURL: URL
    var session: URLSession = .shared

    func get<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response {
        var url = baseURL.appending(path: endpoint.path)
        if !endpoint.queryItems.isEmpty {
            url.append(queryItems: endpoint.queryItems)
        }
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw APIError.unexpectedStatus(response.statusCode)
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}
