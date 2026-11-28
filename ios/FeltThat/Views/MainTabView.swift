import SwiftUI

struct MainTabView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(spacing: 0) {
            if store.persistenceDegraded {
                Text("Local save is temporarily unavailable. Delete and reinstall the app to restore storage, or keep using in-memory mode this session.")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, FTSpacing.screen)
                    .padding(.vertical, FTSpacing.xs)
                    .frame(maxWidth: .infinity)
                    .background(Color.orange.opacity(0.12))
            }
        TabView {
            FeedView()
                .tabItem {
                    Label("Nearby", systemImage: "point.3.connected.trianglepath.dotted")
                }
                .accessibilityLabel("Nearby earthquakes")
            ZonesView()
                .tabItem { Label("Places", systemImage: "mappin.and.ellipse") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .fullScreenCover(isPresented: Bindable(store).isPaywallPresented, onDismiss: {
            store.dismissPaywall()
        }) {
            PaywallView()
        }
        }
    }
}