import Foundation
import CoreLocation
import Combine

/// Manages GPS tracking for active trips.
///
/// Usage:
/// ```swift
/// @StateObject private var location = LocationService()
/// location.startTracking()
/// ```
final class LocationService: NSObject, ObservableObject {

    // MARK: - Published State

    @Published var currentLocation: CLLocation?
    @Published var currentSpeed: CLLocationSpeed = 0          // m/s
    @Published var currentHeading: CLLocationDirection = 0     // degrees
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isTracking: Bool = false

    /// Speed converted to knots for maritime display.
    var currentSpeedKnots: Double {
        max(0, currentSpeed * 1.94384)
    }

    // MARK: - Private

    private let locationManager = CLLocationManager()

    /// Minimum horizontal accuracy (metres) to accept a fix. Filters out junk readings.
    private let minimumAccuracy: CLLocationAccuracy = 50

    /// Accumulated waypoints during the current tracking session.
    private(set) var sessionWaypoints: [CLLocation] = []

    // MARK: - Lifecycle

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = 10                       // metres
        locationManager.activityType = .otherNavigation           // marine
        locationManager.allowsBackgroundLocationUpdates = false    // flip on for active trip
        locationManager.pausesLocationUpdatesAutomatically = false
        authorizationStatus = locationManager.authorizationStatus
    }

    // MARK: - Public API

    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    func startTracking() {
        guard !isTracking else { return }

        if authorizationStatus == .notDetermined {
            requestPermission()
        }

        sessionWaypoints.removeAll()
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
        isTracking = true
    }

    func stopTracking() {
        locationManager.stopUpdatingLocation()
        locationManager.stopUpdatingHeading()
        isTracking = false
    }

    /// Enables background location updates — call this when starting an active trip.
    func enableBackgroundUpdates() {
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.showsBackgroundLocationIndicator = true
    }

    /// Disables background location updates.
    func disableBackgroundUpdates() {
        locationManager.allowsBackgroundLocationUpdates = false
        locationManager.showsBackgroundLocationIndicator = false
    }

    /// Total distance of the current tracking session in nautical miles.
    var sessionDistanceNauticalMiles: Double {
        guard sessionWaypoints.count > 1 else { return 0 }
        var total: CLLocationDistance = 0
        for i in 1..<sessionWaypoints.count {
            total += sessionWaypoints[i].distance(from: sessionWaypoints[i - 1])
        }
        return total / 1852.0  // metres to nautical miles
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }

        // Discard low-quality fixes.
        guard latest.horizontalAccuracy <= minimumAccuracy,
              latest.horizontalAccuracy >= 0 else { return }

        currentLocation = latest
        currentSpeed = latest.speed

        sessionWaypoints.append(latest)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        currentHeading = newHeading.trueHeading
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // In production you would surface this through an alert or log service.
        #if DEBUG
        print("[LocationService] Error: \(error.localizedDescription)")
        #endif
    }
}
