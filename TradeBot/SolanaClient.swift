//
//  SolanaClient.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation
import Solana // from Solana.Swift package
import Beet

/// Thin wrapper around Solana.Swift for building, signing and sending transactions.
/// Replace with the exact API of your chosen package if different.
public final class SolanaClient {
    public static let shared = SolanaClient()
    public private(set) var solana: Solana?

    private init() {
        if let rpc = Env.shared.string("QUICKNODE_RPC_URL"), let url = URL(string: rpc) {
            let endpoint = RPCEndpoint(url: url, urlWebSocket: URL(string: "wss://api.devnet.solana.com")!, network: .devnet)
            solana = Solana(router: NetworkingRouter(endpoint: endpoint))
        } else {
            solana = nil
        }
    }

    /// Create an Account from raw private key data
    /// NOTE: storing raw private keys on device has security implications; prefer Mobile Wallet Adapter or Secure Enclave signing.
    public func accountFromPrivateKey(_ data: Data) throws -> PublicKey {
        // Solana.Swift expects a 64-byte secretKey or mnemonic; adjust accordingly.
        // This is a placeholder approach.
        let bytes = [UInt8](data)
        return PublicKey(bytes: bytes)!
    }
    
    // MARK: - Get Latest Blockhash
       public func getLatestBlockhash() async throws -> String {
           let response = try await solana?.api.getRecentBlockhash()

           guard let blockhash = response else {
               throw NSError(domain: "SolanaClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "Missing blockhash"])
           }

           return blockhash
       }

    /// Send pre-built transaction bytes (base64) via RPC. This method simply calls `sendTransaction`.
    public func sendSerializedTransaction(base64: String) async throws -> String {
        guard let api = solana?.api else { throw URLError(.badServerResponse) }
        // `sendTransaction` in Solana.Swift may accept Data or base64; check your package.
        let signature = try await api.sendTransaction(serializedTransaction: base64)
        return signature
    }

    /// Example: sign & send Transaction object (this will depend on Solana.Swift version).
    public func signAndSend(transaction: Transaction, signer: Signer) async throws -> String {
        guard let api = solana?.api else { throw URLError(.badServerResponse) }
        let recentHash = try await api.getRecentBlockhash()
        var duplicateTransaction = transaction
        let serialized = try duplicateTransaction.serialize().get()
        // encode to base64
        let data = Data(serialized)
        let base64 = data.base64EncodedString()
        let sig = try await api.sendTransaction(serializedTransaction: base64)
        return sig
        
    }
}

