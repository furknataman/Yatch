import Foundation
import SwiftData

// MARK: - Supporting Enums

enum EquipmentCategory: String, Codable, CaseIterable, Identifiable {
    case motor
    case electronics
    case safety
    case hull
    case comfort
    case navigation

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .motor:       return "Motor & Propulsion"
        case .electronics: return "Electronics"
        case .safety:      return "Safety Equipment"
        case .hull:        return "Hull & Structure"
        case .comfort:     return "Comfort & Living"
        case .navigation:  return "Navigation"
        }
    }

    var systemImage: String {
        switch self {
        case .motor:       return "engine.combustion"
        case .electronics: return "bolt.horizontal"
        case .safety:      return "lifepreserver"
        case .hull:        return "water.waves"
        case .comfort:     return "sofa"
        case .navigation:  return "location.north.line"
        }
    }
}

enum MaintenanceRuleType: String, Codable, CaseIterable, Identifiable {
    case dateBased
    case counterBased
    case both

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dateBased:    return "Date-Based"
        case .counterBased: return "Counter-Based (Hours)"
        case .both:         return "Date & Counter"
        }
    }
}

enum MaintenanceStatus: String, Codable {
    case overdue
    case dueSoon
    case ok

    var displayName: String {
        switch self {
        case .overdue:  return "Overdue"
        case .dueSoon:  return "Due Soon"
        case .ok:       return "OK"
        }
    }

    var systemImage: String {
        switch self {
        case .overdue:  return "exclamationmark.triangle.fill"
        case .dueSoon:  return "clock.badge.exclamationmark"
        case .ok:       return "checkmark.seal.fill"
        }
    }
}

// MARK: - Model

@Model
final class Equipment {

    // MARK: - Core Properties

    var name: String
    var manufacturer: String?
    var modelNumber: String?
    var serialNumber: String?

    /// Stored as the raw value of `EquipmentCategory`.
    var categoryRaw: String

    @Attribute(.externalStorage)
    var photoData: Data?

    var installDate: Date?

    /// Purchase price in the owner's local currency.
    var purchasePrice: Double?

    var notes: String?

    // MARK: - Maintenance Rule

    /// Stored as the raw value of `MaintenanceRuleType`.
    var maintenanceRuleTypeRaw: String

    /// For date-based rules: number of days between services.
    var maintenanceIntervalDays: Int?

    /// For counter-based rules: number of engine hours between services.
    var maintenanceIntervalHours: Double?

    /// Date of the last completed maintenance (denormalised for fast queries).
    var lastMaintenanceDate: Date?

    /// Engine hours recorded at the last maintenance.
    var lastMaintenanceHours: Double?

    /// A threshold in days: if maintenance is due within this window, status is `.dueSoon`.
    var dueSoonThresholdDays: Int

    var createdAt: Date
    var updatedAt: Date

    // MARK: - Relationships

    var boat: Boat?

    @Relationship(deleteRule: .cascade, inverse: \MaintenanceLog.equipment)
    var maintenanceLogs: [MaintenanceLog] = []

    // MARK: - Init

    init(
        name: String,
        category: EquipmentCategory,
        maintenanceRuleType: MaintenanceRuleType = .dateBased,
        manufacturer: String? = nil,
        modelNumber: String? = nil,
        serialNumber: String? = nil,
        photoData: Data? = nil,
        installDate: Date? = nil,
        purchasePrice: Double? = nil,
        notes: String? = nil,
        maintenanceIntervalDays: Int? = nil,
        maintenanceIntervalHours: Double? = nil,
        lastMaintenanceDate: Date? = nil,
        lastMaintenanceHours: Double? = nil,
        dueSoonThresholdDays: Int = 30
    ) {
        self.name = name
        self.categoryRaw = category.rawValue
        self.maintenanceRuleTypeRaw = maintenanceRuleType.rawValue
        self.manufacturer = manufacturer
        self.modelNumber = modelNumber
        self.serialNumber = serialNumber
        self.photoData = photoData
        self.installDate = installDate
        self.purchasePrice = purchasePrice
        self.notes = notes
        self.maintenanceIntervalDays = maintenanceIntervalDays
        self.maintenanceIntervalHours = maintenanceIntervalHours
        self.lastMaintenanceDate = lastMaintenanceDate
        self.lastMaintenanceHours = lastMaintenanceHours
        self.dueSoonThresholdDays = dueSoonThresholdDays

        let now = Date.now
        self.createdAt = now
        self.updatedAt = now
    }

