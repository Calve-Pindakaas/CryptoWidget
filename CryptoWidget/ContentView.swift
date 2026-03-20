import SwiftUI
import WidgetKit

// MARK: - Main Content View

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                // Instruction banner
                Section {
                    InstructionBannerView()
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init())

                // Saved tokens
                if viewModel.tokens.isEmpty {
                    Section {
                        Text("No tokens saved. Add one below!")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                } else {
                    Section("Your Tokens") {
                        ForEach(viewModel.tokens) { token in
                            TokenRow(token: token, livePrice: viewModel.prices[token.id])
                        }
                        .onDelete(perform: viewModel.deleteTokens)
                        .onMove(perform: viewModel.moveTokens)
                    }
                }

                // Popular coins quick-add
                Section("Popular Coins") {
                    ForEach(CryptoToken.popularCoins) { coin in
                        Button {
                            viewModel.addToken(coin)
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(coin.name).foregroundStyle(.primary)
                                    Text(coin.displaySymbol).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if viewModel.tokens.contains(where: { $0.id == coin.id }) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                } else {
                                    Image(systemName: "plus.circle").foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("CryptoWidget")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Label("Add Custom Token", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddTokenView { token in
                    viewModel.addToken(token)
                }
            }
            .refreshable {
                await viewModel.refreshPrices()
            }
            .task {
                await viewModel.refreshPrices()
            }
        }
    }
}

// MARK: - Instruction Banner

struct InstructionBannerView: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "widget.small")
                .font(.largeTitle)
                .foregroundStyle(.blue)
            VStack(alignment: .leading, spacing: 4) {
                Text("How to add your widget")
                    .font(.headline)
                Text("Long-press your home screen → tap ＋ → search \"CryptoWidget\" → choose a size → tap \"Edit Widget\" to configure your coin.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}

// MARK: - Token Row

struct TokenRow: View {
    let token: CryptoToken
    let livePrice: PriceData?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(token.name)
                    .font(.headline)
                if let addr = token.contractAddress {
                    Text(addr.prefix(10) + "…" + addr.suffix(6))
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.secondary)
                } else {
                    Text(token.displaySymbol)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let price = livePrice {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(price.formattedPrice)
                        .font(.system(.body, design: .monospaced))
                        .fontWeight(.semibold)
                    Text(price.formattedChange)
                        .font(.caption)
                        .foregroundStyle(price.isPositiveChange ? .green : .red)
                }
            } else {
                ProgressView()
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - ViewModel

@MainActor
class ContentViewModel: ObservableObject {
    @Published var tokens: [CryptoToken] = CryptoToken.load()
    @Published var prices: [String: PriceData] = [:]

    func addToken(_ token: CryptoToken) {
        guard !tokens.contains(where: { $0.id == token.id }) else { return }
        tokens.append(token)
        CryptoToken.save(tokens)
        WidgetCenter.shared.reloadAllTimelines()
        Task { await fetchPrice(for: token) }
    }

    func deleteTokens(at offsets: IndexSet) {
        tokens.remove(atOffsets: offsets)
        CryptoToken.save(tokens)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func moveTokens(from source: IndexSet, to destination: Int) {
        tokens.move(fromOffsets: source, toOffset: destination)
        CryptoToken.save(tokens)
    }

    func refreshPrices() async {
        await withTaskGroup(of: Void.self) { group in
            for token in tokens {
                group.addTask { await self.fetchPrice(for: token) }
            }
        }
    }

    private func fetchPrice(for token: CryptoToken) async {
        do {
            let data = try await CryptoService.shared.fetchPrice(for: token)
            prices[token.id] = data
        } catch {
            // Price fetch failed silently in the list; user sees spinner
        }
    }
}
