//
//  Double+PriceFormatting.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import Foundation

extension Double {
    /// Formats the value as Indonesian Rupiah (IDR) currency string
    /// - Returns: Formatted price string (e.g., "Rp 15.000")
    func formattedAsIDR() -> String {
        return PriceFormatter.shared.format(self)
    }
}

/// Shared price formatter for optimal performance
private final class PriceFormatter {
    static let shared = PriceFormatter()
    
    private let formatter: NumberFormatter
    
    private init() {
        formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.minimumFractionDigits = 0
        formatter.locale = Locale(identifier: "id_ID")
    }
    
    func format(_ price: Double) -> String {
        return formatter.string(from: NSNumber(value: price)) ?? "Rp \(Int(price))"
    }
}

