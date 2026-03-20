import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct CryptoEntry: TimelineEntry {
    let date: Date
    let configuration: CryptoWidgetIntent
    let priceData: PriceData?
    let error: String?

    var isPlaceholder: Bool { priceData == nil && error == nil }
}

// MARK: - Timeline Provider

struct CryptoTimelineProvider: AppIntentTimelineProvider {
    typealias Entry = CryptoEntry
    typealias Intent = CryptoWidgetIntent

    // Called when widget is added — show instant placeholder
    func placeholder(in context: Context) -> CryptoEntry {
        CryptoEntry(
            date: Date(),
            configuration: CryptoWidgetIntent(),
            priceData: .placeholder(),
            error: nil
        )
    }

    // Called for widget gallery preview
    func snapshot(for configuration: CryptoWidgetIntent, in context: Context) async -> CryptoEntry {
        let data = (try? await CryptoService.shared.fetchPrice(for: configuration.token))
            ?? .placeholder(name: configuration.coinName, symbol: configuration.coinSymbol)
        return CryptoEntry(date: Date(), configuration: configuration, priceData: data, error: nil)
    }

    // Called to build the actual timeline
    func timeline(for configuration: CryptoWidgetIntent, in context: Context) async -> Timeline<CryptoEntry> {
        var entry: CryptoEntry
        do {
            let data = try await CryptoService.shared.fetchPrice(for: configuration.token)
            entry = CryptoEntry(date: Date(), configuration: configuration, priceData: data, error: nil)
        } catch {
            entry = CryptoEntry(
                date: Date(),
                configuration: configuration,
                priceData: nil,
                error: error.localizedDescription
            )
        }

        // Refresh every 15 minutes (WidgetKit minimum is ~15 min in background)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
}
