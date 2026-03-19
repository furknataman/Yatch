import SwiftUI

// MARK: - Glass Card Modifier

/// Applies the glass-card treatment inline as a view modifier.
struct GlassCardModifier: ViewModifier {
    var radius: CGFloat = HelmRadius.lg
    var padding: CGFloat = HelmSpacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(HelmColors.deepOcean.opacity(0.35))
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
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(HelmColors.glassBorderGradient, lineWidth: 0.75)
            }
            .shadow(
                color: HelmShadow.md.color,
                radius: HelmShadow.md.radius,
                x: HelmShadow.md.x,
                y: HelmShadow.md.y
            )
    }
}

extension View {
    /// Wraps the view in a frosted glass card.
    func glassCard(radius: CGFloat = HelmRadius.lg, padding: CGFloat = HelmSpacing.md) -> some View {
        modifier(GlassCardModifier(radius: radius, padding: padding))
    }
}

// MARK: - Glow Effect Modifier

struct GlowEffectModifier: ViewModifier {
    var color: Color
    var radius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.45), radius: radius, x: 0, y: 0)
    }
}

extension View {
    /// Adds a colored glow shadow around the view.
    func glowEffect(color: Color, radius: CGFloat = 12) -> some View {
        modifier(GlowEffectModifier(color: color, radius: radius))
    }
}
