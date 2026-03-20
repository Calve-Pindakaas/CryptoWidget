import WidgetKit
import SwiftUI

// MARK: - Widget Definition

struct CryptoPriceWidget: Widget {
    let kind: String = "CryptoPriceWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: CryptoWidgetIntent.self,
            provider: CryptoTimelineProvider()
        ) { entry in
            CryptoWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Crypto Price")
        .description("Live price of any coin — including alt coins by contract address.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    CryptoPriceWidget()
} timeline: {
    CryptoEntry(
        date: .now,
        configuration: CryptoWidgetIntent(),
        priceData: .placeholder(),
        error: nil
    )
    CryptoEntry(
        date: .now,
        configuration: CryptoWidgetIntent(),
        priceData: PriceData(price: 0.000001234, priceChange24h: -5.67, lastUpdated: .now, tokenName: "Pepe", tokenSymbol: "PEPE"),
        error: nil
    )
}

#Preview(as: .systemMedium) {
    CryptoPriceWidget()
} timeline: {
    CryptoEntry(
        date: .now,
        configuration: CryptoWidgetIntent(),
        priceData: .placeholder(),
        error: nil
    )
}
