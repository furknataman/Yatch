import Foundation
import SwiftData

// MARK: - LogbookViewModel

@Observable
final class LogbookViewModel {

    // MARK: - Active Trip State

    var activeTrip: Trip?
    var isTracking: Bool = false
    var elapsedTime: TimeInterval = 0
    var currentSpeed: Double = 0
    var currentHeading: Double = 0
    var totalDistance: Double = 0
    var motorHoursStart: Double = 0
    var captainNotes: String = ""
    var waypoints: [TripWaypoint] = []

    // MARK: - Private Tracking

    private var timer: Timer?
    private var startTime: Date?

    // MARK: - Computed – Formatted Elapsed Time

    /// Returns the elapsed tracking time as HH:MM:SS.
    var formattedElapsedTime: String {
        let totalSeconds = Int(elapsedTime)
        let hours   = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    /// Completed trips for the given boat, sorted newest-first.
    func pastTrips(for boat: Boat) -> [Trip] {
        boat.trips
            .filter { $0.endDate != nil }
            .sorted { ($0.startDate) > ($1.startDate) }
    }

    /// The motor hours accumulated during the current trip so far.
    var estimatedMotorHoursThisTrip: Double {
        elapsedTime / 3600.0
    }

    // MARK: - Trip Lifecycle

    /// Starts a new trip, attaches it to the boat, and begins the elapsed-time
    /// timer.
    func startTrip(for boat: Boat, motorHours: Double, in context: ModelContext) {
        let now = Date()
        motorHoursStart = motorHours

        let trip = Trip(
            startDate: now,
            motorHoursStart: motorHours
        )
        trip.boat = boat
        context.insert(trip)

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save new trip: \(error)")
        }

        activeTrip = trip
        isTracking = true
        startTime = now
        elapsedTime = 0
        totalDistance = 0
        waypoints = []

        startTimer()
    }

    /// Ends the active trip, saves aggregated data, and stops the timer.
    func endTrip(in context: ModelContext) {
        guard let trip = activeTrip else { return }

        let now = Date()
        trip.endDate = now
        trip.captainNotes = captainNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? nil
            : captainNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        trip.distanceNauticalMiles = totalDistance
        trip.motorHours = estimatedMotorHoursThisTrip

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save completed trip: \(error)")
        }

        stopTimer()
        isTracking = false
        activeTrip = nil
        captainNotes = ""
    }

    // MARK: - Waypoints

    /// Records a waypoint at the given coordinates with optional speed/heading.
    func addWaypoint(
        latitude: Double,
        longitude: Double,
        speed: Double?,
        heading: Double?,
        in context: ModelContext
    ) {
        guard let trip = activeTrip else { return }

        let waypoint = TripWaypoint(
            timestamp: Date(),
            latitude: latitude,
            longitude: longitude,
            speed: speed,
            heading: heading
        )
        waypoint.trip = trip
        context.insert(waypoint)

        // Update cumulative distance using Haversine if we have a previous waypoint.
        if let previous = waypoints.last {
            let delta = haversineDistanceNM(
                lat1: previous.latitude, lon1: previous.longitude,
                lat2: latitude, lon2: longitude
            )
            totalDistance += delta
        }

        waypoints.append(waypoint)

        // Update current readings.
        if let speed { currentSpeed = speed }
        if let heading { currentHeading = heading }

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save waypoint: \(error)")
        }
    }

    // MARK: - Resume Support

    /// Resumes tracking for an existing in-progress trip (e.g., after app relaunch).
    func resumeTrip(_ trip: Trip) {
        activeTrip = trip
        isTracking = true
        startTime = trip.startDate
        motorHoursStart = trip.motorHoursStart ?? 0
        elapsedTime = Date().timeIntervalSince(trip.startDate)

        // Reload persisted waypoints.
        waypoints = trip.waypoints.sorted { $0.timestamp < $1.timestamp }

        // Recompute total distance from waypoints.
        totalDistance = computeTotalDistance(from: waypoints)

        startTimer()
    }

    // MARK: - Timer

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self, let start = self.startTime else { return }
            self.elapsedTime = Date().timeIntervalSince(start)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Haversine Distance

    /// Computes the great-circle distance in nautical miles between two
    /// coordinate pairs using the Haversine formula.
    private func haversineDistanceNM(
        lat1: Double, lon1: Double,
        lat2: Double, lon2: Double
    ) -> Double {
        let earthRadiusNM: Double = 3440.065 // Earth radius in nautical miles

        let dLat = (lat2 - lat1) * .pi / 180.0
        let dLon = (lon2 - lon1) * .pi / 180.0

        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1 * .pi / 180.0) * cos(lat2 * .pi / 180.0)
            * sin(dLon / 2) * sin(dLon / 2)

        let c = 2 * atan2(sqrt(a), sqrt(1 - a))

        return earthRadiusNM * c
    }

    /// Recomputes total distance from an ordered array of waypoints.
    private func computeTotalDistance(from waypoints: [TripWaypoint]) -> Double {
        guard waypoints.count >= 2 else { return 0 }

        var distance: Double = 0
        for i in 1..<waypoints.count {
            let prev = waypoints[i - 1]
            let curr = waypoints[i]
            distance += haversineDistanceNM(
                lat1: prev.latitude, lon1: prev.longitude,
                lat2: curr.latitude, lon2: curr.longitude
            )
        }
        return distance
    }

    deinit {
        timer?.invalidate()
    }
}
