//
//  Models.swift
//  TradeBot
//
//  Created by Shashank Shukla on 05/12/25.
//
import Foundation

// Basic token info as returned by scanner
public struct TokenInfo: Codable {
    public let mint: String
    public let symbol: String?
    public let name: String?
    public let decimals: Int?
    public let logoURI: String?
}

// DexScreener pair model (simplified)
public struct DexScreenerPair: Codable {
    public let pairAddress: String?
    public let baseToken: TokenInfo?
    public let quoteToken: TokenInfo?
    public let liquidityUSD: Double?
    public let volumeUSD: Double?
    public let createdAt: TimeInterval? // optional; depends on API
}

// Trade candidate used by filter engine
public struct TradeCandidate: Codable {
    public let mint: String
    public let symbol: String?
    public let pairAddress: String?
    public let liquidityUSD: Double
    public let ageSeconds: TimeInterval
    public let ownerRenounced: Bool?
    public let fetchedAt: Date
}

// Jupiter quote response (simplified)
public struct JupiterQuote: Codable {
    public let inputAmount: String?
    public let outputAmount: String?
    public let priceImpactPct: Double?
    public let other: [String: String]?
}

// Trade record for storing executed trades
public struct TradeRecord: Codable {
    public let id: UUID
    public let mint: String
    public let timestamp: Date
    public let side: String // "buy" or "sell"
    public let amountIn: Double
    public let amountOut: Double?
    public let txid: String?
    public let success: Bool
    public let extra: [String: String]?
}

