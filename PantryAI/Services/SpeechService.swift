import Foundation
import Speech
import AVFoundation

@Observable
class SpeechService {
    var isListening = false
    var transcript = ""
    var errorMessage: String?

    private var audioEngine: AVAudioEngine?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    var isAvailable: Bool {
        speechRecognizer?.isAvailable ?? false
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    func startListening() {
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "Speech recognition not available"
            return
        }

        do {
            try startAudioSession()
            try startRecognition(with: speechRecognizer)
            isListening = true
        } catch {
            errorMessage = error.localizedDescription
            stopListening()
        }
    }

    func stopListening() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()

        audioEngine = nil
        recognitionRequest = nil
        recognitionTask = nil
        isListening = false
    }

    private func startAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    private func startRecognition(with recognizer: SFSpeechRecognizer) throws {
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()

        guard let recognitionRequest = recognitionRequest else {
            throw NSError(domain: "SpeechService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unable to create recognition request"])
        }

        recognitionRequest.shouldReportPartialResults = true

        audioEngine = AVAudioEngine()

        guard let audioEngine = audioEngine else {
            throw NSError(domain: "SpeechService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Unable to create audio engine"])
        }

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            if let result = result {
                self?.transcript = result.bestTranscription.formattedString
            }

            if error != nil || (result?.isFinal ?? false) {
                self?.stopListening()
            }
        }
    }

    func parseIngredients(from text: String) -> [String] {
        // Improved parsing with better NLP-like handling
        var result = text
        
        // Normalize common patterns
        result = result.replacingOccurrences(of: " and ", with: ", ", options: .caseInsensitive)
        result = result.replacingOccurrences(of: " also ", with: ", ", options: .caseInsensitive)
        result = result.replacingOccurrences(of: " plus ", with: ", ", options: .caseInsensitive)
        result = result.replacingOccurrences(of: " with ", with: ", ", options: .caseInsensitive)
        result = result.replacingOccurrences(of: " & ", with: ", ", options: .caseInsensitive)
        
        // Handle "I have" or "I need" prefixes
        result = result.replacingOccurrences(
            of: "^\\s*(I\\s+(have|need|got|want|would like)\\s+)",
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Split by commas and newlines
        var ingredients = result
            .components(separatedBy: CharacterSet(charactersIn: ",\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        // Clean up each ingredient
        ingredients = ingredients.map { ingredient in
            var cleaned = ingredient
            
            // Remove common prefixes
            let prefixes = ["some ", "a ", "an ", "the ", "a few ", "a couple of "]
            for prefix in prefixes {
                if cleaned.lowercased().hasPrefix(prefix) {
                    cleaned = String(cleaned.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
                    break
                }
            }
            
            // Remove trailing punctuation
            cleaned = cleaned.trimmingCharacters(in: CharacterSet(charactersIn: ".,!?"))
            
            return cleaned.capitalized
        }
        
        // Remove duplicates (case-insensitive)
        var seen = Set<String>()
        return ingredients.filter { ingredient in
            let lower = ingredient.lowercased()
            if seen.contains(lower) {
                return false
            }
            seen.insert(lower)
            return true
        }
    }
}
