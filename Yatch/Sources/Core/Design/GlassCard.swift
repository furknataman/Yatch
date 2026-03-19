import SwiftUI

// MARK: - GlassCard

/// A frosted-glass card container that wraps arbitrary SwiftUI content.
///
/// Usage:
/// ```swift
/// GlassCard {
///     Text("Engine Status")
/// }
/// ```
struct GlassCard<Content: View>: View {

    // ── Configuration ────────────────────────────────────────────────

    /// Corner radius of the card. Defaults to `HelmRadius.lg`.
    var radius: CGFloat

    /// Whether to show a subtle inner glow along the top edge.
    var innerGlow: Bool

    /// Custom padding applied inside the card.
    var padding: CGFloat

    /// Content builder.
    @ViewBuilder var content: () -> Content

    // ── Initialiser ──────────────────────────────────────────────────

    init(
        radius: CGFloat = HelmRadius.lg,
        innerGlow: Bool = true,
        padding: CGFloat = HelmSpacing.md,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.radius = radius
        self.innerGlow = innerGlow
        self.padding = padding
        self.content = content
    }

    // ── Body ─────────────────────────────────────────────────────────

    var body: some View {
        content()
            .padding(padding)
            .background {
                ZStack {
                    // Frosted material layer
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)

                    // Subtle tinted overlay to push the nautical palette through
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(HelmColors.deepOcean.opacity(0.35))

                    // Inner glow highlight along top edge
                    if innerGlow {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.12),
                                        Color.white.opacity(0.03),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                }
            }
            // Subtle glass border
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        HelmColors.glassBorderGradient,
                        lineWidth: 0.75
                    )
            }
            // Outer shadow for depth
            .shadow(
                color: HelmShadow.md.color,
                radius: HelmShadow.md.radius,
                x: HelmShadow.md.x,
                y: HelmShadow.md.y
            )
    }
}

// MARK: - Variant: GlassCardStyle

/// Pre-built style variants that adjust tint and border intensity.
enum GlassCardStyle {
    /// Default translucent card.
    case standard
    /// Slightly elevated card with stronger border and deeper tint.
    case elevated
    /// Minimal card with no inner glow and thinner border.
    case subtle
}

// MARK: - Styled Convenience Initialiser

extension GlassCard {

    /// Create a card using a predefined style.
    init(
        style: GlassCardStyle,
        radius: CGFloat = HelmRadius.lg,
        padding: CGFloat = HelmSpacing.md,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.radius = radius
        self.padding = padding
        self.content = content

        switch style {
        case .standard:
            self.innerGlow = true
        case .elevated:
            self.innerGlow = true
        case .subtle:
            self.innerGlow = false
        }
    }
}

// MARK: - Preview

#Preview("GlassCard Variants") {
    ZStack {
        HelmColors.ambientGradient
            .ignoresSafeArea()

        VStack(spacing: HelmSpacing.lg) {
            GlassCard {
                HStack {
                    Image(systemName: "engine.combustion")
                        .font(.title2)
                        .foregroundStyle(HelmColors.seafoam)
                    VStack(alignment: .leading, spacing: HelmSpacing.xs) {
                        Text("Engine Status")
                            .font(HelmFonts.headline)
                            .foregroundStyle(HelmColors.pearl)
                        Text("All systems nominal")
                            .font(HelmFonts.caption)
                            .foregroundStyle(HelmColors.moonlight.opacity(0.7))
                    }
                    Spacer()
                }
            }

            GlassCard(style: .subtle) {
                Text("Subtle variant")
                    .font(HelmFonts.body)
                    .foregroundStyle(HelmColors.pearl)
            }

            GlassCard(style: .elevated, radius: HelmRadius.xl) {
                Text("Elevated variant")
                    .font(HelmFonts.body)
                    .foregroundStyle(HelmColors.pearl)
            }
        }
        .padding()
    }
}
