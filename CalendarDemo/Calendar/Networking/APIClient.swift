//
//  APIClient.swift
//  CalendarDemo
//

import Foundation

/// Sends requests to the backend. Knows about HTTP and JSON, not about calendars.
nonisolated protocol APIClient: Sendable {
    /// Fetches an endpoint and decodes its JSON body.
    /// - Throws: `APIError` for a bad response, `URLError` if the request fails,
    ///   or `DecodingError` if the JSON doesn't match `Response`.
    func get<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response
}

/// What to request, without the server address, so the same endpoint works in any environment.
nonisolated struct Endpoint: Hashable, Sendable {
    /// Relative to the client's base URL, e.g. `calendar/days`.
    let path: String
    var queryItems: [URLQueryItem] = []
}

nonisolated enum APIError: Error, Equatable {
    /// The response wasn't HTTP.
    case invalidResponse
    /// The server answered with a status code outside 200–299.
    case unexpectedStatus(Int)
}

/// Production client. Add headers that every request needs, such as authentication, in `get`.
nonisolated struct URLSessionAPIClient: APIClient {
    let baseURL: URL
    /// Injectable so that tests can answer requests without a network.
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
        // URLSession only throws when the request itself fails, so error statuses need checking here.
        guard (200..<300).contains(response.statusCode) else {
            throw APIError.unexpectedStatus(response.statusCode)
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}
