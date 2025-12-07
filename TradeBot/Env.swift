//
//  Env.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import Foundation

public struct Env {
    public static let shared = Env()
    private let dict: [String: Any]

    private init() {
        if let url = Bundle.main.url(forResource: "env", withExtension: "plist"),
           let data = try? Data(contentsOf: url),
           let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
            dict = plist
        } else {
            dict = [:]
        }
    }

    public func string(_ key: String) -> String? {
        (dict[key] as? String)
    }
}
