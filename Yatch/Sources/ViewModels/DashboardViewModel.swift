import Foundation
import SwiftData

// MARK: - DashboardViewModel

@Observable
final class DashboardViewModel {

    // MARK: - State

    var boat: Boat?

    // MARK: - Computed – Greeting

    /// Returns a time-of-day greeting for the captain.
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good Morning, Captain"
        case 12..<17:
            return "Good Afternoon, Captain"
        case 17..<22:
            return "Good Evening, Captain"
        default:
            return "Good Evening, Captain"
        }
    }

    // MARK: - Computed – Health Metrics

    /// Percentage of all equipment items that are NOT overdue (0–100).
    var overallHealthPercent: Double {
        guard let boat, !boat.equipment.isEmpty else { return 100.0 }
        let total = Double(boat.equipment.count)
        let healthy = Double(boat.equipment.filter { $0.maintenanceStatus != .overdue }.count)
        return (healthy / total) * 100.0
    }

    /// Health percentage for motor-category equipment only.
    var motorHealthPercent: Double {
        healthPercent(for: .motor)
    }

    /// Health percentage for hull-category equipment only.
    var hullHealthPercent: Double {
        healthPercent(for: .hull)
    }

    // MARK: - Computed – Tasks & Counts

    /// Equipment items that are overdue for maintenance, sorted by name.
    var urgentTasks: [Equipment] {
        guard let boat else { return [] }
        return boat.equipment
            .filter { $0.maintenanceStatus == .overdue }
            .sorted { $0.name < $1.name }
    }

    /// The currently active (in-progress) trip, if any.
    /// An active trip is one whose `endDate` is nil.
    var activeTrip: Trip? {
        guard let boat else { return nil }
        return boat.trips.first { $0.endDate == nil }
    }

    /// Total number of registered equipment items.
    var totalEquipmentCount: Int {
        boat?.equipment.count ?? 0
    }

    /// Number of overdue equipment items.
    var overdueCount: Int {
        boat?.overdueEquipmentCount ?? 0
    }

    /// Number of items due soon (warning state).
    var dueSoonCount: Int {
        guard let boat else { return 0 }
        return boat.equipment.filter { $0.maintenanceStatus == .dueSoon }.count
    }

    /// Total engine hours across all trips.
    var totalEngineHours: Double {
        boat?.totalEngineHours ?? 0
    }

    /// Total nautical miles across all completed trips.
    var totalNauticalMiles: Double {
        boat?.totalNauticalMiles ?? 0
    }

    // MARK: - Public API

    /// Refreshes the dashboard by pointing at the given boat.
    /// SwiftData's observation will automatically reflect relationship changes,
    /// but this method provides an explicit refresh point for pull-to-refresh
    /// or navigation entry.
    func refresh(boat: Boat) {
        self.boat = boat
    }

    // MARK: - Private Helpers

    /// Computes the health percentage for equipment in a specific category.
    private func healthPercent(for category: EquipmentCategory) -> Double {
        guard let boat else { return 100.0 }
        let items = boat.equipment.filter { $0.category == category }
        guard !items.isEmpty else { return 100.0 }
        let healthy = Double(items.filter { $0.maintenanceStatus != .overdue }.count)
        return (healthy / Double(items.count)) * 100.0
    }
}
