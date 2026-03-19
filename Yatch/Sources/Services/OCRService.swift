import UIKit
import Vision

/// Uses the Vision framework to extract text from equipment plates,
/// serial number labels, and similar images.
///
/// Usage:
/// ```swift
/// let results = await OCRService.shared.recognizeText(from: image)
/// ```
final class OCRService {

    static let shared = OCRService()

    private init() {}

    // MARK: - Recognition Level

    /// Controls the trade-off between speed and accuracy.
    enum RecognitionLevel {
        case fast
        case accurate
    }

    // MARK: - Public API

    /// Performs text recognition on the supplied image.
    ///
    /// - Parameters:
    ///   - image: The `UIImage` to scan (typically a photo of an equipment plate).
    ///   - level: `.accurate` for high-quality results, `.fast` for quick previews.
    ///   - languages: BCP 47 language codes to constrain recognition (defaults to English).
    /// - Returns: An array of recognised text strings, one per detected text block,
    ///   ordered top-to-bottom as they appear in the image.
    func recognizeText(
        from image: UIImage,
        level: RecognitionLevel = .accurate,
        languages: [String] = ["en-US"]
    ) async -> [String] {
        guard let cgImage = image.cgImage else { return [] }

        return await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                guard error == nil,
                      let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                let texts = observations.compactMap { observation -> String? in
                    observation.topCandidates(1).first?.string
                }

                continuation.resume(returning: texts)
            }

            request.recognitionLevel = level == .accurate ? .accurate : .fast
            request.recognitionLanguages = languages
            request.usesLanguageCorrection = true

            let orientation = Self.cgImageOrientation(from: image.imageOrientation)
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])

            do {
                try handler.perform([request])
            } catch {
                #if DEBUG
                print("[OCRService] VNImageRequestHandler error: \(error.localizedDescription)")
                #endif
                continuation.resume(returning: [])
            }
        }
    }

    /// Convenience method that extracts text and attempts to find patterns
    /// that look like serial numbers or model numbers.
    ///
    /// Heuristic: lines that contain a mix of uppercase letters and digits,
    /// with length between 4 and 30 characters.
    func extractIdentifiers(from image: UIImage) async -> [String] {
        let allText = await recognizeText(from: image)
        let identifierPattern = /^[A-Z0-9\-\/\.\s]{4,30}$/

        return allText.filter { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let hasDigit = trimmed.contains(where: \.isNumber)
            let hasLetter = trimmed.contains(where: \.isLetter)
            let matchesPattern = trimmed.wholeMatch(of: identifierPattern) != nil
            return hasDigit && hasLetter && matchesPattern
        }
    }

    // MARK: - Private Helpers

    /// Maps `UIImage.Orientation` to the `CGImagePropertyOrientation` that Vision expects.
    private static func cgImageOrientation(from uiOrientation: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch uiOrientation {
        case .up:            return .up
        case .down:          return .down
        case .left:          return .left
        case .right:         return .right
        case .upMirrored:    return .upMirrored
        case .downMirrored:  return .downMirrored
        case .leftMirrored:  return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default:    return .up
        }
    }
}
