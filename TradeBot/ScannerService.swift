//
//  ScannerService.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

/// ScannerService queries DEX Screener (or alternative) for new pairs on Solana.
/// NOTE: Replace endpoint with the correct API endpoints for new-pair discovery / or use Helius streaming/webhook.
public final class ScannerService {
    public static let shared = ScannerService()
    private init() {}

    private var lastFetch: Date?

    /// Fetch latest pairs from DexScreener endpoint (example). The real endpoint structure may differ; map accordingly.
    public func fetchLatestPairs() async throws -> [DexScreenerPair] {
        guard let urlString = Env.shared.string("DEX_SCREENER_NEW_PAIRS"),
              let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        // DexScreener's payload may be nested; adjust Decodable models to match actual response.
        struct ResponseWrapper: Decodable {
            let pairs: [DexScreenerPair]?
        }

        // Some endpoints return an array directly; try both.
        do {
            let raw: [DexScreenerPair] = try await Network.shared.get(url)
            self.lastFetch = Date()
            return raw
        } catch {
            // Try wrapped format
            let wrapped: ResponseWrapper = try await Network.shared.get(url)
            self.lastFetch = Date()
            return wrapped.pairs ?? []
        }
    }

    /// Polling helper — call periodically (background fetch) to discover new pairs.
    public func pollForNewPairs(intervalSeconds: TimeInterval = 30, handler: @escaping ([DexScreenerPair]) -> Void) {
        Task {
            while true {
                do {
                    let pairs = try await fetchLatestPairs()
                    handler(pairs)
                } catch {
                    print("ScannerService: fetch error - \(error)")
                }
                try await Task.sleep(nanoseconds: UInt64(intervalSeconds) * 1_000_000_000)
            }
        }
    }
}
