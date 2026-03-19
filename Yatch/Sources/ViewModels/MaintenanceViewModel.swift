import Foundation
import SwiftData

// MARK: - MaintenanceViewModel

@Observable
final class MaintenanceViewModel {

    // MARK: - State

    var selectedEquipment: Equipment?
    var logNotes: String = ""
    var logPhotoData: Data?
    var hoursAtMaintenance: Double = 0
    var showingCompleteSheet: Bool = false

    // MARK: - Validation

    /// At least the equipment selection is required. Notes are optional but
    /// encouraged; this property allows the UI to warn if notes are empty.
    var canComplete: Bool {
        selectedEquipment != nil
    }

    // MARK: - Actions

    /// Records a maintenance completion for the given equipment:
    /// 1. Creates a `MaintenanceLog` entry.
    /// 2. Updates the equipment's `lastMaintenanceDate` and optionally `engineHoursAtLastMaintenance`.
    /// 3. Persists the changes.
    func completeMaintenance(for equipment: Equipment, in context: ModelContext) {
        let now = Date()

        let log = MaintenanceLog(
            date: now,
            notes: logNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? nil
                : logNotes.trimmingCharacters(in: .whitespacesAndNewlines),
            photoData: logPhotoData,
            hoursAtMaintenance: hoursAtMaintenance > 0 ? hoursAtMaintenance : nil
        )
        log.equipment = equipment

        context.insert(log)

        // Update the equipment record so the computed maintenanceStatus recalculates.
        equipment.lastMaintenanceDate = now
        if hoursAtMaintenance > 0 {
            equipment.engineHoursAtLastMaintenance = hoursAtMaintenance
        }
        equipment.updatedAt = now

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save maintenance log: \(error)")
        }

        resetForm()
    }

    /// Returns the maintenance history for a piece of equipment, sorted with
    /// the most recent entry first.
    func maintenanceHistory(for equipment: Equipment) -> [MaintenanceLog] {
        equipment.maintenanceLogs
            .sorted { $0.date > $1.date }
    }

    /// The number of past maintenance events for the selected equipment.
    var historyCount: Int {
        guard let selectedEquipment else { return 0 }
        return selectedEquipment.maintenanceLogs.count
    }

    /// Formatted date of the last maintenance event, or a placeholder.
    var lastMaintenanceDateDescription: String {
        guard let selectedEquipment,
              let lastDate = selectedEquipment.lastMaintenanceDate else {
            return "No maintenance recorded"
        }
        return lastDate.formatted(date: .abbreviated, time: .omitted)
    }

    /// How many days since the last maintenance, if available.
    var daysSinceLastMaintenance: Int? {
        guard let selectedEquipment,
              let lastDate = selectedEquipment.lastMaintenanceDate else {
            return nil
        }
        return Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day
    }

    // MARK: - Form Management

    /// Prepares the sheet for a specific equipment item.
    func beginMaintenance(for equipment: Equipment) {
        selectedEquipment = equipment
        showingCompleteSheet = true
    }

    /// Resets form fields after a successful log or dismissal.
    func resetForm() {
        logNotes = ""
        logPhotoData = nil
        hoursAtMaintenance = 0
        showingCompleteSheet = false
    }
}
