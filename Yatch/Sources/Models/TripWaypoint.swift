import Foundation
import SwiftData
import CoreLocation

@Model
final class TripWaypoint {

    // MARK: - Properties

    var latitude: Double
    var longitude: Double
    var timestamp: Date

    /// Speed at this point in knots.
    var speedKnots: Double?

    /// Heading in degrees (0–360, true north).
    var headingDegrees: Double?

    /// Horizontal accuracy in metres (useful for filtering low-quality fixes).
    var horizontalAccuracy: Double?

    // MARK: - Relationships

    var trip: Trip?

    // MARK: - Init

    init(
        latitude: Double,
        longitude: Double,
        timestamp: Date = .now,
        speedKnots: Double? = nil,
        headingDegrees: Double? = nil,
        horizontalAccuracy: Double? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.timestamp = timestamp
        self.speedKnots = speedKnots
        self.headingDegrees = headingDegrees
        self.horizontalAccuracy = horizontalAccuracy
    }

    // MARK: - Computed Properties

    /// Convenience accessor that returns a `CLLocationCoordinate2D`.
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Convenience accessor that returns a `CLLocation` for distance calculations.
    var clLocation: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
