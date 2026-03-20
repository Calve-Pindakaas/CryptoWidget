import Foundation

// MARK: - CryptoService

/// Fetches live cryptocurrency prices.
///
/// Strategy:
///  • Known coins  → CoinGecko `/simple/price`  (free, no API key required for low-frequency calls)
///  • Contract tokens → DexScreener `/tokens/{address}` (free, no API key, covers 50+ chains)
actor CryptoService {
    static let shared = CryptoService()

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        return URLSession(configuration: config)
    }()

    // Optional: set a free CoinGecko Demo API key here for higher rate limits
    // Get one at https://www.coingecko.com/en/developers/dashboard
    private let coinGeckoApiKey: String? = nil   // e.g. "CG-xxxxxxxxxxxx"

    private let coinGeckoBase = "https://api.coingecko.com/api/v3"
    private let dexScreenerBase = "https://api.dexscreener.com/latest/dex"

    // MARK: - Public API

    func fetchPrice(for token: CryptoToken) async throws -> PriceData {
        if token.isContractBased,
           let address = token.contractAddress,
           !address.isEmpty {
            return try await fetchByContract(address: address, token: token)
        } else if let geckoId = token.coinGeckoId {
            return try await fetchByGeckoId(geckoId, token: token)
        } else {
            throw CryptoError.missingIdentifier
        }
    }

    // MARK: - CoinGecko (known coins)

    private func fetchByGeckoId(_ geckoId: String, token: CryptoToken) async throws -> PriceData {
        var components = URLComponents(string: "\(coinGeckoBase)/simple/price")!
        components.queryItems = [
            URLQueryItem(name: "ids", value: geckoId),
            URLQueryItem(name: "vs_currencies", value: "usd"),
            URLQueryItem(name: "include_24hr_change", value: "true"),
        ]
        guard let url = components.url else { throw CryptoError.invalidURL }

        var request = URLRequest(url: url)
        if let key = coinGeckoApiKey {
            request.setValue(key, forHTTPHeaderField: "x-cg-demo-api-key")
        }
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        try validateHTTP(response)

        // Response: { "bitcoin": { "usd": 67420.0, "usd_24h_change": 2.34 } }
        let json = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        guard
            let coinData = json[geckoId],
            let price = coinData["usd"]
        else { throw CryptoError.tokenNotFound }

        return PriceData(
            price: price,
            priceChange24h: coinData["usd_24h_change"],
            lastUpdated: Date(),
            tokenName: token.name,
            tokenSymbol: token.symbol
        )
    }

    // MARK: - DexScreener (contract-based alt coins)

    private func fetchByContract(address: String, token: CryptoToken) async throws -> PriceData {
        let url = URL(string: "\(dexScreenerBase)/tokens/\(address)")!
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        try validateHTTP(response)

        let decoded = try JSONDecoder().decode(DexScreenerResponse.self, from: data)

        // DexScreener returns multiple pairs; pick the one with highest liquidity
        guard
            let pairs = decoded.pairs,
            let pair = pairs.sorted(by: { ($0.liquidity?.usd ?? 0) > ($1.liquidity?.usd ?? 0) }).first,
            let priceStr = pair.priceUsd,
            let price = Double(priceStr)
        else { throw CryptoError.tokenNotFound }

        let change = pair.priceChange?.h24

        let name   = token.name.isEmpty ? (pair.baseToken?.name ?? "Unknown")   : token.name
        let symbol = token.symbol.isEmpty ? (pair.baseToken?.symbol ?? "?")     : token.symbol

        return PriceData(
            price: price,
            priceChange24h: change,
            lastUpdated: Date(),
            tokenName: name,
            tokenSymbol: symbol
        )
    }

    // MARK: - Helpers

    private func validateHTTP(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        switch http.statusCode {
        case 200...299: break
        case 429:       throw CryptoError.rateLimited
        case 404:       throw CryptoError.tokenNotFound
        default:        throw CryptoError.httpError(http.statusCode)
        }
    }
}

// MARK: - DexScreener Response Models

private struct DexScreenerResponse: Decodable {
    let pairs: [DexPair]?
}

private struct DexPair: Decodable {
    let baseToken: DexToken?
    let priceUsd: String?
    let priceChange: PriceChange?
    let liquidity: Liquidity?
}

private struct DexToken: Decodable {
    let name: String?
    let symbol: String?
}

private struct PriceChange: Decodable {
    let h24: Double?
}

private struct Liquidity: Decodable {
    let usd: Double?
}

// MARK: - Errors

enum CryptoError: LocalizedError {
    case missingIdentifier
    case invalidURL
    case tokenNotFound
    case rateLimited
    case httpError(Int)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .missingIdentifier: return "No coin ID or contract address provided."
        case .invalidURL:        return "Invalid URL."
        case .tokenNotFound:     return "Token not found. Check the contract address or coin ID."
        case .rateLimited:       return "Rate limited. Try again in a moment."
        case .httpError(let c):  return "HTTP error \(c)."
        case .invalidResponse:   return "Unexpected API response."
        }
    }
}
