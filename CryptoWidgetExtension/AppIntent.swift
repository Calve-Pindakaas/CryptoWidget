import AppIntents
import WidgetKit

// MARK: - Network Enum for AppIntents

enum NetworkAppEnum: String, AppEnum {
    case ethereum  = "ethereum"
    case bsc       = "bsc"
    case polygon   = "polygon"
    case arbitrum  = "arbitrum"
    case base      = "base"
    case solana    = "solana"
    case avalanche = "avalanche"
    case optimism  = "optimism"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Blockchain Network"
    static var caseDisplayRepresentations: [NetworkAppEnum: DisplayRepresentation] = [
        .ethereum:  "Ethereum",
        .bsc:       "BNB Chain",
        .polygon:   "Polygon",
        .arbitrum:  "Arbitrum",
        .base:      "Base",
        .solana:    "Solana",
        .avalanche: "Avalanche",
        .optimism:  "Optimism",
    ]

    var asModel: Network {
        Network(rawValue: self.rawValue) ?? .ethereum
    }
}

// MARK: - Widget Configuration Intent

struct CryptoWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Crypto Price"
    static var description = IntentDescription("Display the live price of any cryptocurrency.")

    // --- Popular coin selection ---
    @Parameter(title: "Coin (CoinGecko ID)", default: "bitcoin")
    var coinId: String

    @Parameter(title: "Coin Name", default: "Bitcoin")
    var coinName: String

    @Parameter(title: "Coin Symbol", default: "BTC")
    var coinSymbol: String

    // --- Alt coin via contract address ---
    @Parameter(title: "Use Contract Address Instead", default: false)
    var useContractAddress: Bool

    @Parameter(title: "Contract Address")
    var contractAddress: String?

    @Parameter(title: "Network", default: .ethereum)
    var network: NetworkAppEnum

    @Parameter(title: "Token Name (contract tokens)")
    var contractTokenName: String?

    @Parameter(title: "Token Symbol (contract tokens)")
    var contractTokenSymbol: String?

    // MARK: - Derived CryptoToken

    var token: CryptoToken {
        if useContractAddress, let addr = contractAddress, !addr.isEmpty {
            return CryptoToken(
                id: addr,
                name: contractTokenName ?? "Unknown",
                symbol: contractTokenSymbol ?? "???",
                coinGeckoId: nil,
                contractAddress: addr,
                network: network.asModel
            )
        } else {
            return CryptoToken(
                id: coinId,
                name: coinName,
                symbol: coinSymbol,
                coinGeckoId: coinId.isEmpty ? "bitcoin" : coinId,
                contractAddress: nil,
                network: nil
            )
        }
    }
}
