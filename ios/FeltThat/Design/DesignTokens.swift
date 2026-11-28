import SwiftUI
import UIKit

// MARK: - Spacing (8pt grid)

enum FTSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let screen: CGFloat = 20
    static let minTouchTarget: CGFloat = 44
}

// MARK: - Color

enum FTColor {
    static let accent = Color(red: 1.0, green: 0.451, blue: 0.0)
    static let backgroundGrouped = Color(.systemGroupedBackground)
    static let destructive = Color.red

    static func magnitude(_ mag: Double) -> Color {
        switch mag {
        case 5...: return .red
        case 4 ..< 5: return .orange
        case 3 ..< 4: return .yellow
        default: return .mint
        }
    }
}

// MARK: - Typography (Dynamic Type–friendly)

enum FTFont {
    static let rowTitle = Font.headline
    static let rowMeta = Font.caption
    static let screenTitle = Font.title2.bold()
}

// MARK: - Motion

enum FTMotion {
    static var reduceMotion: Bool {
        UIAccessibility.isReduceMotionEnabled
    }

    static func springSnappy(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .linear(duration: 0.2)
            : .spring(response: 0.35, dampingFraction: 0.82, blendDuration: 0)
    }

    static func springBouncy(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .linear(duration: 0.25)
            : .spring(response: 0.5, dampingFraction: 0.72, blendDuration: 0)
    }
}

enum FTAnimation {
    static let pulseDuration: Double = 0.45
    static let staggerStep: Double = 0.05
}

// MARK: - Haptics

enum FTHaptic {
    static func success() {
        guard !FTMotion.reduceMotion else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func lightImpact() {
        guard !FTMotion.reduceMotion else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - View modifiers

struct FTPulseSuccessModifier: ViewModifier {
    let isActive: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isActive && !reduceMotion ? 1.03 : 1)
            .shadow(
                color: FTColor.accent.opacity(isActive && !reduceMotion ? 0.35 : 0),
                radius: isActive ? 10 : 0
            )
            .animation(FTMotion.springSnappy(reduceMotion: reduceMotion), value: isActive)
    }
}

/// Opacity + blur + scale crossfade for swapping major regions (e.g. list ↔ map).
struct FTCrossfadePresenceModifier: ViewModifier {
    let isPresented: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isPresented ? 1 : 0)
            .blur(radius: isPresented || reduceMotion ? 0 : 10)
            .scaleEffect(isPresented || reduceMotion ? 1 : 0.97)
            .allowsHitTesting(isPresented)
            .accessibilityHidden(!isPresented)
    }
}

extension View {
    func ftPulseSuccess(_ isActive: Bool) -> some View {
        modifier(FTPulseSuccessModifier(isActive: isActive))
    }

    func ftCrossfadePresence(_ isPresented: Bool) -> some View {
        modifier(FTCrossfadePresenceModifier(isPresented: isPresented))
    }

    @ViewBuilder
    func ftMatchedGeometry<ID: Hashable>(
        id: ID,
        in namespace: Namespace.ID?,
        enabled: Bool
    ) -> some View {
        if enabled, let namespace {
            matchedGeometryEffect(id: id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func ftNavigationZoom(
        sourceID: String,
        in namespace: Namespace.ID?,
        enabled: Bool
    ) -> some View {
        if #available(iOS 18.0, *), enabled, let namespace {
            navigationTransition(.zoom(sourceID: sourceID, in: namespace))
        } else {
            self
        }
    }
}

enum EventZoomID {
    static func card(_ matchID: String) -> String { "event-card-\(matchID)" }
    static func magnitude(_ matchID: String) -> String { "event-mag-\(matchID)" }
    static func place(_ matchID: String) -> String { "event-place-\(matchID)" }
}