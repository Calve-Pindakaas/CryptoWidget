import SwiftUI
import WidgetKit

// MARK: - Main Widget View (routes by size)

struct CryptoWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: CryptoEntry

    var body: some View {
        switch family {
        case .systemSmall:  SmallWidgetView(entry: entry)
        case .systemMedium: MediumWidgetView(entry: entry)
        case .systemLarge:  LargeWidgetView(entry: entry)
        default:            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget

struct SmallWidgetView: View {
    var entry: CryptoEntry

    var body: some View {
        ZStack {
            backgroundGradient(for: entry)

            VStack(alignment: .leading, spacing: 4) {
                // Symbol badge
                Text(displaySymbol)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.white.opacity(0.2), in: Capsule())

                Spacer()

                // Price
                if let data = entry.priceData {
                    Text(data.formattedPrice)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)

                    // 24h change
                    HStack(spacing: 3) {
                        Image(systemName: data.isPositiveChange ? "arrow.up.right" : "arrow.down.right")
                            .font(.caption2)
                        Text(data.formattedChange)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(data.isPositiveChange ? Color.green.opacity(0.9) : Color.red.opacity(0.9))
                } else if let error = entry.error {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.leading)
                } else {
                    ProgressView().tint(.white)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private var displaySymbol: String {
        entry.priceData?.tokenSymbol.uppercased()
            ?? entry.configuration.token.displaySymbol
    }
}

// MARK: - Medium Widget

struct MediumWidgetView: View {
    var entry: CryptoEntry

    var body: some View {
        ZStack {
            backgroundGradient(for: entry)

            HStack(spacing: 0) {
                // Left: icon + name
                VStack(alignment: .leading, spacing: 6) {
                    // Symbol badge
                    Text(displaySymbol)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.2), in: Capsule())

                    Text(displayName)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)

                    Spacer()

                    // Last updated
                    if let data = entry.priceData {
                        Text("Updated \(data.lastUpdated, style: .time)")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Divider
                Rectangle()
                    .fill(.white.opacity(0.2))
                    .frame(width: 1)
                    .padding(.vertical, 8)

                // Right: price + change
                VStack(alignment: .trailing, spacing: 6) {
                    if let data = entry.priceData {
                        Text(data.formattedPrice)
                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)

                        HStack(spacing: 4) {
                            Image(systemName: data.isPositiveChange ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill")
                            Text(data.formattedChange)
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundStyle(data.isPositiveChange ? .green : .red)

                        Text("24h change")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                    } else if let error = entry.error {
                        VStack(alignment: .trailing, spacing: 4) {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundStyle(.yellow)
                            Text(error)
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.7))
                                .multilineTextAlignment(.trailing)
                        }
                    } else {
                        ProgressView().tint(.white)
                    }

                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(16)
        }
    }

    private var displaySymbol: String {
        entry.priceData?.tokenSymbol.uppercased()
            ?? entry.configuration.token.displaySymbol
    }

    private var displayName: String {
        entry.priceData?.tokenName
            ?? entry.configuration.token.name
    }
}

// MARK: - Large Widget

struct LargeWidgetView: View {
    var entry: CryptoEntry

    var body: some View {
        ZStack {
            backgroundGradient(for: entry)

            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.priceData?.tokenName ?? entry.configuration.token.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                        Text(entry.priceData?.tokenSymbol.uppercased() ?? entry.configuration.token.displaySymbol)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                    Image(systemName: "bitcoinsign.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.3))
                }

                Divider().overlay(.white.opacity(0.2))

                // Price
                if let data = entry.priceData {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Current Price")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                        Text(data.formattedPrice)
                            .font(.system(size: 36, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)
                    }

                    Divider().overlay(.white.opacity(0.15))

                    // Stats grid
                    HStack {
                        StatCell(title: "24h Change", value: data.formattedChange,
                                 color: data.isPositiveChange ? .green : .red)
                        Spacer()
                        StatCell(title: "Last Updated", value: data.lastUpdated.formatted(date: .omitted, time: .shortened),
                                 color: .white.opacity(0.7))
                    }

                    Spacer()

                    // Contract info if applicable
                    if entry.configuration.useContractAddress,
                       let addr = entry.configuration.contractAddress {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Contract")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.5))
                            Text(addr.truncated(to: 20))
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }

                } else if let error = entry.error {
                    VStack(alignment: .center, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.yellow)
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ProgressView().tint(.white).frame(maxWidth: .infinity)
                    Spacer()
                }
            }
            .padding(20)
        }
    }
}

// MARK: - Stat Cell

private struct StatCell: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
    }
}

// MARK: - Background Gradient

private func backgroundGradient(for entry: CryptoEntry) -> some View {
    let isPositive = entry.priceData?.isPositiveChange ?? true
    let hasError = entry.error != nil

    let colors: [Color] = hasError
        ? [Color(red: 0.3, green: 0.1, blue: 0.1), Color(red: 0.15, green: 0.05, blue: 0.05)]
        : isPositive
            ? [Color(red: 0.05, green: 0.25, blue: 0.15), Color(red: 0.0, green: 0.12, blue: 0.08)]
            : [Color(red: 0.25, green: 0.05, blue: 0.05), Color(red: 0.12, green: 0.0, blue: 0.0)]

    return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        .ignoresSafeArea()
}

// MARK: - String Extension

private extension String {
    func truncated(to length: Int) -> String {
        guard count > length else { return self }
        let end = index(startIndex, offsetBy: length)
        return String(self[..<end]) + "…"
    }
}
