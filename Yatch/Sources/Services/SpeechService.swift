import Foundation
import Speech
import AVFoundation
import Combine

/// Provides live speech-to-text transcription for captain's notes dictation.
///
/// Usage:
/// ```swift
/// @StateObject private var speech = SpeechService()
///
/// Button(speech.isRecording ? "Stop" : "Dictate") {
///     speech.isRecording ? speech.stopRecording() : speech.startRecording()
/// }
/// Text(speech.transcribedText)
/// ```
final class SpeechService: ObservableObject {

    // MARK: - Published State

    @Published var isRecording: Bool = false
    @Published var transcribedText: String = ""
    @Published var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined
    @Published var errorMessage: String?
    @Published var audioLevel: Float = 0   // Normalised 0–1, useful for a waveform visualisation

    // MARK: - Private

    private let speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    // MARK: - Init

    /// - Parameter locale: The locale for speech recognition. Defaults to the device locale.
    init(locale: Locale = .current) {
        self.speechRecognizer = SFSpeechRecognizer(locale: locale)
    }

    // MARK: - Authorisation

    /// Requests both speech recognition and microphone permissions.
    func requestPermission() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.authorizationStatus = status
            }
        }
    }

    /// Whether the service has all the permissions it needs.
    var isAuthorized: Bool {
        authorizationStatus == .authorized
    }

    // MARK: - Recording

    func startRecording() {
        guard let speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "Speech recognition is not available on this device."
            return
        }

        guard authorizationStatus == .authorized else {
            requestPermission()
            return
        }

        // Stop any existing session.
        stopRecording()

        do {
            try configureAudioSession()
        } catch {
            errorMessage = "Could not configure audio session: \(error.localizedDescription)"
            return
        }

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else { return }
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.addsPunctuation = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
            self?.updateAudioLevel(buffer: buffer)
        }

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self else { return }

            if let result {
                DispatchQueue.main.async {
                    self.transcribedText = result.bestTranscription.formattedString
                }

                if result.isFinal {
                    self.cleanUp()
                }
            }

            if let error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                self.cleanUp()
            }
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
            DispatchQueue.main.async {
                self.isRecording = true
                self.errorMessage = nil
            }
        } catch {
            errorMessage = "Audio engine failed to start: \(error.localizedDescription)"
            cleanUp()
        }
    }

    func stopRecording() {
        guard isRecording else { return }
        cleanUp()
    }

    /// Clears the current transcription so the user can start fresh.
    func resetTranscription() {
        transcribedText = ""
    }

    // MARK: - Private Helpers

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true, options: .notifyOthersOnDeactivation)
    }

    private func cleanUp() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil

        DispatchQueue.main.async {
            self.isRecording = false
            self.audioLevel = 0
        }
    }

    /// Extracts average power from the audio buffer for a simple level meter.
    private func updateAudioLevel(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return }

        var sum: Float = 0
        for i in 0..<frameCount {
            sum += abs(channelData[i])
        }
        let average = sum / Float(frameCount)

        // Map to a 0–1 range using a simple logarithmic scale.
        let decibels = 20 * log10(max(average, 1e-6))
        let normalised = max(0, min(1, (decibels + 50) / 50))

        DispatchQueue.main.async {
            self.audioLevel = normalised
        }
    }
}
