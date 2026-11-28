import SwiftUI
import FeltThatCore

/// ZIP entry + lookup used in onboarding and the place editor.
struct ZipCodeLookupSection: View {
    @Binding var zipCode: String
    @Binding var resolvedCoordinate: Coordinate?
    @Binding var resolvedPostalCode: String?
    var onResolvedPlaceName: ((String) -> Void)?

    @State private var statusMessage: String?
    @State private var statusIsError = false
    @State private var isLookingUp = false

    var body: some View {
        VStack(alignment: .leading, spacing: FTSpacing.sm) {
            Text("ZIP code")
                .font(.subheadline.weight(.medium))

            HStack(spacing: FTSpacing.sm) {
                TextField("e.g. 90210", text: $zipCode)
                    .keyboardType(.numberPad)
                    .textContentType(.postalCode)
                    .textFieldStyle(.roundedBorder)

                Button("Look up") {
                    Task { await performLookup() }
                }
                .buttonStyle(.borderedProminent)
                .tint(FTColor.accent)
                .disabled(isLookingUp || ZipCodeGeocoder.normalize(zipCode) == nil)
            }

            if isLookingUp {
                HStack(spacing: FTSpacing.xs) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Looking up ZIP…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let statusMessage {
                Text(statusMessage)
                    .font(.caption)
                    .foregroundStyle(statusIsError ? .orange : .secondary)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func performLookup() async {
        statusMessage = nil
        statusIsError = false
        isLookingUp = true
        defer { isLookingUp = false }

        do {
            let result = try await ZipCodeGeocoder.lookup(zipCode)
            resolvedCoordinate = result.coordinate
            resolvedPostalCode = result.normalizedZIP
            zipCode = result.normalizedZIP
            statusMessage = "Center: \(result.placeSummary)"
            onResolvedPlaceName?(result.placeSummary)
            FTHaptic.success()
        } catch {
            resolvedCoordinate = nil
            resolvedPostalCode = nil
            statusMessage = error.localizedDescription
            statusIsError = true
        }
    }
}