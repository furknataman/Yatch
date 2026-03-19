import Foundation
import SwiftData

// MARK: - ReportViewModel

@Observable
final class ReportViewModel {

    // MARK: - Report Types

    enum ReportType: String, CaseIterable, Identifiable {
        case salesPackage       = "Sales Package"
        case insurance          = "Insurance Report"
        case annualCost         = "Annual Cost Analysis"
        case maintenanceHistory = "Maintenance History"

        var id: String { rawValue }

        /// SF Symbol name for each report type.
        var iconName: String {
            switch self {
            case .salesPackage:       return "tag.fill"
            case .insurance:          return "shield.checkered"
            case .annualCost:         return "chart.bar.fill"
            case .maintenanceHistory: return "wrench.and.screwdriver.fill"
            }
        }

        /// Short description shown in the report picker UI.
        var subtitle: String {
            switch self {
            case .salesPackage:
                return "Comprehensive vessel overview for prospective buyers"
            case .insurance:
                return "Maintenance records and vessel condition summary"
            case .annualCost:
                return "Yearly breakdown of maintenance and operating costs"
            case .maintenanceHistory:
                return "Complete service history for all equipment"
            }
        }
    }

    // MARK: - State

    var selectedReportType: ReportType?
    var isGenerating: Bool = false
    var generatedPDFData: Data?
    var error: String?

    // MARK: - Computed

    /// True when a PDF has been successfully generated and is ready to share.
    var hasGeneratedReport: Bool {
        generatedPDFData != nil
    }

    /// A suggested file name for the exported PDF.
    var suggestedFileName: String {
        guard let reportType = selectedReportType else { return "HELM_Report.pdf" }
        let sanitized = reportType.rawValue
            .replacingOccurrences(of: " ", with: "_")
        let dateStamp = Date().formatted(.dateTime.year().month().day())
            .replacingOccurrences(of: "/", with: "-")
        return "HELM_\(sanitized)_\(dateStamp).pdf"
    }

    // MARK: - Report Generation

    /// Generates a PDF report of the specified type for the given boat.
    ///
    /// - Parameters:
    ///   - type: The kind of report to generate.
    ///   - boat: The boat whose data populates the report.
    ///   - pdfService: The service responsible for rendering PDF documents.
    @MainActor
    func generateReport(type: ReportType, boat: Boat, pdfService: PDFService) async {
        selectedReportType = type
        isGenerating = true
        generatedPDFData = nil
        error = nil

        do {
            let data: Data

            switch type {
            case .salesPackage:
                data = try await pdfService.generateSalesPackage(for: boat)

            case .insurance:
                data = try await pdfService.generateInsuranceReport(for: boat)

            case .annualCost:
                data = try await pdfService.generateAnnualCostAnalysis(for: boat)

            case .maintenanceHistory:
                data = try await pdfService.generateMaintenanceHistory(for: boat)
            }

            generatedPDFData = data
        } catch {
            self.error = error.localizedDescription
        }

        isGenerating = false
    }

    // MARK: - Reset

    /// Clears the current report state so a new report can be generated.
    func reset() {
        selectedReportType = nil
        isGenerating = false
        generatedPDFData = nil
        error = nil
    }
}

// MARK: - PDFService Protocol

/// Protocol that the ReportViewModel depends on for PDF generation.
/// Implement this in the Services layer with actual PDF rendering logic
/// (e.g., using UIGraphicsPDFRenderer or a third-party library).
protocol PDFService {
    func generateSalesPackage(for boat: Boat) async throws -> Data
    func generateInsuranceReport(for boat: Boat) async throws -> Data
    func generateAnnualCostAnalysis(for boat: Boat) async throws -> Data
    func generateMaintenanceHistory(for boat: Boat) async throws -> Data
}
