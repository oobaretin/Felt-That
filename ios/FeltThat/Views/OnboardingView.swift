import SwiftUI
import FeltThatCore

struct OnboardingView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var zoneName = "Home"
    @State private var radius: Double = 75
    @State private var unit: DistanceUnit = .miles
    @State private var minMagnitude: Double = 2.5
    @State private var step = 1
    @State private var stepReveal: CGFloat = 1
    @State private var introStagger = false
    @State private var onboardingZip = ""
    @State private var onboardingZipCoordinate: Coordinate?
    @State private var onboardingPostalCode: String?

    private let totalSteps = 3

    var body: some View {
        NavigationStack {
            ZStack {
                FTColor.backgroundGrouped.ignoresSafeArea()

                VStack(alignment: .leading, spacing: FTSpacing.lg) {
                    OnboardingStepHeader(
                        step: step,
                        total: totalSteps,
                        title: stepTitle,
                        subtitle: stepSubtitle
                    )
                    .animation(FTMotion.springSnappy(reduceMotion: reduceMotion), value: step)

                    stepContent
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .opacity(stepReveal)
                        .offset(y: reduceMotion ? 0 : 10 * (1 - stepReveal))

                    Spacer(minLength: FTSpacing.md)
                }
                .padding(FTSpacing.screen)
            }
            .navigationTitle("Felt That")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
            .onAppear {
                introStagger = reduceMotion
                if !reduceMotion {
                    withAnimation(.easeOut(duration: 0.5).delay(FTAnimation.staggerStep)) {
                        introStagger = true
                    }
                }
            }
            .onChange(of: step) { _, _ in
                playStepReveal()
            }
        }
    }

    // MARK: - Step content

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 1:
            introStep
        case 2:
            locationStep
        default:
            filtersStep
        }
    }

    private func playStepReveal() {
        if reduceMotion {
            stepReveal = 1
            return
        }
        stepReveal = 0
        withAnimation(FTMotion.springBouncy(reduceMotion: false)) {
            stepReveal = 1
        }
    }

    // MARK: - Bottom bar (single primary CTA)

    private var bottomBar: some View {
        VStack(spacing: FTSpacing.sm) {
            if step == 2, !locationReady {
                Text("Choose Allow or Don’t Allow in the system dialog.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }

            Button(primaryCTATitle) {
                primaryCTAAction()
            }
            .buttonStyle(.borderedProminent)
            .tint(FTColor.accent)
            .frame(maxWidth: .infinity, minHeight: FTSpacing.minTouchTarget)
            .disabled(step == 2 && !locationReady)

            if step > 1 {
                Button("Back") {
                    FTHaptic.lightImpact()
                    withAnimation(FTMotion.springSnappy(reduceMotion: reduceMotion)) {
                        step -= 1
                    }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(minHeight: 36)
            }
        }
        .padding(.horizontal, FTSpacing.screen)
        .padding(.vertical, FTSpacing.md)
        .background(.ultraThinMaterial)
    }

    private var primaryCTATitle: String {
        step == totalSteps ? "See nearby quakes" : "Continue"
    }

    private func primaryCTAAction() {
        if step < totalSteps {
            FTHaptic.lightImpact()
            withAnimation(FTMotion.springSnappy(reduceMotion: reduceMotion)) {
                step += 1
            }
        } else {
            finish()
        }
    }

    private var stepTitle: String {
        switch step {
        case 1: return "Know when it’s near you"
        case 2: return "Set your first place"
        default: return "How sensitive?"
        }
    }

    private var stepSubtitle: String {
        switch step {
        case 1: return "We watch USGS earthquakes around your home or work — filtered on your device."
        case 2: return "Location centers your watch zone. Refine it later under Places."
        default: return "Defaults work for most people. Change anytime in Settings."
        }
    }

    // MARK: - Steps

    private var introStep: some View {
        VStack(alignment: .leading, spacing: FTSpacing.lg) {
            ZStack {
                ForEach(0 ..< 3, id: \.self) { ring in
                    Circle()
                        .stroke(FTColor.accent.opacity(0.12 + Double(ring) * 0.06), lineWidth: 2)
                        .frame(width: 88 + CGFloat(ring) * 36, height: 88 + CGFloat(ring) * 36)
                        .scaleEffect(introStagger ? 1 : 0.6)
                        .opacity(introStagger ? 1 : 0)
                        .animation(
                            FTMotion.springBouncy(reduceMotion: reduceMotion)
                                .delay(Double(ring) * FTAnimation.staggerStep),
                            value: introStagger
                        )
                }
                Image(systemName: "point.3.connected.trianglepath.dotted")
                    .font(.system(size: 44))
                    .foregroundStyle(FTColor.accent)
                    .symbolEffect(.pulse, options: .repeating, isActive: introStagger && !reduceMotion)
                    .scaleEffect(introStagger ? 1 : 0.5)
                    .opacity(introStagger ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, FTSpacing.sm)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: FTSpacing.xs) {
                Text("Not an emergency system")
                    .font(.subheadline.weight(.semibold))
                Link("Read the USGS disclaimer", destination: URL(string: "https://earthquake.usgs.gov/")!)
                    .font(.footnote)
            }
            .opacity(introStagger ? 1 : 0.35)
        }
    }

    private var locationStep: some View {
        VStack(alignment: .leading, spacing: FTSpacing.md) {
            Text("Location")
                .font(.headline)
            Text("We only use this to center your first watch zone.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("Allow location access") {
                FTHaptic.lightImpact()
                store.locationService.beginLocationUpdates()
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity, minHeight: FTSpacing.minTouchTarget)
            .disabled(
                store.locationService.authorizationStatus == .authorizedWhenInUse
                    || store.locationService.authorizationStatus == .authorizedAlways
            )

            statusText
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(FTSpacing.md)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))

            Text("Or use a US ZIP code")
                .font(.subheadline.weight(.medium))
                .padding(.top, FTSpacing.xs)

            ZipCodeLookupSection(
                zipCode: $onboardingZip,
                resolvedCoordinate: $onboardingZipCoordinate,
                resolvedPostalCode: $onboardingPostalCode
            ) { summary in
                if zoneName == "Home" {
                    let city = summary.split(separator: "(").first.map(String.init)?.trimmingCharacters(in: .whitespaces)
                    if let city, !city.isEmpty {
                        zoneName = city
                    }
                }
            }
        }
        .onAppear {
            store.locationService.beginLocationUpdates()
        }
    }

    private var locationReady: Bool {
        onboardingZipCoordinate != nil
            || store.locationService.authorizationStatus != .notDetermined
    }

    @ViewBuilder
    private var statusText: some View {
        switch store.locationService.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            if let c = store.locationService.currentCoordinate {
                Label(
                    String(format: "Center: %.2f°, %.2f°", c.latitude, c.longitude),
                    systemImage: "checkmark.circle.fill"
                )
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            } else {
                Text("Getting GPS… you can still continue.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        case .denied, .restricted:
            Text("Location off — we’ll use a default city. Edit under Places.")
                .font(.caption)
                .foregroundStyle(.orange)
        default:
            Text("Waiting for permission…")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var filtersStep: some View {
        VStack(alignment: .leading, spacing: FTSpacing.md) {
            VStack(alignment: .leading, spacing: FTSpacing.xs) {
                Text("Place name")
                    .font(.subheadline.weight(.medium))
                TextField("Home", text: $zoneName)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: FTSpacing.xs) {
                Text("Radius")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                Picker("Units", selection: $unit) {
                    ForEach(DistanceUnit.allCases, id: \.self) { u in
                        Text(u == .miles ? "Miles" : "Kilometers").tag(u)
                    }
                }
                .pickerStyle(.segmented)
                Stepper(value: $radius, in: 25 ... 500, step: 25) {
                    Text("\(Int(radius)) \(unit.displayName)")
                        .font(.subheadline)
                }
            }
            .padding(FTSpacing.md)
            .background(Color(.secondarySystemGroupedBackground).opacity(0.6), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: FTSpacing.xs) {
                Text("Minimum magnitude")
                    .font(.subheadline.weight(.medium))
                Text("\(minMagnitude, specifier: "%.1f")")
                    .font(.title3.monospacedDigit())
                Slider(value: $minMagnitude, in: 2.5 ... 6.0, step: 0.5)
                Text("Free: M2.5+. Pro allows M1.0+ with alerts.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func finish() {
        let coord = onboardingZipCoordinate
            ?? store.locationService.currentCoordinate
            ?? Coordinate(latitude: 37.7749, longitude: -122.4194)
        store.completeOnboarding(
            zoneName: zoneName,
            coordinate: coord,
            radius: radius,
            unit: unit,
            minMagnitude: max(minMagnitude, UserPreferences.freeMinimumMagnitude),
            postalCode: onboardingPostalCode
        )
        FTHaptic.success()
        Task {
            await store.refreshEvents()
        }
    }
}