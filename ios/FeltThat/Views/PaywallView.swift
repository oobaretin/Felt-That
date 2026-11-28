import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: FTSpacing.sm) {
                        Text("Felt That Pro")
                            .font(.title2.bold())
                        Text("More places, lower magnitudes, and alerts when something new enters your zones.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, FTSpacing.xs)
                }

                Section("Plans") {
                    if store.subscriptionService.isLoading && store.subscriptionService.products.isEmpty {
                        HStack {
                            ProgressView()
                            Text("Loading plans…")
                                .foregroundStyle(.secondary)
                        }
                    } else if store.subscriptionService.products.isEmpty {
                        VStack(alignment: .leading, spacing: FTSpacing.sm) {
                            Text("Plans unavailable right now.")
                            Button("Try again") {
                                Task { await store.subscriptionService.loadProducts() }
                            }
                        }
                        .font(.subheadline)
                    } else {
                        ForEach(store.subscriptionService.products, id: \.id) { product in
                            Button {
                                Task {
                                    try? await store.subscriptionService.purchase(product)
                                    if store.subscriptionService.isPro {
                                        store.dismissPaywall()
                                        dismiss()
                                    }
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(product.displayName)
                                        Text(product.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                        .font(.headline)
                                }
                            }
                        }
                    }
                }

                Section {
                    Button("Restore purchases") {
                        Task { await store.subscriptionService.restore() }
                    }
                }

                Section("Free") {
                    Label("1 place", systemImage: "checkmark.circle")
                    Label("Magnitude ≥ 2.5", systemImage: "checkmark.circle")
                    Label("Manual refresh", systemImage: "checkmark.circle")
                }

                Section {
                    Text(LegalCopy.subscriptionDisclosure)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Link("Privacy Policy", destination: LegalURLs.privacyPolicy)
                    Link("Terms of Use (EULA)", destination: LegalURLs.termsOfUse)
                } footer: {
                    if let message = store.subscriptionService.errorMessage {
                        Text(message)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Upgrade")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        store.dismissPaywall()
                        dismiss()
                    }
                }
            }
            .task {
                await store.subscriptionService.loadProducts()
            }
        }
    }
}