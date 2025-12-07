//
//  Network.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

public enum HTTPError: Error {
    case badURL, invalidResponse(Int), decodingError(Error), unknown(Error)
}

public final class Network {
    public static let shared = Network()
    private init() {}

    public func get<T: Decodable>(_ url: URL, headers: [String: String] = [:]) async throws -> T {
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        headers.forEach { req.setValue($1, forHTTPHeaderField: $0) }
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else {
            throw HTTPError.unknown(URLError(.badServerResponse))
        }
        guard 200..<300 ~= http.statusCode else {
            throw HTTPError.invalidResponse(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw HTTPError.decodingError(error)
        }
    }

    public func post<T: Decodable>(_ url: URL, payload: Data, headers: [String: String] = [:]) async throws -> T {
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        headers.forEach { req.setValue($1, forHTTPHeaderField: $0) }
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = payload
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else {
            throw HTTPError.unknown(URLError(.badServerResponse))
        }
        guard 200..<300 ~= http.statusCode else {
            throw HTTPError.invalidResponse(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw HTTPError.decodingError(error)
        }
    }
}
