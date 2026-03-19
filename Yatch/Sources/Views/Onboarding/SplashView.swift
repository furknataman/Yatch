import SwiftUI

// MARK: - SplashView

/// Full-screen onboarding splash with the HELM brand, animated wave shapes,
/// and a "Get Started" call-to-action.
struct SplashView: View {

    // MARK: - State

    @State private var showLogo = false
    @State private var showSubtitle = false
    @State private var showButton = false
    @State private var wavePhase: CGFloat = 0
    @State private var compassRotation: Double = 0
    @State private var navigateToIdentity = false

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                // ── Background ──────────────────────────────────────
                backgroundGradient

                // ── Animated Waves ──────────────────────────────────
                wavesLayer

                // ── Content ─────────────────────────────────────────
                VStack(spacing: 0) {
                    Spacer()

                    logoSection
                        .opacity(showLogo ? 1 : 0)
                        .offset(y: showLogo ? 0 : 30)

                    Spacer()

                    buttonSection
                        .opacity(showButton ? 1 : 0)
                        .offset(y: showButton ? 0 : 20)

                    Spacer()
                        .frame(height: HelmSpacing.xxl + HelmSpacing.lg)
                }
                .padding(.horizontal, HelmSpacing.lg)
            }
            .ignoresSafeArea()
            .navigationDestination(isPresented: $navigateToIdentity) {
                BoatIdentityView()
            }
            .onAppear {
                startEntranceAnimations()
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                HelmColors.midnight,
                HelmColors.navy,
                HelmColors.deepOcean
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Animated Waves

    private var wavesLayer: some View {
        VStack {
            Spacer()
            ZStack {
                SplashWaveShape(phase: wavePhase, amplitude: 18, frequency: 1.2)
                    .fill(HelmColors.oceanBlue.opacity(0.15))
                    .frame(height: 200)
                    .offset(y: 40)

                SplashWaveShape(phase: wavePhase + .pi / 3, amplitude: 14, frequency: 1.6)
                    .fill(HelmColors.seafoam.opacity(0.08))
                    .frame(height: 180)
                    .offset(y: 60)

                SplashWaveShape(phase: wavePhase + .pi, amplitude: 10, frequency: 2.0)
                    .fill(HelmColors.oceanBlue.opacity(0.10))
                    .frame(height: 160)
                    .offset(y: 80)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                wavePhase = .pi * 2
            }
        }
    }

    // MARK: - Logo Section

    private var logoSection: some View {
        VStack(spacing: HelmSpacing.lg) {
            // Compass rose icon
            Image(systemName: "safari")
                .font(.system(size: 64, weight: .thin))
                .foregroundStyle(
                    LinearGradient(
                        colors: [HelmColors.seafoam, HelmColors.seafoam.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .rotationEffect(.degrees(compassRotation))
                .glowEffect(color: HelmColors.seafoam, radius: 20)

            // Brand name
            Text("HELM")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .tracking(14)
                .foregroundStyle(HelmColors.pearl)
                .shadow(color: HelmColors.seafoam.opacity(0.3), radius: 20, x: 0, y: 0)

            // Subtitle
            Text(String(localized: "Your Boat's Digital Twin"))
                .font(HelmFonts.title3)
                .foregroundStyle(HelmColors.moonlight.opacity(0.7))
                .opacity(showSubtitle ? 1 : 0)
                .offset(y: showSubtitle ? 0 : 10)
        }
    }

    // MARK: - Button Section

    private var buttonSection: some View {
        GlassButton(
            String(localized: "Get Started"),
            icon: "arrow.right",
            isFullWidth: true
        ) {
            navigateToIdentity = true
        }
        .padding(.horizontal, HelmSpacing.md)
    }

    // MARK: - Entrance Animations

    private func startEntranceAnimations() {
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            showLogo = true
        }

        withAnimation(.easeOut(duration: 0.8).delay(1.0)) {
            showSubtitle = true
        }

        withAnimation(.easeOut(duration: 0.8).delay(1.4)) {
            showButton = true
        }

        withAnimation(.easeInOut(duration: 12).repeatForever(autoreverses: true)) {
            compassRotation = 15
        }
    }
}

// MARK: - SplashWaveShape

/// A gentle sine-wave shape used for the splash background.
private struct SplashWaveShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.minY + amplitude + 10

        path.move(to: CGPoint(x: 0, y: midY))

        for x in stride(from: 0, through: rect.width, by: 1) {
            let relativeX = x / rect.width
            let y = midY + sin(relativeX * .pi * 2 * frequency + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Close the bottom
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()

        return path
    }
}

// MARK: - Preview

#Preview("Splash View") {
    SplashView()
}
