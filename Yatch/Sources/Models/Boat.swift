import Foundation
import SwiftData

@Model
final class Boat {

    // MARK: - Core Properties

    var name: String
    var model: String
    var year: Int

    @Attribute(.externalStorage)
    var photoData: Data?

    /// Hex string extracted from the hero photo, used for accent theming.
    var dominantColor: String?

    var registrationNumber: String?
    var hullIdentificationNumber: String?

    /// Length overall in feet.
    var lengthFeet: Double?

    /// Beam (width) in feet.
    var beamFeet: Double?

    /// Draft in feet.
    var draftFeet: Double?

    /// Displacement in pounds.
    var displacementLbs: Double?

    var fuelCapacityGallons: Double?
    var waterCapacityGallons: Double?

    /// Home port or marina name.
    var homePort: String?

    var notes: String?

    var createdAt: Date
    var updatedAt: Date

    // MARK: - Relationships

    @Relationship(deleteRule: .cascade, inverse: \Equipment.boat)
    var equipment: [Equipment] = []

    @Relationship(deleteRule: .cascade, inverse: \Trip.boat)
    var trips: [Trip] = []

    @Relationship(deleteRule: .cascade, inverse: \Document.boat)
    var documents: [Document] = []

    // MARK: - Init

    init(
        name: String,
        model: String,
        year: Int,
        photoData: Data? = nil,
        dominantColor: String? = nil,
        registrationNumber: String? = nil,
        hullIdentificationNumber: String? = nil,
        lengthFeet: Double? = nil,
        beamFeet: Double? = nil,
        draftFeet: Double? = nil,
        displacementLbs: Double? = nil,
        fuelCapacityGallons: Double? = nil,
        waterCapacityGallons: Double? = nil,
        homePort: String? = nil,
        notes: String? = nil
    ) {
        self.name = name
        self.model = model
        self.year = year
        self.photoData = photoData
        self.dominantColor = dominantColor
        self.registrationNumber = registrationNumber
        self.hullIdentificationNumber = hullIdentificationNumber
        self.lengthFeet = lengthFeet
        self.beamFeet = beamFeet
        self.draftFeet = draftFeet
        self.displacementLbs = displacementLbs
        self.fuelCapacityGallons = fuelCapacityGallons
        self.waterCapacityGallons = waterCapacityGallons
        self.homePort = homePort
        self.notes = notes

        let now = Date.now
        self.createdAt = now
        self.updatedAt = now
    }

    // MARK: - Computed Helpers

    /// Total logged engine hours across all trips.
    var totalEngineHours: Double {
        trips.compactMap(\.motorHours).reduce(0, +)
    }

    /// Total nautical miles across all completed trips.
    var totalNauticalMiles: Double {
        trips.compactMap(\.distanceNauticalMiles).reduce(0, +)
    }

    /// Number of equipment items that are overdue for maintenance.
    var overdueEquipmentCount: Int {
        equipment.filter { $0.maintenanceStatus == .overdue }.count
    }
}
