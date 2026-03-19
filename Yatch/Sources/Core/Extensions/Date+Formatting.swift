import Foundation

// MARK: - Date + Nautical Formatting

/// Formatting helpers tailored for a yacht management app. Provides
/// nautical-log-style date and time strings commonly seen in ship logs,
/// weather reports, and maritime communications.

extension Date {

    // MARK: - Nautical Log Formats

    /// Full nautical log entry format.
    /// Example: **19 MAR 2026 — 14:32 UTC**
    var nauticalLogFull: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy — HH:mm 'UTC'"
        f.timeZone = TimeZone(identifier: "UTC")
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: self).uppercased()
    }

    /// Compact nautical log date without time.
    /// Example: **19 MAR 2026**
    var nauticalDate: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: self).uppercased()
    }

    /// 24-hour nautical time in UTC.
    /// Example: **14:32 UTC**
    var nauticalTime: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm 'UTC'"
        f.timeZone = TimeZone(identifier: "UTC")
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: self)
    }

    /// Four-digit military / maritime time (no separator).
    /// Example: **1432**
    var maritimeTime: String {
        let f = DateFormatter()
        f.dateFormat = "HHmm"
        f.timeZone = TimeZone(identifier: "UTC")
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: self)
    }

    // MARK: - Relative / Conversational

    /// Human-readable relative string suited for activity feeds.
    /// Uses the system `RelativeDateTimeFormatter`.
    /// Example: **2 hours ago**, **yesterday**, **3 days ago**
    var relativeNautical: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.localizedString(for: self, relativeTo: .now)
    }

    /// Short relative tag — e.g. **"2h ago"**, **"5d ago"**.
    var relativeShort: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.localizedString(for: self, relativeTo: .now)
    }

    // MARK: - Voyage / Trip Helpers

    /// Duration between two dates expressed as a voyage summary.
    /// Example: **3d 14h 22m**
    static func voyageDuration(from start: Date, to end: Date) -> String {
        let interval = end.timeIntervalSince(start)
        guard interval > 0 else { return "0m" }

        let totalMinutes = Int(interval) / 60
        let days    = totalMinutes / 1440
        let hours   = (totalMinutes % 1440) / 60
        let minutes = totalMinutes % 60

        var parts: [String] = []
        if days > 0    { parts.append("\(days)d") }
        if hours > 0   { parts.append("\(hours)h") }
        if minutes > 0 { parts.append("\(minutes)m") }

        return parts.joined(separator: " ")
    }

    /// Elapsed time since this date as a voyage-style string.
    /// Example: **1d 6h 12m**
    var voyageElapsed: String {
        Date.voyageDuration(from: self, to: .now)
    }

    // MARK: - ISO 8601 (API round-trips)

    /// ISO 8601 string with fractional seconds, always in UTC.
    /// Example: **2026-03-19T14:32:07.000Z**
    var iso8601UTC: String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: self)
    }

    /// Parse an ISO 8601 string back into a `Date`.
    static func fromISO8601(_ string: String) -> Date? {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = f.date(from: string) { return date }
        // Retry without fractional seconds
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: string)
    }

    // MARK: - Watch Bell System (traditional nautical)

    /// Returns the traditional ship's watch and bell for the current UTC hour.
    /// Example: **First Watch — 4 Bells**
    var shipsBell: String {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: self)
        let minute = calendar.component(.minute, from: self)

        // Each watch is 4 hours; bells ring every 30 min (1-8 per watch).
        let totalHalfHours = (hour * 2 + (minute >= 30 ? 1 : 0)) % 8
        let bells = totalHalfHours == 0 ? 8 : totalHalfHours

        let watchName: String
        switch hour {
        case 0..<4:   watchName = "Middle Watch"
        case 4..<8:   watchName = "Morning Watch"
        case 8..<12:  watchName = "Forenoon Watch"
        case 12..<16: watchName = "Afternoon Watch"
        case 16..<20: watchName = "Dog Watch"
        default:      watchName = "First Watch"
        }

        let bellLabel = bells == 1 ? "1 Bell" : "\(bells) Bells"
        return "\(watchName) — \(bellLabel)"
    }
}
