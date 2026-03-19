import SwiftUI

// MARK: - View + Glass Modifiers

/// Ergonomic view modifiers that apply the HELM glass design language inline,
/// without wrapping content in a dedicated container view.

// MARK: - Glass Card Modifier

/// Applies the frosted-glass card treatment to any view.
struct HelmGlassCardModifier: ViewModifier {

    var radius: CGFloat
    var padding: CGFloat
    var innerGlow: Bool

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                ZStack {
                    // Frosted material
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)

                    // Nautical tint
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(HelmColors.deepOcean.opacity(0.35))

                    // Top-edge inner glow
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
                    .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
            }
            // Depth shadow
            .shadow(
                color: HelmShadow.md.color,
                radius: HelmShadow.md.radius,
                x: HelmShadow.md.x,
                y: HelmShadow.md.y
            )
    }
}

extension View {

    /// Wraps the view in a frosted glass card surface.
    ///
    /// ```swift
    /// Text("Hello")
    ///     .glassCard()
    /// ```
    func glassCard(
        radius: CGFloat = HelmRadius.lg,
        padding: CGFloat = HelmSpacing.md,
        innerGlow: Bool = true
    ) -> some View {
        modifier(
            HelmGlassCardModifier(
                radius: radius,
                padding: padding,
                innerGlow: innerGlow
            )
        )
    }
}

// MARK: - Glow Effect Modifier

/// Adds a coloured glow (shadow) around the view, simulating neon / status lighting.
struct HelmGlowEffectModifier: ViewModifier {

    var color: Color
    var radius: CGFloat
    var intensity: Double

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(intensity), radius: radius, x: 0, y: 0)
            // Double shadow for richer falloff
            .shadow(color: color.opacity(intensity * 0.5), radius: radius * 0.5, x: 0, y: 0)
    }
}

extension View {

    /// Adds a coloured glow around the view.
    ///
    /// ```swift
    /// Circle()
    ///     .fill(HelmColors.seafoam)
    ///     .glowEffect(color: .helmSeafoam)
    /// ```
    func glowEffect(
        color: Color = HelmColors.seafoam,
        radius: CGFloat = 12,
        intensity: Double = 0.45
    ) -> some View {
        modifier(
            HelmGlowEffectModifier(
                color: color,
                radius: radius,
                intensity: intensity
            )
        )
    }
}

// MARK: - Glass Background Modifier

/// A lighter-weight modifier that only adds the frosted material background
/// (no padding, no outer shadow). Useful when you need glass behind a
/// pre-padded layout.
struct HelmGlassBackgroundModifier: ViewModifier {

    var radius: CGFloat

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        Color.white.opacity(0.12),
                        lineWidth: 0.5
                    )
            }
    }
}

extension View {

    /// Applies only the glass material background without extra padding or shadow.
    func glassBackground(radius: CGFloat = HelmRadius.lg) -> some View {
        modifier(HelmGlassBackgroundModifier(radius: radius))
    }
}

// MARK: - Nautical Gradient Background

extension View {

    /// Fills the background with the full-screen ambient ocean gradient,
    /// ignoring safe areas.
    func helmAmbientBackground() -> some View {
        self.background {
            HelmColors.ambientGradient
                .ignoresSafeArea()
        }
    }
}

// MARK: - Preview

#Preview("View+Glass Modifiers") {
    ZStack {
        HelmColors.ambientGradient.ignoresSafeArea()

        VStack(spacing: HelmSpacing.lg) {
            // .glassCard()
            Text("glassCard()")
                .font(HelmFonts.headline)
                .foregroundStyle(HelmColors.pearl)
                .frame(maxWidth: .infinity)
                .glassCard()

            // .glowEffect()
            Circle()
                .fill(HelmColors.seafoam)
                .frame(width: 40, height: 40)
                .glowEffect(color: .helmSeafoam, radius: 16)

            // .glassBackground()
            Text("glassBackground()")
                .font(HelmFonts.body)
                .foregroundStyle(HelmColors.pearl)
                .padding()
                .glassBackground()
        }
        .padding()
    }
}
