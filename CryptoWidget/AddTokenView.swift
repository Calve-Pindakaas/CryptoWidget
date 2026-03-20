import SwiftUI

// MARK: - Add Custom Token Sheet

struct AddTokenView: View {
    var onAdd: (CryptoToken) -> Void
    @Environment(\.dismiss) private var dismiss

    // Mode
    @State private var useContract = false

    // Known coin fields
    @State private var coinGeckoId = ""
    @State private var coinName = ""
    @State private var coinSymbol = ""

    // Contract fields
    @State private var contractAddress = ""
    @State private var network: Network = .ethereum
    @State private var contractTokenName = ""
    @State private var contractTokenSymbol = ""

    // Validation / preview
    @State private var isValidating = false
    @State private var validationError: String?
    @State private var previewPrice: PriceData?

    var body: some View {
        NavigationStack {
            Form {
                // Mode picker
                Section {
                    Picker("Token Type", selection: $useContract) {
                        Text("Known Coin (CoinGecko)").tag(false)
                        Text("Alt Coin (Contract Address)").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                }

                if useContract {
                    contractSection
                } else {
                    knownCoinSection
                }

                // Validation result
                if let error = validationError {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }

                if let preview = previewPrice {
                    Section("Live Price Preview") {
                        HStack {
                            Text(preview.tokenName)
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(preview.formattedPrice).fontWeight(.semibold)
                                Text(preview.formattedChange)
                                    .foregroundStyle(preview.isPositiveChange ? .green : .red)
                                    .font(.caption)
                            }
                        }
                    }
                }

                // Validate button
                Section {
                    Button {
                        Task { await validateAndPreview() }
                    } label: {
                        HStack {
                            if isValidating {
                                ProgressView().padding(.trailing, 4)
                            }
                            Text(isValidating ? "Fetching price…" : "Validate & Preview Price")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(isValidating || !canValidate)
                }
            }
            .navigationTitle("Add Token")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addToken()
                        dismiss()
                    }
                    .disabled(!canAdd)
                }
            }
        }
    }

    // MARK: - Sections

    private var knownCoinSection: some View {
        Group {
            Section("Coin Details") {
                HStack {
                    Text("CoinGecko ID")
                        .foregroundStyle(.secondary)
                    TextField("e.g. bitcoin, ethereum", text: $coinGeckoId)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                HStack {
                    Text("Name")
                        .foregroundStyle(.secondary)
                    TextField("e.g. Bitcoin", text: $coinName)
                }
                HStack {
                    Text("Symbol")
                        .foregroundStyle(.secondary)
                    TextField("e.g. BTC", text: $coinSymbol)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                }
            }

            Section {
                Link("Find your coin's ID on CoinGecko →",
                     destination: URL(string: "https://www.coingecko.com")!)
                    .font(.caption)
            }
        }
    }

    private var contractSection: some View {
        Group {
            Section("Contract Details") {
                HStack {
                    Text("Contract Address")
                        .foregroundStyle(.secondary)
                    TextField("0x… or token address", text: $contractAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .font(.system(.body, design: .monospaced))
                }

                Picker("Blockchain Network", selection: $network) {
                    ForEach(Network.allCases, id: \.self) { net in
                        Text(net.displayName).tag(net)
                    }
                }
            }

            Section("Token Info (Optional)") {
                HStack {
                    Text("Name")
                        .foregroundStyle(.secondary)
                    TextField("e.g. Pepe", text: $contractTokenName)
                }
                HStack {
                    Text("Symbol")
                        .foregroundStyle(.secondary)
                    TextField("e.g. PEPE", text: $contractTokenSymbol)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                }
            }

            Section {
                Text("Price is fetched from DexScreener. Name and symbol are filled automatically if left blank.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Computed

    private var canValidate: Bool {
        if useContract { return !contractAddress.isEmpty }
        return !coinGeckoId.isEmpty
    }

    private var canAdd: Bool {
        previewPrice != nil || (useContract ? !contractAddress.isEmpty : !coinGeckoId.isEmpty)
    }

    // MARK: - Actions

    private func validateAndPreview() async {
        isValidating = true
        validationError = nil
        previewPrice = nil

        let token = buildToken()
        do {
            let data = try await CryptoService.shared.fetchPrice(for: token)
            previewPrice = data
            // Auto-fill name/symbol from API if blank
            if useContract {
                if contractTokenName.isEmpty { contractTokenName = data.tokenName }
                if contractTokenSymbol.isEmpty { contractTokenSymbol = data.tokenSymbol }
            }
        } catch {
            validationError = error.localizedDescription
        }

        isValidating = false
    }

    private func addToken() {
        let token = buildToken()
        onAdd(token)
    }

    private func buildToken() -> CryptoToken {
        if useContract {
            return CryptoToken(
                id: contractAddress,
                name: contractTokenName.isEmpty ? "Unknown" : contractTokenName,
                symbol: contractTokenSymbol.isEmpty ? "???" : contractTokenSymbol,
                coinGeckoId: nil,
                contractAddress: contractAddress,
                network: network
            )
        } else {
            return CryptoToken(
                id: coinGeckoId,
                name: coinName.isEmpty ? coinGeckoId : coinName,
                symbol: coinSymbol.isEmpty ? coinGeckoId.uppercased() : coinSymbol,
                coinGeckoId: coinGeckoId,
                contractAddress: nil,
                network: nil
            )
        }
    }
}
