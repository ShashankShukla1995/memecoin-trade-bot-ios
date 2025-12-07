//
//  TradeExecutor.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation
import Solana

/// Orchestrates quoting (Jupiter) -> building instructions -> signing -> sending
public final class TradeExecutor {
    public static let shared = TradeExecutor()
    private init() {}

    /// Paper trade mode toggles whether to actually sign/send or simulate
    public var paperTradeMode: Bool = true

    /// Execute buy for candidate — this method demonstrates the flow:
    /// 1) Ask Jupiter for quote
    /// 2) Get swap instructions
    /// 3) Build TransactionInstruction(s) (requires parsing Jupiter response)
    /// 4) Sign using local account or Mobile Wallet Adapter
    /// 5) Send via Solana RPC
    public func executeBuy(candidate: TradeCandidate, amountInLamports: UInt64, payerPrivateKeyData: Data) async -> TradeRecord {
        // Basic record
        let recordId = UUID()
        let start = Date()

        // 1) Get quote (swap input mint -> desired output (candidate.mint))
        // For simplicity, we'll assume we swap from SOL (native) to token mint
        let solMint = "So11111111111111111111111111111111111111112" // wrapped SOL mint
        do {
            let quote = try await JupiterClient.shared.getQuote(inputMint: solMint, outputMint: candidate.mint, amount: amountInLamports)
            // Basic price impact check
            if let pi = quote.priceImpactPct, pi > FilterEngine.shared.options.maxPriceImpactPct {
                return TradeRecord(id: recordId, mint: candidate.mint, timestamp: start, side: "buy", amountIn: Double(amountInLamports), amountOut: nil, txid: nil, success: false, extra: ["reason": "high_price_impact"])
            }

            // 2) Get swap instructions from Jupiter
            let swapInstructions = try await JupiterClient.shared.getSwapInstructionsForQuote(quote: quote)

            // 3) Build TransactionInstruction(s)
            // TODO: parse swapInstructions and create [TransactionInstruction]
            // This part is Jupiter-specific and normally returns base64 instructions to copy into a Transaction
            // We'll simulate by creating an empty list and warn the user.
            let txInstructions: [TransactionInstruction] = [] // fill from Jupiter response

            // 4) Create account from private key
            let signer = try SolanaClient.shared.accountFromPrivateKey(payerPrivateKeyData)
            let blockhash = try await SolanaClient.shared.getLatestBlockhash()

            // 5) Build transaction
            var tx = Transaction(feePayer: signer, instructions: txInstructions, recentBlockhash: blockhash)

            if paperTradeMode {
                // simulate: return a record with no txid
                let simRec = TradeRecord(id: recordId, mint: candidate.mint, timestamp: start, side: "buy", amountIn: Double(amountInLamports), amountOut: Double(quote.outputAmount ?? "0") ?? 0.0, txid: nil, success: true, extra: ["mode": "paper"])
                // Persist record to local store
                Storage.shared.appendTrade(simRec)
                return simRec
            } else {
                // 6) sign & send
                let txid = try await SolanaClient.shared.signAndSend(transaction: tx, signer: signer as! Signer)
                let rec = TradeRecord(id: recordId, mint: candidate.mint, timestamp: start, side: "buy", amountIn: Double(amountInLamports), amountOut: Double(quote.outputAmount ?? "0") ?? 0.0, txid: txid, success: true, extra: nil)
                Storage.shared.appendTrade(rec)
                return rec
            }
        } catch {
            let rec = TradeRecord(id: recordId, mint: candidate.mint, timestamp: start, side: "buy", amountIn: Double(amountInLamports), amountOut: nil, txid: nil, success: false, extra: ["error": "\(error)"])
            Storage.shared.appendTrade(rec)
            return rec
        }
    }
}
