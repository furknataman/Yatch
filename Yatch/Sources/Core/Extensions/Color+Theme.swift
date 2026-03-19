import SwiftUI

// MARK: - Color + HELM Theme

/// Dot-syntax shortcuts so views can write `.helmNavy` or `Color.helmSeafoam`
/// instead of reaching into `HelmColors` directly. This keeps call sites
/// concise while maintaining a single source of truth in `Theme.swift`.

extension Color {

    // ── Primary Palette ──────────────────────────────────────────────

    /// Deep navy (#0A1628) -- primary background.
    static let helmNavy       = HelmColors.navy
    /// Ocean depth (#0D2137) -- layered card surfaces.
    static let helmDeepOcean  = HelmColors.deepOcean
    /// Mid-tone blue (#1B4B7A) -- interactive accents.
    static let helmOceanBlue  = HelmColors.oceanBlue

    // ── Accent Palette ───────────────────────────────────────────────

    /// Bright teal (#2DD4BF) -- CTAs and success.
    static let helmSeafoam    = HelmColors.seafoam
    /// Warm coral (#FF6B6B) -- destructive / critical.
    static let helmCoral      = HelmColors.coral
    /// Warm amber (#F59E0B) -- warnings and highlights.
    static let helmAmber      = HelmColors.amber

    // ── Neutral Palette ──────────────────────────────────────────────

    /// Near-white (#F8FAFC) -- primary text on dark.
    static let helmPearl      = HelmColors.pearl
    /// Soft silver (#E2E8F0) -- secondary text and dividers.
    static let helmMoonlight  = HelmColors.moonlight
    /// Deepest dark (#020817) -- overlays.
    static let helmMidnight   = HelmColors.midnight

    // ── Semantic ─────────────────────────────────────────────────────

    static let helmSuccess    = HelmColors.success
    static let helmWarning    = HelmColors.warning
    static let helmCritical   = HelmColors.critical
    static let helmInfo       = HelmColors.info
}

// MARK: - ShapeStyle conformance helpers

extension ShapeStyle where Self == Color {

    /// Convenience: `foregroundStyle(.helmNavy)`.
    static var helmNavy:      Color { HelmColors.navy }
    static var helmDeepOcean: Color { HelmColors.deepOcean }
    static var helmOceanBlue: Color { HelmColors.oceanBlue }
    static var helmSeafoam:   Color { HelmColors.seafoam }
    static var helmCoral:     Color { HelmColors.coral }
    static var helmAmber:     Color { HelmColors.amber }
    static var helmPearl:     Color { HelmColors.pearl }
    static var helmMoonlight: Color { HelmColors.moonlight }
    static var helmMidnight:  Color { HelmColors.midnight }
}

// MARK: - Adaptive helpers

extension Color {

    /// Returns a version of this color blended with white at the given ratio.
    /// Useful for hover / highlight states.
    func lightened(by amount: Double = 0.15) -> Color {
        let clamped = min(max(amount, 0), 1)
        return self.opacity(1.0 - clamped)
            // SwiftUI doesn't expose direct blend, so we layer:
            // use an overlay in practice. This helper exists for symmetry.
    }

    /// Returns the color with reduced saturation -- handy for disabled states.
    func muted(opacity: Double = 0.45) -> Color {
        self.opacity(opacity)
    }
}
