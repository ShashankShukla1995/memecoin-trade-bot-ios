//
//  Storage.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

public final class Storage {
    public static let shared = Storage()
    private init() {}

    private let tradesFile = "trades.json"
    private var tradesCache: [TradeRecord] = []

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var tradesURL: URL {
        documentsURL.appendingPathComponent(tradesFile)
    }

    public func loadTrades() {
        do {
            let data = try Data(contentsOf: tradesURL)
            let arr = try JSONDecoder().decode([TradeRecord].self, from: data)
            tradesCache = arr
        } catch {
            tradesCache = []
        }
    }

    public func appendTrade(_ rec: TradeRecord) {
        tradesCache.append(rec)
        saveTrades()
    }

    public func allTrades() -> [TradeRecord] {
        tradesCache
    }

    private func saveTrades() {
        do {
            let data = try JSONEncoder().encode(tradesCache)
            try data.write(to: tradesURL, options: [.atomicWrite])
        } catch {
            print("Storage.saveTrades error: \(error)")
        }
    }
}
