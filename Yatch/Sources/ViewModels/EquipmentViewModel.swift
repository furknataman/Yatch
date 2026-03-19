import Foundation
import SwiftData

// MARK: - EquipmentViewModel

@Observable
final class EquipmentViewModel {

    // MARK: - Equipment List State

    var equipment: [Equipment] = []
    var selectedCategory: EquipmentCategory?
    var searchText: String = ""
    var showingAddSheet: Bool = false

    // MARK: - New Equipment Form Fields

    var newName: String = ""
    var newCategory: EquipmentCategory = .motor
    var newBrand: String = ""
    var newModelName: String = ""
    var newSerialNumber: String = ""
    var newPhotoData: Data?
    var newMaintenanceRuleType: MaintenanceRuleType = .dateBased
    var newMaintenanceIntervalMonths: Int = 12
    var newMaintenanceIntervalHours: Int = 100

    // MARK: - Validation

    /// The form requires at minimum an equipment name.
    var isFormValid: Bool {
        !newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Computed – Filtered & Grouped

    /// Equipment filtered by the selected category and search text.
    var filteredEquipment: [Equipment] {
        var result = equipment

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter { item in
                item.name.lowercased().contains(query)
                || (item.brand?.lowercased().contains(query) ?? false)
                || (item.modelName?.lowercased().contains(query) ?? false)
                || (item.serialNumber?.lowercased().contains(query) ?? false)
            }
        }

        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Equipment grouped by category, preserving category sort order.
    var equipmentByCategory: [EquipmentCategory: [Equipment]] {
        Dictionary(grouping: filteredEquipment, by: \.category)
    }

    /// Categories that have at least one item, in their natural order.
    var activeCategories: [EquipmentCategory] {
        EquipmentCategory.allCases.filter { category in
            equipmentByCategory[category] != nil
        }
    }

    /// Summary counts per maintenance status for the current filter set.
    var statusSummary: (ok: Int, dueSoon: Int, overdue: Int) {
        let items = filteredEquipment
        let ok = items.filter { $0.maintenanceStatus == .ok }.count
        let dueSoon = items.filter { $0.maintenanceStatus == .dueSoon }.count
        let overdue = items.filter { $0.maintenanceStatus == .overdue }.count
        return (ok, dueSoon, overdue)
    }

    // MARK: - Data Loading

    /// Loads equipment from the boat relationship. Call when the view appears
    /// or when the boat changes.
    func loadEquipment(from boat: Boat) {
        equipment = boat.equipment
    }

    // MARK: - CRUD

    /// Creates a new `Equipment` record from the form fields, attaches it to
    /// the boat, inserts it into the context, and resets the form.
    func addEquipment(to boat: Boat, in context: ModelContext) {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let item = Equipment(
            name: trimmedName,
            category: newCategory,
            brand: newBrand.isEmpty ? nil : newBrand.trimmingCharacters(in: .whitespacesAndNewlines),
            modelName: newModelName.isEmpty ? nil : newModelName.trimmingCharacters(in: .whitespacesAndNewlines),
            serialNumber: newSerialNumber.isEmpty ? nil : newSerialNumber.trimmingCharacters(in: .whitespacesAndNewlines),
            photoData: newPhotoData,
            maintenanceRuleType: newMaintenanceRuleType,
            maintenanceIntervalMonths: newMaintenanceIntervalMonths,
            maintenanceIntervalHours: newMaintenanceIntervalHours
        )

        item.boat = boat
        context.insert(item)

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save new equipment: \(error)")
        }

        // Refresh local list from the relationship.
        equipment = boat.equipment

        resetForm()
        showingAddSheet = false
    }

    /// Deletes the given equipment item and removes it from the local list.
    func deleteEquipment(_ item: Equipment, in context: ModelContext) {
        context.delete(item)

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to delete equipment: \(error)")
        }

        equipment.removeAll { $0.id == item.id }
    }

    /// Resets all form fields to their default values.
    func resetForm() {
        newName = ""
        newCategory = .motor
        newBrand = ""
        newModelName = ""
        newSerialNumber = ""
        newPhotoData = nil
        newMaintenanceRuleType = .dateBased
        newMaintenanceIntervalMonths = 12
        newMaintenanceIntervalHours = 100
    }
}
