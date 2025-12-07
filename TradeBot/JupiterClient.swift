//
//  JupiterClient.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

/// Minimal Jupiter v4/v6 client wrapper (simplified).
public final class JupiterClient {
    public static let shared = JupiterClient()
    private let base: String

    private init() {
        self.base = Env.shared.string("JUPITER_API_BASE") ?? "https://api.jup.ag"
    }

    /// Get a quote for swapping `fromMint` -> `toMint` for `amount` (in base units, e.g. lamports or token decimals).
    /// This is a simplified call - adapt to Jupiter's exact query parameters (v6).
    public func getQuote(inputMint: String, outputMint: String, amount: UInt64, slippageBps: Int = 100) async throws -> JupiterQuote {
        let urlStr = "\(base)/v4/quote?inputMint=\(inputMint)&outputMint=\(outputMint)&amount=\(amount)&slippageBps=\(slippageBps)"
        guard let url = URL(string: urlStr) else { throw URLError(.badURL) }
        // Jupiter's response is complex; you must map the exact fields. Here we decode a simplified shape.
        struct Wrapper: Decodable {
            let inputAmount: String?
            let outputAmount: String?
            let priceImpactPct: Double?
            let other: [String: String]?
        }

        let wrapper: Wrapper = try await Network.shared.get(url)
        return JupiterQuote(inputAmount: wrapper.inputAmount, outputAmount: wrapper.outputAmount, priceImpactPct: wrapper.priceImpactPct, other: wrapper.other)
    }

    /// Convert a quote into a set of instructions (in full implementation you'd request `/v4/swap` or `/v6/swap` to receive raw instructions)
    /// Here we return a placeholder; you'll integrate with the actual Jupiter route & assemble the TransactionInstruction(s).
    public func getSwapInstructionsForQuote(quote: JupiterQuote) async throws -> [String: Any] {
        // TODO: call Jupiter swap creation endpoint that returns a set of instructions (base64 or bloated JSON).
        // For now, return an empty placeholder dictionary.
        return [:]
    }
}
