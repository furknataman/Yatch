import Foundation
import SwiftData

@Model
final class MaintenanceLog {

    // MARK: - Properties

    var completedAt: Date

    /// Free-form description of the work performed.
    var notes: String?

    @Attribute(.externalStorage)
    var photoData: Data?

    /// Engine hours at the time this maintenance was carried out.
    var hoursAtMaintenance: Double?

    /// Cost of parts and labour for this maintenance event.
    var cost: Double?

    /// Name / company of the person or shop that performed the work.
    var performedBy: String?

    var createdAt: Date

    // MARK: - Relationships

    var equipment: Equipment?

    // MARK: - Init

    init(
        completedAt: Date = .now,
        notes: String? = nil,
        photoData: Data? = nil,
        hoursAtMaintenance: Double? = nil,
        cost: Double? = nil,
        performedBy: String? = nil
    ) {
        self.completedAt = completedAt
        self.notes = notes
        self.photoData = photoData
        self.hoursAtMaintenance = hoursAtMaintenance
        self.cost = cost
        self.performedBy = performedBy
        self.createdAt = Date.now
    }
}
