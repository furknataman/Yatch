import SwiftUI

// MARK: - StatusBadge

/// A compact, color-coded pill badge that communicates operational status at a glance.
///
/// Usage:
/// ```swift
/// StatusBadge(.good, text: "Online")
/// StatusBadge(.critical, text: "Engine Fault")
/// StatusBadge(.warning) // icon-only, no text
/// ```
struct StatusBadge: View {

    // ── Status Enumeration ───────────────────────────────────────────

    enum Status: String, CaseIterable, Identifiable {
        case good
        case warning
        case critical
        case neutral

        var id: String { rawValue }

        /// The primary tint color for this status.
        var color: Color {
            switch self {
            case .good:     return HelmColors.seafoam
            case .warning:  return HelmColors.amber
            case .critical: return HelmColors.coral
            case .neutral:  return HelmColors.moonlight
            }
        }

        /// Default SF Symbol name.
        var defaultIcon: String {
            switch self {
            case .good:     return "checkmark.circle.fill"
            case .warning:  return "exclamationmark.triangle.fill"
            case .critical: return "xmark.octagon.fill"
            case .neutral:  return "minus.circle.fill"
            }
        }
    }

    // ── Properties ───────────────────────────────────────────────────

    let status: Status
    let text: String?
    let icon: String?

    // ── Initialiser ──────────────────────────────────────────────────

    /// - Parameters:
    ///   - status: Semantic status level.
    ///   - text: Optional label shown beside the icon. Omit for icon-only mode.
    ///   - icon: Custom SF Symbol name. Falls back to the status default.
    init(_ status: Status, text: String? = nil, icon: String? = nil) {
        self.status = status
        self.text = text
        self.icon = icon
    }

    // ── Body ─────────────────────────────────────────────────────────

    var body: some View {
        HStack(spacing: HelmSpacing.xs) {
            Image(systemName: icon ?? status.defaultIcon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(status.color)

            if let text {
                Text(text)
                    .font(HelmFonts.caption2)
                    .foregroundStyle(status.color)
            }
        }
        .padding(.horizontal, text != nil ? HelmSpacing.sm + 2 : HelmSpacing.sm)
        .padding(.vertical, HelmSpacing.xs + 1)
        .background {
            Capsule(style: .continuous)
                .fill(status.color.opacity(0.12))
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(status.color.opacity(0.25), lineWidth: 0.75)
        }
        // Subtle outer glow matching the status color
        .shadow(color: status.color.opacity(0.30), radius: 6, x: 0, y: 0)
    }
}

// MARK: - Convenience Modifiers

extension StatusBadge {

    /// Returns a badge with larger typography and icon, suitable for dashboard headers.
    func large() -> some View {
        HStack(spacing: HelmSpacing.sm) {
            Image(systemName: icon ?? status.defaultIcon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(status.color)

            if let text {
                Text(text)
                    .font(HelmFonts.subheadline)
                    .foregroundStyle(status.color)
            }
        }
        .padding(.horizontal, HelmSpacing.md)
        .padding(.vertical, HelmSpacing.sm)
        .background {
            Capsule(style: .continuous)
                .fill(status.color.opacity(0.12))
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(status.color.opacity(0.25), lineWidth: 0.75)
        }
        .shadow(color: status.color.opacity(0.30), radius: 8, x: 0, y: 0)
    }
}

// MARK: - Preview

#Preview("StatusBadge Gallery") {
    ZStack {
        HelmColors.ambientGradient
            .ignoresSafeArea()

        VStack(spacing: HelmSpacing.lg) {
            // Standard badges
            HStack(spacing: HelmSpacing.md) {
                StatusBadge(.good, text: "Online")
                StatusBadge(.warning, text: "Low Fuel")
                StatusBadge(.critical, text: "Alert")
                StatusBadge(.neutral, text: "Docked")
            }

            // Icon-only badges
            HStack(spacing: HelmSpacing.md) {
                StatusBadge(.good)
                StatusBadge(.warning)
                StatusBadge(.critical)
                StatusBadge(.neutral)
            }

            // Large variant
            StatusBadge(.good, text: "All Systems Nominal").large()
        }
        .padding()
    }
}
