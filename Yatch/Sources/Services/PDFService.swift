import UIKit
import SwiftData

/// Generates professionally branded PDF reports for HELM.
///
/// All methods return raw PDF `Data` that can be saved to a `Document` model
/// or shared via `UIActivityViewController`.
final class PDFService {

    // MARK: - Layout Constants

    private enum Layout {
        static let pageWidth: CGFloat  = 612   // US Letter
        static let pageHeight: CGFloat = 792
        static let margin: CGFloat     = 50
        static let contentWidth: CGFloat = pageWidth - margin * 2

        static let brandColor  = UIColor(red: 0.05, green: 0.20, blue: 0.35, alpha: 1)  // Deep navy
        static let accentColor = UIColor(red: 0.85, green: 0.65, blue: 0.30, alpha: 1)  // Gold
    }

    // MARK: - Fonts

    private enum Fonts {
        static let title      = UIFont.systemFont(ofSize: 28, weight: .bold)
        static let subtitle   = UIFont.systemFont(ofSize: 18, weight: .semibold)
        static let heading    = UIFont.systemFont(ofSize: 14, weight: .bold)
        static let body       = UIFont.systemFont(ofSize: 11, weight: .regular)
        static let caption    = UIFont.systemFont(ofSize: 9, weight: .light)
        static let stamp      = UIFont.systemFont(ofSize: 10, weight: .medium)
    }

    // MARK: - Public Methods

