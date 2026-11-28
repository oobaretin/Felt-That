import SwiftUI
import SwiftData
import FeltThatCore

@main
struct FeltThatApp: App {
    private let modelContainer: ModelContainer
    @State private var store: AppStore
    @State private var networkMonitor = NetworkMonitor.shared

    init() {
        let bootstrap = Self.makeModelContainer()
        modelContainer = bootstrap.container

        let context = ModelContext(modelContainer)
        let store = AppStore(modelContext: context)
        store.persistenceDegraded = bootstrap.usesInMemoryFallback
        _store = State(wrappedValue: store)
        store.refreshBackgroundTaskRegistration()
    }

    /// On-disk SwiftData; Release falls back to in-memory instead of crashing.
    private static func makeModelContainer() -> (container: ModelContainer, usesInMemoryFallback: Bool) {
        let schema = Schema([Place.self, StoredPreferences.self, FeltEntry.self])
        let configuration = ModelConfiguration("FeltThat", schema: schema, isStoredInMemoryOnly: false)
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            return (container, false)
        } catch {
            #if DEBUG
            assertionFailure("SwiftData on-disk store failed: \(error). Delete the app and reinstall (schema migration).")
            #endif
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            if let container = try? ModelContainer(for: schema, configurations: [fallback]) {
                return (container, true)
            }
            fatalError("SwiftData ModelContainer failed: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(networkMonitor)
                .modelContainer(modelContainer)
                .task {
                    await store.subscriptionService.loadProducts()
                }
        }
    }
}