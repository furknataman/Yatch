import SwiftUI

// MARK: - GlassButton

/// A premium glassmorphism button with two visual variants:
/// - **primary**: Seafoam gradient fill with glass overlay -- for main CTAs.
/// - **secondary**: Transparent glass with a visible border -- for secondary actions.
///
/// Fires haptic feedback on tap via `UIImpactFeedbackGenerator`.
///
/// Usage:
/// ```swift
/// GlassButton("Start Engine", icon: "engine.combustion") { }
/// GlassButton("Cancel", variant: .secondary) { }
/// ```
struct GlassButton: View {

    // ── Variant ──────────────────────────────────────────────────────

    enum Variant {
        case primary
        case secondary
    }

    // ── Properties ───────────────────────────────────────────────────

    let title: String
    let icon: String?
    let variant: Variant
    let isFullWidth: Bool
    let action: () -> Void

    // ── State ────────────────────────────────────────────────────────

    @State private var isPressed = false

    // ── Initialiser ──────────────────────────────────────────────────

    init(
        _ title: String,
        icon: String? = nil,
        variant: Variant = .primary,
        isFullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.variant = variant
        self.isFullWidth = isFullWidth
        self.action = action
    }

    // ── Body ─────────────────────────────────────────────────────────

    var body: some View {
        Button {
            triggerHaptic()
            action()
        } label: {
            label
        }
        .buttonStyle(GlassButtonPressStyle())
    }

    // ── Label ────────────────────────────────────────────────────────

    @ViewBuilder
    private var label: some View {
        HStack(spacing: HelmSpacing.sm) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
            }
            Text(title)
                .font(HelmFonts.headline)
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, HelmSpacing.lg)
        .padding(.vertical, HelmSpacing.md - 2)
        .frame(maxWidth: isFullWidth ? .infinity : nil)
        .background { backgroundView }
        .overlay { borderOverlay }
        .clipShape(Capsule(style: .continuous))
        .shadow(
            color: glowColor.opacity(0.35),
            radius: 10,
            x: 0,
            y: 4
        )
    }

    // ── Background ───────────────────────────────────────────────────

    @ViewBuilder
    private var backgroundView: some View {
        switch variant {
        case .primary:
            ZStack {
                // Gradient base
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                HelmColors.seafoam,
                                HelmColors.seafoam.opacity(0.75)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Glass sheen overlay
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.25),
                                Color.white.opacity(0.0)
                            ],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
            }

        case .secondary:
            ZStack {
                Capsule(style: .continuous)
                    .fill(.ultraThinMaterial)

                Capsule(style: .continuous)
                    .fill(HelmColors.deepOcean.opacity(0.30))
            }
        }
    }

    // ── Border ───────────────────────────────────────────────────────

    @ViewBuilder
    private var borderOverlay: some View {
        switch variant {
        case .primary:
            Capsule(style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.35),
                            Color.white.opacity(0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.75
                )

        case .secondary:
            Capsule(style: .continuous)
                .strokeBorder(
                    HelmColors.glassBorderGradient,
                    lineWidth: 0.75
                )
        }
    }

    // ── Colors ───────────────────────────────────────────────────────

    private var foregroundColor: Color {
        switch variant {
        case .primary:   return HelmColors.midnight
        case .secondary: return HelmColors.pearl
        }
    }

    private var glowColor: Color {
        switch variant {
        case .primary:   return HelmColors.seafoam
        case .secondary: return HelmColors.oceanBlue
        }
    }

    // ── Haptics ──────────────────────────────────────────────────────

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: variant == .primary ? .medium : .light)
        generator.impactOccurred()
    }
}

// MARK: - Press Animation Style

/// Custom `ButtonStyle` that scales the button on press with a spring animation.
private struct GlassButtonPressStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(HelmAnimation.snappy, value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview("GlassButton Variants") {
    ZStack {
        HelmColors.ambientGradient
            .ignoresSafeArea()

        VStack(spacing: HelmSpacing.lg) {
            GlassButton("Start Engine", icon: "engine.combustion") { }
            GlassButton("Set Course", icon: "location.fill") { }
            GlassButton("Cancel", variant: .secondary) { }
            GlassButton("View Log", icon: "doc.text", variant: .secondary) { }
            GlassButton("Full Width Primary", icon: "bolt.fill", isFullWidth: true) { }
                .padding(.horizontal, HelmSpacing.lg)
        }
        .padding()
    }
}
