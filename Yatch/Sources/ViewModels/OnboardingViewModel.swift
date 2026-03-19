import SwiftUI
import SwiftData
import PhotosUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - OnboardingViewModel

@Observable
final class OnboardingViewModel {

    // MARK: - Boat Identity

    var boatName: String = ""
    var boatModel: String = ""
    var boatYear: Int = Calendar.current.component(.year, from: Date())

    // MARK: - Photo

    var selectedPhoto: PhotosPickerItem?
    var photoData: Data?
    var dominantColor: Color?

    // MARK: - Navigation

    /// 0 = splash / welcome, 1 = identity entry, 2 = photo selection
    var currentStep: Int = 0
    var isOnboardingComplete: Bool = false

    // MARK: - Validation

    /// The identity step requires at minimum a boat name.
    var canProceedFromIdentity: Bool {
        !boatName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// True when we have enough data to create the boat record.
    var canFinishOnboarding: Bool {
        canProceedFromIdentity
    }

    // MARK: - Step Navigation

    func advanceStep() {
        guard currentStep < 2 else { return }
        currentStep += 1
    }

    func retreatStep() {
        guard currentStep > 0 else { return }
        currentStep -= 1
    }

    // MARK: - Photo Handling

    /// Loads image data from the selected `PhotosPickerItem` and extracts
    /// the dominant color for accent theming.
    @MainActor
    func loadPhoto() async {
        guard let item = selectedPhoto else { return }

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else { return }
            photoData = data
            extractDominantColor(from: data)
        } catch {
            // Silently fail — the user can retry photo selection.
            photoData = nil
            dominantColor = nil
        }
    }

    /// Uses Core Image's `CIAreaAverage` filter to compute a single dominant
    /// color from the provided image data.
    func extractDominantColor(from data: Data) {
        guard let ciImage = CIImage(data: data) else { return }

        let context = CIContext(options: [.workingColorSpace: kCFNull as Any])

        let filter = CIFilter.areaAverage()
        filter.inputImage = ciImage
        filter.extent = ciImage.extent

        guard let outputImage = filter.outputImage else { return }

        // The output is a single-pixel image; read RGBA from it.
        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(
            outputImage,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )

        let r = Double(bitmap[0]) / 255.0
        let g = Double(bitmap[1]) / 255.0
        let b = Double(bitmap[2]) / 255.0

        dominantColor = Color(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }

    // MARK: - Persistence

    /// Creates the `Boat` model object, inserts it into the given context,
    /// and marks onboarding as complete.
    @discardableResult
    func createBoat(in context: ModelContext) -> Boat {
        let trimmedName = boatName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedModel = boatModel.trimmingCharacters(in: .whitespacesAndNewlines)

        let hexString: String? = dominantColorHex()

        let boat = Boat(
            name: trimmedName,
            model: trimmedModel.isEmpty ? "Unknown" : trimmedModel,
            year: boatYear,
            photoData: photoData,
            dominantColor: hexString
        )

        context.insert(boat)

        do {
            try context.save()
        } catch {
            // In production, surface this through an alert pipeline.
            assertionFailure("Failed to save boat during onboarding: \(error)")
        }

        isOnboardingComplete = true
        return boat
    }

    // MARK: - Private Helpers

    /// Converts the SwiftUI `Color` to a hex string for storage in the model.
    private func dominantColorHex() -> String? {
        guard let dominantColor else { return nil }
        guard let cgColor = UIColor(dominantColor).cgColor.converted(
            to: CGColorSpaceCreateDeviceRGB(),
            intent: .defaultIntent,
            options: nil
        ) else { return nil }

        guard let components = cgColor.components, components.count >= 3 else { return nil }

        let r = Int(components[0] * 255.0)
        let g = Int(components[1] * 255.0)
        let b = Int(components[2] * 255.0)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
