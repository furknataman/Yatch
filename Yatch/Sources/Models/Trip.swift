import Foundation
import SwiftData

@Model
final class Trip {

    // MARK: - Core Properties

    var startDate: Date
    var endDate: Date?

    /// Human-readable departure location name.
    var startLocationName: String?

    /// Human-readable arrival location name.
    var endLocationName: String?

    /// Total distance covered in nautical miles.
    var distanceNauticalMiles: Double?

    /// Fuel consumed in gallons.
    var fuelUsedGallons: Double?

    /// Engine running hours accumulated during this trip.
    var motorHours: Double?

    /// Free-form captain's log entry (supports dictation via SpeechService).
    var captainNotes: String?

    /// Average speed over the trip in knots.
    var averageSpeedKnots: Double?

    /// Maximum speed recorded during the trip in knots.
    var maxSpeedKnots: Double?

    var createdAt: Date

    // MARK: - Relationships

    var boat: Boat?

    @Relationship(deleteRule: .cascade, inverse: \TripWaypoint.trip)
    var waypoints: [TripWaypoint] = []

    // MARK: - Init

    init(
        startDate: Date = .now,
        endDate: Date? = nil,
        startLocationName: String? = nil,
        endLocationName: String? = nil,
        distanceNauticalMiles: Double? = nil,
        fuelUsedGallons: Double? = nil,
        motorHours: Double? = nil,
        captainNotes: String? = nil,
        averageSpeedKnots: Double? = nil,
        maxSpeedKnots: Double? = nil
    ) {
        self.startDate = startDate
        self.endDate = endDate
        self.startLocationName = startLocationName
        self.endLocationName = endLocationName
        self.distanceNauticalMiles = distanceNauticalMiles
        self.fuelUsedGallons = fuelUsedGallons
        self.motorHours = motorHours
        self.captainNotes = captainNotes
        self.averageSpeedKnots = averageSpeedKnots
        self.maxSpeedKnots = maxSpeedKnots
        self.createdAt = Date.now
    }

    // MARK: - Computed Properties

    /// Whether this trip is still in progress (no end date recorded yet).
    var isActive: Bool {
        endDate == nil
    }

    /// Duration of the trip. For active trips this returns the elapsed time so far.
    var duration: TimeInterval {
        let end = endDate ?? Date.now
        return end.timeIntervalSince(startDate)
    }

    /// Duration formatted as a human-readable string (e.g. "3h 42m").
    var formattedDuration: String {
        let totalSeconds = Int(duration)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    /// Fuel efficiency in nautical miles per gallon, if both values are available.
    var fuelEfficiency: Double? {
        guard let distance = distanceNauticalMiles,
              let fuel = fuelUsedGallons,
              fuel > 0 else { return nil }
        return distance / fuel
    }

    /// Sorted waypoints by timestamp for route display.
    var sortedWaypoints: [TripWaypoint] {
        waypoints.sorted { $0.timestamp < $1.timestamp }
    }
}