    // MARK: - Computed Properties

    var category: EquipmentCategory {
        get { EquipmentCategory(rawValue: categoryRaw) ?? .motor }
        set { categoryRaw = newValue.rawValue }
    }

    var maintenanceRuleType: MaintenanceRuleType {
        get { MaintenanceRuleType(rawValue: maintenanceRuleTypeRaw) ?? .dateBased }
        set { maintenanceRuleTypeRaw = newValue.rawValue }
    }

    /// Calculates the current maintenance status based on the configured rule type.
    var maintenanceStatus: MaintenanceStatus {
        let calendar = Calendar.current
        let now = Date.now

        var dateStatus: MaintenanceStatus?
        var counterStatus: MaintenanceStatus?

        // --- Date-based evaluation ---
        if maintenanceRuleType == .dateBased || maintenanceRuleType == .both {
            if let intervalDays = maintenanceIntervalDays, let lastDate = lastMaintenanceDate {
                guard let dueDate = calendar.date(byAdding: .day, value: intervalDays, to: lastDate) else {
                    dateStatus = .ok
                    return dateStatus!
                }
                if now >= dueDate {
                    dateStatus = .overdue
                } else {
                    let daysUntilDue = calendar.dateComponents([.day], from: now, to: dueDate).day ?? 0
                    dateStatus = daysUntilDue <= dueSoonThresholdDays ? .dueSoon : .ok
                }
            } else {
                // No interval or no last-maintenance date recorded — treat as OK.
                dateStatus = .ok
            }
        }

        // --- Counter-based evaluation ---
        if maintenanceRuleType == .counterBased || maintenanceRuleType == .both {
            if let intervalHours = maintenanceIntervalHours,
               let lastHours = lastMaintenanceHours,
               let currentHours = boat?.totalEngineHours {
                let hoursSinceService = currentHours - lastHours
                if hoursSinceService >= intervalHours {
                    counterStatus = .overdue
                } else {
                    let remainingRatio = (intervalHours - hoursSinceService) / intervalHours
                    counterStatus = remainingRatio <= 0.1 ? .dueSoon : .ok
                }
            } else {
                counterStatus = .ok
            }
        }

        // --- Combine statuses (worst wins) ---
        let statuses = [dateStatus, counterStatus].compactMap { $0 }
        if statuses.contains(.overdue) { return .overdue }
        if statuses.contains(.dueSoon) { return .dueSoon }
        return .ok
    }

    /// Next date-based service due date, if applicable.
    var nextMaintenanceDueDate: Date? {
        guard let intervalDays = maintenanceIntervalDays,
              let lastDate = lastMaintenanceDate else { return nil }
        return Calendar.current.date(byAdding: .day, value: intervalDays, to: lastDate)
    }

    /// Remaining engine hours until the next counter-based service, if applicable.
    var remainingHoursUntilService: Double? {
        guard let intervalHours = maintenanceIntervalHours,
              let lastHours = lastMaintenanceHours,
              let currentHours = boat?.totalEngineHours else { return nil }
        return max(0, intervalHours - (currentHours - lastHours))
    }

    /// Total cost of all logged maintenance for this piece of equipment.
    var totalMaintenanceCost: Double {
        maintenanceLogs.compactMap(\.cost).reduce(0, +)
    }
}
