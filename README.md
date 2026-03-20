# CryptoWidget

A live cryptocurrency price widget for iPhone (iOS 17+), built with **WidgetKit** and **SwiftUI**.

## Features

- **Live prices** — updates every ~15 minutes
- **Popular coins** — BTC, ETH, SOL, BNB, DOGE, PEPE, SHIB and more via CoinGecko
- **Alt coins by contract address** — any token on Ethereum, BNB Chain, Polygon, Arbitrum, Base, Solana, Avalanche, Optimism via DexScreener (free, no API key)
- **Smart price formatting** — handles everything from `$67,420` to `$0.000001234`
- **3 widget sizes** — Small, Medium, Large
- **24h price change** — green/red indicator with percentage
- **No API key required** — works out of the box

## Data Sources

| Token Type | API | Cost |
|---|---|---|
| Known coins (BTC, ETH, etc.) | [CoinGecko](https://www.coingecko.com/api/documentation) | Free |
| Alt coins via contract address | [DexScreener](https://docs.dexscreener.com/) | Free |

> **Optional**: For higher CoinGecko rate limits, get a free Demo API key at https://www.coingecko.com/en/developers/dashboard and set it in `Shared/Services/CryptoService.swift` → `coinGeckoApiKey`.

## Setup in Xcode

### Option A — XcodeGen (Recommended)

1. Install XcodeGen:
   ```bash
   brew install xcodegen
   ```
2. From the project root:
   ```bash
   xcodegen generate
   open CryptoWidget.xcodeproj
   ```
3. In Xcode, set your **Development Team** in both targets' Signing settings.
4. In `project.yml`, replace `DEVELOPMENT_TEAM: ""` with your Team ID.

### Option B — Manual Xcode Setup

1. **New Project** → iOS → App → `CryptoWidget`
2. Add a **Widget Extension** target: File → New → Target → Widget Extension
   - Name: `CryptoWidgetExtension`
   - Uncheck "Include Configuration Intent" (we use AppIntents)
3. Add both targets to the **App Group** `group.com.cryptowidget`:
   - Signing & Capabilities → + Capability → App Groups
4. Add all files from this repo to the appropriate targets:
   - `Shared/` → both targets
   - `CryptoWidget/` → main app target only
   - `CryptoWidgetExtension/` → widget extension target only
5. Delete the boilerplate files Xcode generated.

## Project Structure

```
CryptoWidget/
├── Shared/
│   ├── Models/
│   │   ├── CryptoToken.swift       # Token model, popular coins list, UserDefaults storage
│   │   └── PriceData.swift         # Price data model with formatting
│   ├── Services/
│   │   └── CryptoService.swift     # CoinGecko + DexScreener API client
│   └── Utils/
│       └── PriceFormatter.swift    # Smart price formatting for micro-cap coins
│
├── CryptoWidget/                   # Main App target
│   ├── CryptoWidgetApp.swift
│   ├── ContentView.swift           # Token list + live prices
│   └── AddTokenView.swift          # Add coin by ID or contract address
│
└── CryptoWidgetExtension/          # Widget Extension target
    ├── CryptoWidgetBundle.swift     # @main entry point
    ├── CryptoWidget.swift           # Widget definition + sizes
    ├── AppIntent.swift              # Widget configuration intent (iOS 17+)
    ├── Provider.swift               # Timeline provider (15-min refresh)
    └── WidgetEntryView.swift        # Small / Medium / Large widget UI
```

## Using the Widget

### Adding it to your Home Screen
1. Long-press the home screen
2. Tap **+** (top-left)
3. Search **CryptoWidget**
4. Choose **Small**, **Medium**, or **Large**
5. Long-press the widget → **Edit Widget**

### Configuring for a Popular Coin
- **Coin (CoinGecko ID)**: e.g. `bitcoin`, `ethereum`, `solana`
- Leave **Use Contract Address** off

### Configuring for an Alt Coin (Contract Address)
- Enable **Use Contract Address Instead**
- Paste the token's **contract address**
- Select the **blockchain network**
- Optionally set a token name and symbol
- DexScreener will auto-detect name/symbol from the largest liquidity pair

## Supported Networks (for contract tokens)

| Network | DexScreener Chain |
|---|---|
| Ethereum | ethereum |
| BNB Chain | bsc |
| Polygon | polygon |
| Arbitrum | arbitrum |
| Base | base |
| Solana | solana |
| Avalanche | avalanche |
| Optimism | optimism |

## Notes

- Widget refresh rate is managed by iOS (approximately every 15 minutes)
- DexScreener picks the trading pair with the **highest liquidity** for price accuracy
- Very small prices (meme coins) are formatted with up to 8 significant figures
