import SwiftUI
import MapKit
import SwiftData

// MARK: - ActiveTripView

/// Command-center style view for tracking an active trip.
/// Shows a digital chronometer, compass rose, speed/heading instruments,
/// distance traveled, and a live map with route polyline.
struct ActiveTripView: View {

    // MARK: - Dependencies

    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: LogbookViewModel
    @ObservedObject var locationService: LocationService
    let boat: Boat

    // MARK: - Local State

    @State private var motorHoursInput: String = ""
    @State private var showStartConfirmation: Bool = false
    @State private var showStopConfirmation: Bool = false
    @State private var mapCameraPosition: MapCameraPosition = .automatic
    @State private var compassRotation: Double = 0

    // MARK: - Body

    var body: some View {
        ZStack {
            // Ambient background
            HelmColors.ambientGradient
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: HelmSpacing.lg) {

                    // ── Chronometer ────────────────────────────────
                    chronometerSection

                    // ── Compass Rose ───────────────────────────────
                    compassRoseSection

                    // ── Instrument Gauges ──────────────────────────
                    instrumentGaugesSection

                    // ── Mini Map ───────────────────────────────────
                    miniMapSection

                    // ── Engine Control ─────────────────────────────
                    engineControlSection

                }
                .padding(.horizontal, HelmSpacing.md)
                .padding(.top, HelmSpacing.md)
                .padding(.bottom, HelmSpacing.xxl)
            }
        }
        .navigationTitle(String(localized: "Active Trip"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onChange(of: locationService.currentLocation) { _, newLocation in
            guard let location = newLocation, viewModel.isTracking else { return }
            viewModel.addWaypoint(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                speed: locationService.currentSpeedKnots,
                heading: locationService.currentHeading,
                in: modelContext
            )
        }
        .onChange(of: locationService.currentHeading) { _, newHeading in
            withAnimation(HelmAnimation.smooth) {
                compassRotation = newHeading
            }
        }
        .onAppear {
            locationService.requestPermission()
        }
    }

    // MARK: - Chronometer Section

    private var chronometerSection: some View {
        GlassCard {
            VStack(spacing: HelmSpacing.sm) {
                Text(String(localized: "ELAPSED TIME"))
                    .font(HelmFonts.caption2)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                    .tracking(2)

                Text(viewModel.formattedElapsedTime)
                    .font(.system(size: 56, weight: .light, design: .monospaced))
                    .foregroundStyle(HelmColors.pearl)
                    .contentTransition(.numericText())
                    .animation(.linear(duration: 0.1), value: viewModel.formattedElapsedTime)

                if viewModel.isTracking {
                    StatusBadge(.good, text: String(localized: "Tracking"))
                } else {
                    StatusBadge(.neutral, text: String(localized: "Standby"))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Compass Rose Section

    private var compassRoseSection: some View {
        GlassCard {
            VStack(spacing: HelmSpacing.sm) {
                Text(String(localized: "HEADING"))
                    .font(HelmFonts.caption2)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                    .tracking(2)

                ZStack {
                    // Outer ring
                    Circle()
                        .strokeBorder(
                            HelmColors.glassBorderGradient,
                            lineWidth: 2
                        )
                        .frame(width: 180, height: 180)

                    // Cardinal direction marks
                    ForEach(cardinalDirections, id: \.label) { direction in
                        VStack {
                            Text(direction.label)
                                .font(.system(size: direction.isPrimary ? 14 : 10,
                                              weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    direction.isPrimary
                                        ? HelmColors.seafoam
                                        : HelmColors.moonlight.opacity(0.5)
                                )
                            Spacer()
                        }
                        .frame(height: 170)
                        .rotationEffect(.degrees(direction.angle - compassRotation))
                    }

                    // Tick marks around the compass
                    ForEach(0..<36, id: \.self) { index in
                        Rectangle()
                            .fill(
                                index % 9 == 0
                                    ? HelmColors.seafoam
                                    : HelmColors.moonlight.opacity(0.2)
                            )
                            .frame(width: index % 9 == 0 ? 2 : 1,
                                   height: index % 9 == 0 ? 12 : 6)
                            .offset(y: -82)
                            .rotationEffect(.degrees(Double(index) * 10 - compassRotation))
                    }

                    // Center heading indicator (fixed north pointer)
                    VStack {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(HelmColors.coral)
                        Spacer()
                    }
                    .frame(height: 140)

                    // Center heading readout
                    Text(String(format: "%03.0f\u{00B0}", viewModel.isTracking ? compassRotation : 0))
                        .font(.system(size: 24, weight: .semibold, design: .monospaced))
                        .foregroundStyle(HelmColors.pearl)
                }
                .frame(width: 200, height: 200)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Instrument Gauges

    private var instrumentGaugesSection: some View {
        HStack(spacing: HelmSpacing.md) {
            // Speed Over Ground
            instrumentCard(
                label: String(localized: "SOG"),
                value: String(format: "%.1f", viewModel.isTracking ? viewModel.currentSpeed : 0),
                unit: String(localized: "kts"),
                icon: "speedometer"
            )

            // Course Over Ground
            instrumentCard(
                label: String(localized: "COG"),
                value: String(format: "%03.0f", viewModel.isTracking ? viewModel.currentHeading : 0),
                unit: "\u{00B0}",
                icon: "safari"
            )

            // Distance
            instrumentCard(
                label: String(localized: "DIST"),
                value: String(format: "%.2f", viewModel.totalDistance),
                unit: String(localized: "nm"),
                icon: "point.topleft.down.to.point.bottomright.curvepath"
            )
        }
    }

    private func instrumentCard(
        label: String,
        value: String,
        unit: String,
        icon: String
    ) -> some View {
        GlassCard(padding: HelmSpacing.md) {
            VStack(spacing: HelmSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(HelmColors.seafoam)

                Text(label)
                    .font(HelmFonts.caption2)
                    .foregroundStyle(HelmColors.moonlight.opacity(0.6))
                    .tracking(1.5)

                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text(value)
                        .font(.system(size: 22, weight: .semibold, design: .monospaced))
                        .foregroundStyle(HelmColors.pearl)
                        .contentTransition(.numericText())

                    Text(unit)
                        .font(HelmFonts.caption)
                        .foregroundStyle(HelmColors.moonlight.opacity(0.5))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Mini Map

    private var miniMapSection: some View {
        GlassCard(padding: HelmSpacing.sm) {
            VStack(alignment: .leading, spacing: HelmSpacing.sm) {
                HStack {
                    Image(systemName: "map.fill")
                        .foregroundStyle(HelmColors.seafoam)
                    Text(String(localized: "Route"))
                        .font(HelmFonts.headline)
                        .foregroundStyle(HelmColors.pearl)
                    Spacer()
                }
                .padding(.horizontal, HelmSpacing.sm)
                .padding(.top, HelmSpacing.sm)

                Map(position: $mapCameraPosition) {
                    // Route polyline from recorded waypoints
                    if viewModel.waypoints.count >= 2 {
                        MapPolyline(
                            coordinates: viewModel.waypoints.map { $0.coordinate }
                        )
                        .stroke(HelmColors.seafoam, lineWidth: 3)
                    }

                    // Current position marker
                    if let loc = locationService.currentLocation {
                        Annotation(
                            String(localized: "Current"),
                            coordinate: loc.coordinate
                        ) {
                            ZStack {
                                Circle()
                                    .fill(HelmColors.seafoam.opacity(0.3))
                                    .frame(width: 32, height: 32)
                                Circle()
                                    .fill(HelmColors.seafoam)
                                    .frame(width: 12, height: 12)
                                Circle()
                                    .strokeBorder(Color.white, lineWidth: 2)
                                    .frame(width: 12, height: 12)
                            }
                        }
                    }
                }
                .mapStyle(.imagery(elevation: .realistic))
                .mapControls {
                    MapCompass()
                    MapScaleView()
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous))
            }
        }
    }

    // MARK: - Engine Control

    private var engineControlSection: some View {
        GlassCard {
            VStack(spacing: HelmSpacing.md) {
                if !viewModel.isTracking {
                    // Motor hours input before starting
                    VStack(alignment: .leading, spacing: HelmSpacing.sm) {
                        Text(String(localized: "Motor Hours at Start"))
                            .font(HelmFonts.subheadline)
                            .foregroundStyle(HelmColors.moonlight.opacity(0.7))

                        HStack {
                            Image(systemName: "gauge.with.dots.needle.bottom.50percent")
                                .foregroundStyle(HelmColors.seafoam)

                            TextField(String(localized: "e.g. 1250"), text: $motorHoursInput)
                                .font(HelmFonts.data)
                                .keyboardType(.decimalPad)
                                .foregroundStyle(HelmColors.pearl)
                                .tint(HelmColors.seafoam)
                        }
                        .padding(HelmSpacing.md)
                        .background {
                            RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous)
                                .fill(HelmColors.midnight.opacity(0.5))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: HelmRadius.md, style: .continuous)
                                .strokeBorder(HelmColors.oceanBlue.opacity(0.3), lineWidth: 0.75)
                        }
                    }

                    // Start Engine button
                    GlassButton(
                        String(localized: "Start Engine"),
                        icon: "engine.combustion.fill",
                        isFullWidth: true
                    ) {
                        let hours = Double(motorHoursInput) ?? 0
                        viewModel.startTrip(for: boat, motorHours: hours, in: modelContext)
                        locationService.enableBackgroundUpdates()
                        locationService.startTracking()
                    }

                } else {
                    // Active trip info
                    HStack {
                        VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                            Text(String(localized: "Engine Running"))
                                .font(HelmFonts.headline)
                                .foregroundStyle(HelmColors.pearl)

                            Text(String(
                                localized: "Motor Hours: \(String(format: "%.1f", viewModel.estimatedMotorHoursThisTrip))h"
                            ))
                                .font(HelmFonts.data)
                                .foregroundStyle(HelmColors.moonlight.opacity(0.7))
                        }

                        Spacer()

                        // Pulsing engine indicator
                        Circle()
                            .fill(HelmColors.seafoam)
                            .frame(width: 12, height: 12)
                            .shadow(color: HelmColors.seafoam.opacity(0.6), radius: 8)
                            .modifier(PulseModifier())
                    }

                    // Stop Engine button
                    GlassButton(
                        String(localized: "Stop Engine"),
                        icon: "stop.circle.fill",
                        variant: .secondary,
                        isFullWidth: true
                    ) {
                        showStopConfirmation = true
                    }
                    .confirmationDialog(
                        String(localized: "End Trip?"),
                        isPresented: $showStopConfirmation,
                        titleVisibility: .visible
                    ) {
                        Button(String(localized: "Stop Engine & End Trip"), role: .destructive) {
                            locationService.stopTracking()
                            locationService.disableBackgroundUpdates()
                            viewModel.endTrip(in: modelContext)
                        }
                        Button(String(localized: "Cancel"), role: .cancel) { }
                    } message: {
                        Text(String(localized: "This will end the current trip and save all recorded data."))
                    }
                }
            }
        }
    }

    // MARK: - Cardinal Directions Data

    private struct CardinalDirection {
        let label: String
        let angle: Double
        let isPrimary: Bool
    }

    private var cardinalDirections: [CardinalDirection] {
        [
            CardinalDirection(label: "N", angle: 0, isPrimary: true),
            CardinalDirection(label: "NE", angle: 45, isPrimary: false),
            CardinalDirection(label: "E", angle: 90, isPrimary: true),
            CardinalDirection(label: "SE", angle: 135, isPrimary: false),
            CardinalDirection(label: "S", angle: 180, isPrimary: true),
            CardinalDirection(label: "SW", angle: 225, isPrimary: false),
            CardinalDirection(label: "W", angle: 270, isPrimary: true),
            CardinalDirection(label: "NW", angle: 315, isPrimary: false),
        ]
    }
}

// MARK: - Pulse Modifier

/// Gentle breathing animation for active indicator dots.
private struct PulseModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.3 : 1.0)
            .opacity(isPulsing ? 0.7 : 1.0)
            .animation(HelmAnimation.breathe, value: isPulsing)
            .onAppear { isPulsing = true }
    }
}

// MARK: - Preview

#Preview("ActiveTripView") {
    NavigationStack {
        ActiveTripView(
            viewModel: LogbookViewModel(),
            locationService: LocationService(),
            boat: Boat(name: "Sea Breeze", model: "Beneteau Oceanis 46.1", year: 2022)
        )
    }
    .preferredColorScheme(.dark)
}
