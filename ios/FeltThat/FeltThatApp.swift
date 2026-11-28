import SwiftUI
import SwiftData
import FeltThatCore

@main
struct FeltThatApp: App {
    private let modelContainer: ModelContainer
    @State private var store: AppStore

    init() {
        modelContainer = Self.makeModelContainer()

        let context = ModelContext(modelContainer)
        let store = AppStore(modelContext: context)
        _store = State(wrappedValue: store)
        store.refreshBackgroundTaskRegistration()
    }

    /// On-disk SwiftData. If the schema changed since a prior install, delete the app from the simulator/device and run again.
    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([Place.self, StoredPreferences.self, FeltEntry.self])
        let configuration = ModelConfiguration("FeltThat", schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            #if DEBUG
            assertionFailure("SwiftData on-disk store failed: \(error). Delete the app and reinstall (schema migration).")
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            if let container = try? ModelContainer(for: schema, configurations: [fallback]) {
                return container
            }
            #endif
            fatalError("SwiftData ModelContainer failed: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .modelContainer(modelContainer)
                .task {
                    await store.subscriptionService.loadProducts()
                }
        }
    }
}