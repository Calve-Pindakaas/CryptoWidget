import Foundation

// MARK: - Network

enum Network: String, CaseIterable, Codable, Sendable {
    case ethereum   = "ethereum"
    case bsc        = "bsc"
    case polygon    = "polygon"
    case arbitrum   = "arbitrum"
    case base       = "base"
    case solana     = "solana"
    case avalanche  = "avalanche"
    case optimism   = "optimism"

    var displayName: String {
        switch self {
        case .ethereum:  return "Ethereum"
        case .bsc:       return "BNB Chain"
        case .polygon:   return "Polygon"
        case .arbitrum:  return "Arbitrum"
        case .base:      return "Base"
        case .solana:    return "Solana"
        case .avalanche: return "Avalanche"
        case .optimism:  return "Optimism"
        }
    }

    /// CoinGecko platform id for token_price endpoint
    var coinGeckoPlatformId: String {
        switch self {
        case .ethereum:  return "ethereum"
        case .bsc:       return "binance-smart-chain"
        case .polygon:   return "polygon-pos"
        case .arbitrum:  return "arbitrum-one"
        case .base:      return "base"
        case .solana:    return "solana"
        case .avalanche: return "avalanche"
        case .optimism:  return "optimistic-ethereum"
        }
    }
}

// MARK: - CryptoToken

struct CryptoToken: Codable, Identifiable, Hashable, Sendable {
    var id: String              // UUID or coinGecko ID
    var name: String
    var symbol: String
    var coinGeckoId: String?    // e.g. "bitcoin", "ethereum" — for known coins
    var contractAddress: String?
    var network: Network?

    var isContractBased: Bool { contractAddress != nil && !contractAddress!.isEmpty }

    /// Fallback display symbol, uppercased
    var displaySymbol: String { symbol.uppercased() }
}

// MARK: - Popular Coins

extension CryptoToken {
    static let popularCoins: [CryptoToken] = [
        CryptoToken(id: "bitcoin",        name: "Bitcoin",        symbol: "BTC",   coinGeckoId: "bitcoin"),
        CryptoToken(id: "ethereum",       name: "Ethereum",       symbol: "ETH",   coinGeckoId: "ethereum"),
        CryptoToken(id: "solana",         name: "Solana",         symbol: "SOL",   coinGeckoId: "solana"),
        CryptoToken(id: "binancecoin",    name: "BNB",            symbol: "BNB",   coinGeckoId: "binancecoin"),
        CryptoToken(id: "ripple",         name: "XRP",            symbol: "XRP",   coinGeckoId: "ripple"),
        CryptoToken(id: "cardano",        name: "Cardano",        symbol: "ADA",   coinGeckoId: "cardano"),
        CryptoToken(id: "avalanche-2",    name: "Avalanche",      symbol: "AVAX",  coinGeckoId: "avalanche-2"),
        CryptoToken(id: "dogecoin",       name: "Dogecoin",       symbol: "DOGE",  coinGeckoId: "dogecoin"),
        CryptoToken(id: "chainlink",      name: "Chainlink",      symbol: "LINK",  coinGeckoId: "chainlink"),
        CryptoToken(id: "uniswap",        name: "Uniswap",        symbol: "UNI",   coinGeckoId: "uniswap"),
        CryptoToken(id: "polkadot",       name: "Polkadot",       symbol: "DOT",   coinGeckoId: "polkadot"),
        CryptoToken(id: "matic-network",  name: "Polygon",        symbol: "POL",   coinGeckoId: "matic-network"),
        CryptoToken(id: "pepe",           name: "Pepe",           symbol: "PEPE",  coinGeckoId: "pepe"),
        CryptoToken(id: "shiba-inu",      name: "Shiba Inu",      symbol: "SHIB",  coinGeckoId: "shiba-inu"),
    ]
}

// MARK: - Storage Key

extension CryptoToken {
    static let userDefaultsKey = "saved_tokens"
    static let appGroupID = "group.com.cryptowidget"

    static func load() -> [CryptoToken] {
        guard
            let defaults = UserDefaults(suiteName: appGroupID),
            let data = defaults.data(forKey: userDefaultsKey),
            let tokens = try? JSONDecoder().decode([CryptoToken].self, from: data)
        else { return [popularCoins[0]] }
        return tokens
    }

    static func save(_ tokens: [CryptoToken]) {
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = try? JSONEncoder().encode(tokens) else { return }
        defaults.set(data, forKey: userDefaultsKey)
    }
}
