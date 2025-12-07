//
//  FilterEngine.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

public struct FilterOptions {
    public var minLiquidityUSD: Double = 500.0
    public var maxAgeSeconds: TimeInterval = 3600 // only tokens younger than this
    public var requireRenounced: Bool = false
    public var maxPriceImpactPct: Double = 5.0
}

public final class FilterEngine {
    public static let shared = FilterEngine()
    private init() {}

    public var options = FilterOptions()

    /// Map a DexScreenerPair -> TradeCandidate if it passes basic rules
    public func evaluatePair(_ pair: DexScreenerPair) -> TradeCandidate? {
        guard let base = pair.baseToken else { return nil }
        let liquidity = pair.liquidityUSD ?? 0.0
        let createdAt = pair.createdAt ?? Date().timeIntervalSince1970
        let ageSec = Date().timeIntervalSince1970 - createdAt

        // Basic thresholds
        guard liquidity >= options.minLiquidityUSD else { return nil }
        guard ageSec <= options.maxAgeSeconds else { return nil }

        // For ownerRenounced, you'd need to query mint authority (via Helius / RPC)
        // Here we set to nil for now and leave external check for TradeExecutor/Scanner
        let candidate = TradeCandidate(
            mint: base.mint,
            symbol: base.symbol,
            pairAddress: pair.pairAddress,
            liquidityUSD: liquidity,
            ageSeconds: ageSec,
            ownerRenounced: nil,
            fetchedAt: Date()
        )
        return candidate
    }

    /// Bulk evaluate
    public func filterPairs(_ pairs: [DexScreenerPair]) -> [TradeCandidate] {
        pairs.compactMap { evaluatePair($0) }
    }
}


