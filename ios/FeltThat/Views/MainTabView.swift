import SwiftUI

struct MainTabView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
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