import Foundation

/// Formats crypto prices intelligently:
/// - Large prices (>= $1):          $67,420.00
/// - Small prices (< $1, >= $0.01): $0.4523
/// - Micro prices (< $0.01):        $0.000001234  (up to 8 sig figs)
enum PriceFormatter {
    static func format(_ price: Double) -> String {
        if price == 0 { return "$0.00" }

        if price >= 1_000 {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencySymbol = "$"
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
            return formatter.string(from: NSNumber(value: price)) ?? "$\(price)"
        } else if price >= 1 {
            return String(format: "$%.4f", price)
        } else if price >= 0.01 {
            return String(format: "$%.4f", price)
        } else {
            // Handle very small prices (meme coins, micro caps)
            // Show up to 8 significant figures
            let str = String(format: "%.10f", price)
            // Trim trailing zeros but keep at least 4 decimal places
            let parts = str.split(separator: ".")
            guard parts.count == 2 else { return "$\(str)" }

            let decimals = String(parts[1])
            // Find first non-zero digit
            var leadingZeros = 0
            for char in decimals {
                if char == "0" { leadingZeros += 1 } else { break }
            }
            // Show leadingZeros + 4 significant digits
            let precision = leadingZeros + 4
            let formatted = String(format: "$%.\(precision)f", price)
            return formatted
        }
    }
}
