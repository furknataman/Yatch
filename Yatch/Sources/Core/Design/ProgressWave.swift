import SwiftUI

// MARK: - ProgressWave

/// A circular wave-shaped progress indicator that fills from bottom to top with
/// an animated water-surface effect. Ideal for fuel, battery, or tank level
/// readouts on dashboard gauges.
///
/// Usage:
/// ```swift
/// ProgressWave(progress: 0.72, color: HelmColors.seafoam)
///     .frame(width: 120, height: 120)
/// ```
struct ProgressWave: View {

    // ── Properties ───────────────────────────────────────────────────

    /// Progress value clamped to 0...1.
    let progress: Double

    /// The primary wave / fill color.
    var color: Color = HelmColors.seafoam

    /// Whether to display the percentage label in the centre.
    var showLabel: Bool = true

    // ── Animation State ──────────────────────────────────────────────

    @State private var phase: CGFloat = 0

    // ── Body ─────────────────────────────────────────────────────────

    var body: some View {
        let clamped = min(max(progress, 0), 1)

        GeometryReader { _ in
            ZStack {
                // Background circle
                Circle()
                    .fill(HelmColors.deepOcean.opacity(0.5))

                // Rear wave layer (lighter, slightly offset phase)
                WaveShape(
                    progress: clamped,
                    waveHeight: 6,
                    phase: phase + .pi / 2
                )
                .fill(color.opacity(0.35))

                // Primary wave layer
                WaveShape(
                    progress: clamped,
                    waveHeight: 8,
                    phase: phase
                )
                .fill(
                    LinearGradient(
                        colors: [
                            color.opacity(0.8),
                            color.opacity(0.55)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // Percentage label
                if showLabel {
                    Text("\(Int(clamped * 100))%")
                        .font(HelmFonts.dataLarge)
                        .foregroundStyle(HelmColors.pearl)
                        .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
                        .contentTransition(.numericText())
                }
            }
            .clipShape(Circle())
            // Glass border
            .overlay {
                Circle()
                    .strokeBorder(
                        HelmColors.glassBorderGradient,
                        lineWidth: 1
                    )
            }
            // Glow
            .shadow(color: color.opacity(0.25), radius: 12, x: 0, y: 0)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            withAnimation(
                .linear(duration: 2.5)
                .repeatForever(autoreverses: false)
            ) {
                phase = .pi * 2
            }
        }
    }
}

// MARK: - WaveShape

/// A `Shape` that draws a sine-wave surface at a vertical position determined
/// by `progress`, then fills everything below to the bottom of the frame.
struct WaveShape: Shape {

    /// 0 = empty (wave at bottom), 1 = full (wave at top).
    var progress: Double

    /// Peak-to-trough height in points.
    var waveHeight: CGFloat

    /// Phase offset driving the continuous animation.
    var phase: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(CGFloat(progress), phase) }
        set {
            progress = Double(newValue.first)
            phase = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let width  = rect.width
        let height = rect.height

        // Vertical baseline of the wave surface, measured from the top.
        let baseline = height * (1.0 - CGFloat(progress))

        // Full wave cycles across the width.
        let frequency: CGFloat = 2.0

        path.move(to: CGPoint(x: 0, y: baseline))

        // Draw the sine wave across the width, 1pt steps for smoothness.
        var x: CGFloat = 0
        while x <= width {
            let relativeX = x / width
            let sine = sin((relativeX * frequency * .pi * 2) + phase)
            let y = baseline + sine * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
            x += 1
        }

        // Close path along the bottom edge.
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()

        return path
    }
}

// MARK: - ProgressWaveBar (Linear variant)

/// A rectangular wave-filled progress bar for inline usage where a circular
/// gauge would not fit.
///
/// ```swift
/// ProgressWaveBar(progress: 0.45, color: HelmColors.amber)
///     .frame(height: 32)
/// ```
struct ProgressWaveBar: View {

    let progress: Double
    var color: Color = HelmColors.seafoam
    var showLabel: Bool = true

    @State private var phase: CGFloat = 0

    var body: some View {
        let clamped = min(max(progress, 0), 1)

        GeometryReader { _ in
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                    .fill(HelmColors.deepOcean.opacity(0.5))

                // Rear wave
                WaveBarShape(
                    progress: clamped,
                    waveHeight: 3,
                    phase: phase + .pi / 2
                )
                .fill(color.opacity(0.30))

                // Primary wave
                WaveBarShape(
                    progress: clamped,
                    waveHeight: 4,
                    phase: phase
                )
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.9), color.opacity(0.6)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

                // Percentage label
                if showLabel {
                    Text("\(Int(clamped * 100))%")
                        .font(HelmFonts.caption2)
                        .foregroundStyle(HelmColors.pearl)
                        .padding(.horizontal, HelmSpacing.sm)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: HelmRadius.sm, style: .continuous)
                    .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.5)
            }
        }
        .onAppear {
            withAnimation(
                .linear(duration: 3.0)
                .repeatForever(autoreverses: false)
            ) {
                phase = .pi * 2
            }
        }
    }
}

// MARK: - WaveBarShape

/// Fills left-to-right with a wavy leading edge on the right side of the fill.
struct WaveBarShape: Shape {

    var progress: Double
    var waveHeight: CGFloat
    var phase: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(CGFloat(progress), phase) }
        set {
            progress = Double(newValue.first)
            phase = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let fillX = rect.width * CGFloat(progress)
        let frequency: CGFloat = 3.0

        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: max(fillX - waveHeight, 0), y: 0))

        // Wavy right edge
        var y: CGFloat = 0
        while y <= rect.height {
            let relativeY = y / rect.height
            let sine = sin((relativeY * frequency * .pi * 2) + phase)
            let x = fillX + sine * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
            y += 1
        }

        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()

        return path
    }
}

// MARK: - Previews

#Preview("ProgressWave Circle") {
    ZStack {
        HelmColors.ambientGradient.ignoresSafeArea()

        HStack(spacing: HelmSpacing.lg) {
            ProgressWave(progress: 0.30, color: HelmColors.coral)
                .frame(width: 100, height: 100)

            ProgressWave(progress: 0.65, color: HelmColors.seafoam)
                .frame(width: 100, height: 100)

            ProgressWave(progress: 0.92, color: HelmColors.amber)
                .frame(width: 100, height: 100)
        }
    }
}

#Preview("ProgressWaveBar") {
    ZStack {
        HelmColors.ambientGradient.ignoresSafeArea()

        VStack(spacing: HelmSpacing.md) {
            ProgressWaveBar(progress: 0.45, color: HelmColors.seafoam)
                .frame(height: 28)
            ProgressWaveBar(progress: 0.78, color: HelmColors.amber)
                .frame(height: 28)
            ProgressWaveBar(progress: 0.15, color: HelmColors.coral)
                .frame(height: 28)
        }
        .padding(.horizontal, HelmSpacing.lg)
    }
}
