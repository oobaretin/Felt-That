import SwiftUI

struct MagBadge: View {
    let magnitude: Double
    var compact = false

    private var foreground: Color {
        switch magnitude {
        case 4...: return .white
        default: return Color(white: 0.12)
        }
    }

    var body: some View {
        Text(String(format: "%.1f", magnitude))
            .font(compact ? .caption.bold() : .title3.bold())
            .monospacedDigit()
            .foregroundStyle(foreground)
            .padding(.horizontal, compact ? 8 : 10)
            .padding(.vertical, compact ? 4 : 6)
            .background(FTColor.magnitude(magnitude), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel("Magnitude \(String(format: "%.1f", magnitude))")
    }
}

struct ZoneChip: View {
    let name: String

    var body: some View {
        Text(name)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(FTColor.accent.opacity(0.15), in: Capsule())
            .accessibilityLabel("Zone \(name)")
    }
}

struct OnboardingStepHeader: View {
    let step: Int
    let total: Int
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: FTSpacing.sm) {
            Text("Step \(step) of \(total)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ProgressView(value: Double(step), total: Double(total))
                .tint(FTColor.accent)
            Text(title)
                .font(FTFont.screenTitle)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Redacted stand-in for `EventRow` while USGS data loads.
struct FeedPlaceholderRow: View {
    var body: some View {
        HStack(alignment: .top, spacing: FTSpacing.md) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(FTColor.accent.opacity(0.3))
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 6) {
                Text("Magnitude 3.2 near placeholder")
                    .font(FTFont.rowTitle)
                Text("0 mi from Home · 12 km deep")
                    .font(FTFont.rowMeta)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, FTSpacing.xs)
        .accessibilityHidden(true)
    }
}