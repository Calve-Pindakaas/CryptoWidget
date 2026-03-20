import Foundation

struct PriceData: Codable, Sendable {
    let price: Double
    let priceChange24h: Double?    // percentage, e.g. 2.34 means +2.34%
    let lastUpdated: Date
    let tokenName: String
    let tokenSymbol: String

    var isPositiveChange: Bool { (priceChange24h ?? 0) >= 0 }

    var formattedChange: String {
        guard let change = priceChange24h else { return "—" }
        let prefix = change >= 0 ? "+" : ""
        return "\(prefix)\(String(format: "%.2f", change))%"
    }

    var formattedPrice: String {
        PriceFormatter.format(price)
    }
}

// MARK: - Placeholder

extension PriceData {
    static func placeholder(name: String = "Bitcoin", symbol: String = "BTC") -> PriceData {
        PriceData(
            price: 67_420.00,
            priceChange24h: 2.34,
            lastUpdated: Date(),
            tokenName: name,
            tokenSymbol: symbol
        )
    }
}
