import Foundation
import SwiftData

// MARK: - Document Type

enum DocumentType: String, Codable, CaseIterable, Identifiable {
    case salesPackage
    case insurance
    case annualCost
    case maintenanceReport

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .salesPackage:       return "Sales Package"
        case .insurance:          return "Insurance Report"
        case .annualCost:         return "Annual Cost Report"
        case .maintenanceReport:  return "Maintenance Report"
        }
    }

    var systemImage: String {
        switch self {
        case .salesPackage:       return "doc.richtext"
        case .insurance:          return "shield.checkered"
        case .annualCost:         return "chart.bar.doc.horizontal"
        case .maintenanceReport:  return "wrench.and.screwdriver"
        }
    }
}

// MARK: - Model

@Model
final class Document {

    // MARK: - Properties

    var title: String

    /// Stored as the raw value of `DocumentType`.
    var typeRaw: String

    @Attribute(.externalStorage)
    var pdfData: Data?

    var generatedAt: Date

    /// Optional summary or description shown in the document list.
    var summary: String?

    var createdAt: Date

    // MARK: - Relationships

    var boat: Boat?

    // MARK: - Init

    init(
        title: String,
        type: DocumentType,
        pdfData: Data? = nil,
        generatedAt: Date = .now,
        summary: String? = nil
    ) {
        self.title = title
        self.typeRaw = type.rawValue
        self.pdfData = pdfData
        self.generatedAt = generatedAt
        self.summary = summary
        self.createdAt = Date.now
    }

    // MARK: - Computed Properties

    var type: DocumentType {
        get { DocumentType(rawValue: typeRaw) ?? .maintenanceReport }
        set { typeRaw = newValue.rawValue }
    }

    /// Estimated file size description for display purposes.
    var fileSizeDescription: String {
        guard let data = pdfData else { return "—" }
        let bytes = data.count
        if bytes < 1024 {
            return "\(bytes) B"
        } else if bytes < 1_048_576 {
            return String(format: "%.1f KB", Double(bytes) / 1024)
        } else {
            return String(format: "%.1f MB", Double(bytes) / 1_048_576)
        }
    }
}
