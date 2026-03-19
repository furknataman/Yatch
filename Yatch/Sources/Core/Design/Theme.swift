import SwiftUI

// MARK: - HELM Design System Theme
// A premium "Apple Liquid Glass + Modern Nautical" design language.

// MARK: - Colors

struct HelmColors {

    // ── Primary Palette ──────────────────────────────────────────────
    /// Deep navy base used for primary backgrounds and navigation chrome.
    static let navy        = Color(hex: 0x0A1628)
    /// Slightly lighter ocean depth for layered card surfaces.
    static let deepOcean   = Color(hex: 0x0D2137)
    /// Mid-tone blue for secondary elements and interactive accents.
    static let oceanBlue   = Color(hex: 0x1B4B7A)

    // ── Accent Palette ───────────────────────────────────────────────
    /// Bright teal/seafoam used for primary CTAs and success states.
    static let seafoam     = Color(hex: 0x2DD4BF)
    /// Warm coral for destructive / critical actions and alerts.
    static let coral       = Color(hex: 0xFF6B6B)
    /// Warm amber for warnings and highlights.
    static let amber       = Color(hex: 0xF59E0B)

    // ── Neutral Palette ──────────────────────────────────────────────
    /// Near-white pearl for primary text on dark surfaces.
    static let pearl       = Color(hex: 0xF8FAFC)
    /// Soft silver for secondary text and dividers.
    static let moonlight   = Color(hex: 0xE2E8F0)
    /// Absolute dark for overlays and deepest backgrounds.
    static let midnight    = Color(hex: 0x020817)

    // ── Semantic Shortcuts ───────────────────────────────────────────
    static let success     = seafoam
    static let warning     = amber
    static let critical    = coral
    static let info        = oceanBlue

    // ── Gradients ────────────────────────────────────────────────────

    /// Primary ocean gradient used for hero sections and headers.
    static let oceanGradient = LinearGradient(
        colors: [navy, deepOcean, oceanBlue.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Accent seafoam gradient for primary buttons and highlighted elements.
    static let seafoamGradient = LinearGradient(
        colors: [seafoam, seafoam.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Subtle glass-border gradient simulating light refraction.
    static let glassBorderGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.25),
            Color.white.opacity(0.08),
            Color.white.opacity(0.15)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Deep ambient gradient for full-screen backgrounds.
    static let ambientGradient = LinearGradient(
        colors: [midnight, navy, deepOcean],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Radial glow used behind floating elements.
    static let glowGradient = RadialGradient(
        colors: [seafoam.opacity(0.25), Color.clear],
        center: .center,
        startRadius: 0,
        endRadius: 120
    )
}

// MARK: - Typography

struct HelmFonts {

    // ── Display / Hero ───────────────────────────────────────────────
    static let largeTitle  = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let title       = Font.system(.title, design: .rounded, weight: .semibold)
    static let title2      = Font.system(.title2, design: .rounded, weight: .semibold)
    static let title3      = Font.system(.title3, design: .rounded, weight: .medium)

    // ── Body ─────────────────────────────────────────────────────────
    static let headline    = Font.system(.headline, design: .default, weight: .semibold)
    static let body        = Font.system(.body, design: .default, weight: .regular)
    static let bodyMedium  = Font.system(.body, design: .default, weight: .medium)
    static let callout     = Font.system(.callout, design: .default, weight: .regular)

    // ── Utility ──────────────────────────────────────────────────────
    static let subheadline = Font.system(.subheadline, design: .default, weight: .medium)
    static let footnote    = Font.system(.footnote, design: .default, weight: .regular)
    static let caption     = Font.system(.caption, design: .default, weight: .regular)
    static let caption2    = Font.system(.caption2, design: .default, weight: .medium)

    // ── Monospaced (for instrument readouts / data) ──────────────────
    static let data        = Font.system(.body, design: .monospaced, weight: .medium)
    static let dataLarge   = Font.system(.title, design: .monospaced, weight: .semibold)
    static let dataSmall   = Font.system(.caption, design: .monospaced, weight: .regular)
}

// MARK: - Spacing

struct HelmSpacing {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 16
    static let lg:  CGFloat = 24
    static let xl:  CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius

struct HelmRadius {
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 24
    static let pill: CGFloat = 999
}

// MARK: - Shadows

struct HelmShadow {

    struct Params {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }

    /// Subtle elevation for resting cards.
    static let sm = Params(
        color: Color.black.opacity(0.15),
        radius: 4,
        x: 0,
        y: 2
    )

    /// Medium elevation for floating cards and sheets.
    static let md = Params(
        color: Color.black.opacity(0.25),
        radius: 12,
        x: 0,
        y: 4
    )

    /// Heavy elevation for modals and popovers.
    static let lg = Params(
        color: Color.black.opacity(0.35),
        radius: 24,
        x: 0,
        y: 8
    )

    /// Colored glow used for active / selected states.
    static func glow(color: Color, radius: CGFloat = 16) -> Params {
        Params(color: color.opacity(0.45), radius: radius, x: 0, y: 0)
    }
}

// MARK: - Animation Curves

struct HelmAnimation {
    static let snappy   = Animation.spring(response: 0.35, dampingFraction: 0.8)
    static let smooth   = Animation.easeInOut(duration: 0.3)
    static let slow     = Animation.easeInOut(duration: 0.6)
    static let wave     = Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)
    static let breathe  = Animation.easeInOut(duration: 3.0).repeatForever(autoreverses: true)
}

// MARK: - Hex Color Initializer (internal)

extension Color {
    /// Create a Color from a hex integer, e.g. `Color(hex: 0x0A1628)`.
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8)  & 0xFF) / 255.0,
            blue:  Double( hex        & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}