    /// Generates a comprehensive sales package PDF for a boat.
    func salesPackage(boat: Boat) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)
        return renderer.pdfData { context in
            // Page 1 — Cover
            context.beginPage()
            var y = drawHeader(in: context, title: "Sales Package", boatName: boat.name)
            y = drawCertifiedStamp(in: context, y: y)
            y = drawBoatOverview(in: context, boat: boat, y: y)

            // Page 2 — Equipment Inventory
            context.beginPage()
            y = drawSectionHeader(in: context, title: "Equipment Inventory", y: Layout.margin + 20)
            y = drawEquipmentTable(in: context, equipment: boat.equipment, y: y)

            // Page 3 — Maintenance History
            context.beginPage()
            y = drawSectionHeader(in: context, title: "Maintenance History", y: Layout.margin + 20)
            y = drawMaintenanceSummary(in: context, equipment: boat.equipment, y: y)

            // Page 4 — Trip Summary
            context.beginPage()
            y = drawSectionHeader(in: context, title: "Trip Log Summary", y: Layout.margin + 20)
            y = drawTripSummary(in: context, trips: boat.trips, y: y)

            drawFooter(in: context)
        }
    }

    /// Generates an insurance report PDF.
    func insuranceReport(boat: Boat) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)
        return renderer.pdfData { context in
            context.beginPage()
            var y = drawHeader(in: context, title: "Insurance Report", boatName: boat.name)
            y = drawCertifiedStamp(in: context, y: y)
            y = drawBoatOverview(in: context, boat: boat, y: y)

            y = drawSectionHeader(in: context, title: "Equipment Valuation", y: y + 20)
            let totalValue = boat.equipment.compactMap(\.purchasePrice).reduce(0, +)
            y = drawKeyValue(in: context, key: "Total Equipment Value",
                             value: formatCurrency(totalValue), y: y)

            for item in boat.equipment {
                if y > Layout.pageHeight - 100 {
                    context.beginPage()
                    y = Layout.margin + 20
                }
                let price = item.purchasePrice.map { formatCurrency($0) } ?? "N/A"
                y = drawKeyValue(in: context, key: item.name, value: price, y: y)
            }

            y = drawSectionHeader(in: context, title: "Maintenance Compliance", y: y + 20)
            let overdue = boat.equipment.filter { $0.maintenanceStatus == .overdue }.count
            let dueSoon = boat.equipment.filter { $0.maintenanceStatus == .dueSoon }.count
            let ok = boat.equipment.filter { $0.maintenanceStatus == .ok }.count
            y = drawKeyValue(in: context, key: "Overdue", value: "\(overdue)", y: y)
            y = drawKeyValue(in: context, key: "Due Soon", value: "\(dueSoon)", y: y)
            y = drawKeyValue(in: context, key: "Up to Date", value: "\(ok)", y: y)

            drawFooter(in: context)
        }
    }

    /// Generates an annual cost report PDF.
    func annualCostReport(boat: Boat) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)
        return renderer.pdfData { context in
            context.beginPage()
            var y = drawHeader(in: context, title: "Annual Cost Report", boatName: boat.name)
            y = drawCertifiedStamp(in: context, y: y)

            let calendar = Calendar.current
            let currentYear = calendar.component(.year, from: Date.now)

            y = drawSectionHeader(in: context, title: "Maintenance Costs — \(currentYear)", y: y + 10)

            var totalCost: Double = 0
            for item in boat.equipment {
                let yearLogs = item.maintenanceLogs.filter {
                    calendar.component(.year, from: $0.completedAt) == currentYear
                }
                let cost = yearLogs.compactMap(\.cost).reduce(0, +)
                guard cost > 0 else { continue }
                totalCost += cost

                if y > Layout.pageHeight - 100 {
                    context.beginPage()
                    y = Layout.margin + 20
                }
                y = drawKeyValue(in: context, key: item.name, value: formatCurrency(cost), y: y)
            }

            y += 10
            y = drawKeyValue(in: context, key: "Total Maintenance Cost",
                             value: formatCurrency(totalCost), y: y, bold: true)

            y = drawSectionHeader(in: context, title: "Usage Statistics — \(currentYear)", y: y + 20)
            let yearTrips = boat.trips.filter {
                calendar.component(.year, from: $0.startDate) == currentYear
            }
            let totalMiles = yearTrips.compactMap(\.distanceNauticalMiles).reduce(0, +)
            let totalFuel = yearTrips.compactMap(\.fuelUsedGallons).reduce(0, +)
            let totalHours = yearTrips.compactMap(\.motorHours).reduce(0, +)

            y = drawKeyValue(in: context, key: "Trips", value: "\(yearTrips.count)", y: y)
            y = drawKeyValue(in: context, key: "Nautical Miles", value: String(format: "%.1f", totalMiles), y: y)
            y = drawKeyValue(in: context, key: "Fuel Used (gal)", value: String(format: "%.1f", totalFuel), y: y)
            y = drawKeyValue(in: context, key: "Engine Hours", value: String(format: "%.1f", totalHours), y: y)

            if totalFuel > 0 {
                let costPerMile = totalCost / max(totalMiles, 1)
                y = drawKeyValue(in: context, key: "Cost per NM",
                                 value: formatCurrency(costPerMile), y: y + 10, bold: true)
            }

            drawFooter(in: context)
        }
    }

    // MARK: - Drawing Helpers

    private var pageBounds: CGRect {
        CGRect(x: 0, y: 0, width: Layout.pageWidth, height: Layout.pageHeight)
    }

    @discardableResult
    private func drawHeader(in context: UIGraphicsPDFRendererContext, title: String, boatName: String) -> CGFloat {
        // Navy header bar
        let headerRect = CGRect(x: 0, y: 0, width: Layout.pageWidth, height: 90)
        Layout.brandColor.setFill()
        context.cgContext.fill(headerRect)

        // Gold accent line
        let accentRect = CGRect(x: 0, y: 90, width: Layout.pageWidth, height: 3)
        Layout.accentColor.setFill()
        context.cgContext.fill(accentRect)

        // HELM branding
        let helmAttrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.title,
            .foregroundColor: UIColor.white
        ]
        let helmString = "HELM" as NSString
        helmString.draw(at: CGPoint(x: Layout.margin, y: 25), withAttributes: helmAttrs)

        // Report title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.subtitle,
            .foregroundColor: UIColor.white.withAlphaComponent(0.85)
        ]
        let titleString = title as NSString
        titleString.draw(at: CGPoint(x: Layout.margin, y: 58), withAttributes: titleAttrs)

        // Boat name right-aligned
        let boatAttrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.subtitle,
            .foregroundColor: UIColor.white
        ]
        let boatString = boatName as NSString
        let boatSize = boatString.size(withAttributes: boatAttrs)
        boatString.draw(at: CGPoint(x: Layout.pageWidth - Layout.margin - boatSize.width, y: 35),
                        withAttributes: boatAttrs)

        return 110
    }

    @discardableResult
    private func drawCertifiedStamp(in context: UIGraphicsPDFRendererContext, y: CGFloat) -> CGFloat {
        let stampRect = CGRect(x: Layout.pageWidth - Layout.margin - 180, y: y, width: 180, height: 24)
        Layout.accentColor.withAlphaComponent(0.15).setFill()
        let path = UIBezierPath(roundedRect: stampRect, cornerRadius: 4)
        path.fill()

        Layout.accentColor.setStroke()
        path.lineWidth = 1
        path.stroke()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.stamp,
            .foregroundColor: Layout.brandColor
        ]
        let stampText = "Certified Digital Twin" as NSString
        let textSize = stampText.size(withAttributes: attrs)
        stampText.draw(at: CGPoint(
            x: stampRect.midX - textSize.width / 2,
            y: stampRect.midY - textSize.height / 2
        ), withAttributes: attrs)

        return y + 34
    }

    @discardableResult
    private func drawBoatOverview(in context: UIGraphicsPDFRendererContext, boat: Boat, y: CGFloat) -> CGFloat {
        var currentY = drawSectionHeader(in: context, title: "Vessel Overview", y: y)
        currentY = drawKeyValue(in: context, key: "Name", value: boat.name, y: currentY)
        currentY = drawKeyValue(in: context, key: "Model", value: boat.model, y: currentY)
        currentY = drawKeyValue(in: context, key: "Year", value: "\(boat.year)", y: currentY)

        if let reg = boat.registrationNumber {
            currentY = drawKeyValue(in: context, key: "Registration", value: reg, y: currentY)
        }
        if let hin = boat.hullIdentificationNumber {
            currentY = drawKeyValue(in: context, key: "HIN", value: hin, y: currentY)
        }
        if let length = boat.lengthFeet {
            currentY = drawKeyValue(in: context, key: "LOA", value: String(format: "%.1f ft", length), y: currentY)
        }
        if let beam = boat.beamFeet {
            currentY = drawKeyValue(in: context, key: "Beam", value: String(format: "%.1f ft", beam), y: currentY)
        }
        if let port = boat.homePort {
            currentY = drawKeyValue(in: context, key: "Home Port", value: port, y: currentY)
        }

        currentY = drawKeyValue(in: context, key: "Total Engine Hours",
                                value: String(format: "%.1f", boat.totalEngineHours), y: currentY)
        currentY = drawKeyValue(in: context, key: "Total NM Logged",
                                value: String(format: "%.1f", boat.totalNauticalMiles), y: currentY)

        return currentY
    }

    @discardableResult
    private func drawEquipmentTable(in context: UIGraphicsPDFRendererContext,
                                     equipment: [Equipment], y: CGFloat) -> CGFloat {
        var currentY = y
        let sorted = equipment.sorted { $0.categoryRaw < $1.categoryRaw }

        for item in sorted {
            if currentY > Layout.pageHeight - 80 {
                context.beginPage()
                currentY = Layout.margin + 20
            }

            let status = item.maintenanceStatus
            let statusLabel = status.displayName
            let line = "\(item.name)  —  \(item.category.displayName)  |  Status: \(statusLabel)"
            currentY = drawBodyText(in: context, text: line, y: currentY)

            if let mfr = item.manufacturer {
                currentY = drawBodyText(in: context, text: "    Manufacturer: \(mfr)", y: currentY)
            }
            if let serial = item.serialNumber {
                currentY = drawBodyText(in: context, text: "    Serial: \(serial)", y: currentY)
            }
            currentY += 4
        }

        return currentY
    }

    @discardableResult
    private func drawMaintenanceSummary(in context: UIGraphicsPDFRendererContext,
                                         equipment: [Equipment], y: CGFloat) -> CGFloat {
        var currentY = y
        for item in equipment {
            let logs = item.maintenanceLogs.sorted { $0.completedAt > $1.completedAt }
            guard !logs.isEmpty else { continue }

            if currentY > Layout.pageHeight - 80 {
                context.beginPage()
                currentY = Layout.margin + 20
            }

            currentY = drawBodyText(in: context, text: "\(item.name) (\(logs.count) records)", y: currentY)
            for log in logs.prefix(5) {
                let dateStr = Self.dateFormatter.string(from: log.completedAt)
                let costStr = log.cost.map { formatCurrency($0) } ?? "—"
                let note = log.notes ?? ""
                currentY = drawBodyText(in: context,
                    text: "    \(dateStr)  |  \(costStr)  |  \(note)", y: currentY)
            }
            currentY += 4
        }
        return currentY
    }

    @discardableResult
    private func drawTripSummary(in context: UIGraphicsPDFRendererContext,
                                  trips: [Trip], y: CGFloat) -> CGFloat {
        var currentY = y
        let sorted = trips.sorted { $0.startDate > $1.startDate }

        currentY = drawKeyValue(in: context, key: "Total Trips", value: "\(sorted.count)", y: currentY)

        for trip in sorted.prefix(20) {
            if currentY > Layout.pageHeight - 80 {
                context.beginPage()
                currentY = Layout.margin + 20
            }

            let dateStr = Self.dateFormatter.string(from: trip.startDate)
            let dist = trip.distanceNauticalMiles.map { String(format: "%.1f NM", $0) } ?? "—"
            let from = trip.startLocationName ?? "—"
            let to = trip.endLocationName ?? "—"
            currentY = drawBodyText(in: context,
                text: "\(dateStr)  |  \(from) -> \(to)  |  \(dist)  |  \(trip.formattedDuration)", y: currentY)
        }

        return currentY
    }

    @discardableResult
    private func drawSectionHeader(in context: UIGraphicsPDFRendererContext,
                                    title: String, y: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.heading,
            .foregroundColor: Layout.brandColor
        ]
        let str = title as NSString
        str.draw(at: CGPoint(x: Layout.margin, y: y), withAttributes: attrs)

        // Underline
        let lineY = y + 18
        Layout.accentColor.setStroke()
        context.cgContext.setLineWidth(1)
        context.cgContext.move(to: CGPoint(x: Layout.margin, y: lineY))
        context.cgContext.addLine(to: CGPoint(x: Layout.pageWidth - Layout.margin, y: lineY))
        context.cgContext.strokePath()

        return lineY + 8
    }

    @discardableResult
    private func drawKeyValue(in context: UIGraphicsPDFRendererContext,
                               key: String, value: String, y: CGFloat, bold: Bool = false) -> CGFloat {
        let keyAttrs: [NSAttributedString.Key: Any] = [
            .font: bold ? Fonts.heading : Fonts.body,
            .foregroundColor: UIColor.darkGray
        ]
        let valAttrs: [NSAttributedString.Key: Any] = [
            .font: bold ? Fonts.heading : Fonts.body,
            .foregroundColor: UIColor.black
        ]

        (key as NSString).draw(at: CGPoint(x: Layout.margin, y: y), withAttributes: keyAttrs)
        (value as NSString).draw(at: CGPoint(x: Layout.margin + 200, y: y), withAttributes: valAttrs)

        return y + 16
    }

    @discardableResult
    private func drawBodyText(in context: UIGraphicsPDFRendererContext,
                               text: String, y: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.body,
            .foregroundColor: UIColor.black
        ]
        let str = text as NSString
        let rect = CGRect(x: Layout.margin, y: y, width: Layout.contentWidth, height: 200)
        let boundingRect = str.boundingRect(with: CGSize(width: Layout.contentWidth, height: .greatestFiniteMagnitude),
                                            options: .usesLineFragmentOrigin,
                                            attributes: attrs, context: nil)
        str.draw(in: rect, withAttributes: attrs)
        return y + ceil(boundingRect.height) + 2
    }

    private func drawFooter(in context: UIGraphicsPDFRendererContext) {
        let footerY = Layout.pageHeight - 40
        let attrs: [NSAttributedString.Key: Any] = [
            .font: Fonts.caption,
            .foregroundColor: UIColor.gray
        ]

        let dateStr = Self.dateFormatter.string(from: Date.now)
        let footer = "Generated by HELM  |  \(dateStr)  |  Confidential" as NSString
        let size = footer.size(withAttributes: attrs)
        footer.draw(at: CGPoint(x: Layout.pageWidth / 2 - size.width / 2, y: footerY),
                     withAttributes: attrs)
    }

    // MARK: - Utilities

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
}
