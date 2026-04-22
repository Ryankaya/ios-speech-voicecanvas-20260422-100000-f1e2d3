import Foundation
import Speech
import AVFoundation

@MainActor
final class SpeechViewModel: ObservableObject {

    // MARK: - Published State

    @Published var recordingState: RecordingState = .idle
    @Published var liveTranscript: String = ""
    @Published var savedTranscriptions: [Transcription] = []
    @Published var selectedLanguage: SpeechLanguage = .default
    @Published var audioLevel: Float = 0.0
    @Published var elapsedTime: TimeInterval = 0
    @Published var speechPermissionGranted: Bool = false
    @Published var micPermissionGranted: Bool = false

    // MARK: - Private Properties

    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var timer: Timer?
    private var confidenceAccumulator: [Float] = []

    private let transcriptionsKey = "saved_transcriptions"

    // MARK: - Init

    init() {
        loadTranscriptions()
        setupSpeechRecognizer()
        checkPermissions()
    }

    // MARK: - Setup

    private func setupSpeechRecognizer() {
        speechRecognizer = SFSpeechRecognizer(locale: selectedLanguage.locale)
        speechRecognizer?.defaultTaskHint = .dictation
    }

    private func checkPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor [weak self] in
                self?.speechPermissionGranted = (status == .authorized)
            }
        }
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            Task { @MainActor [weak self] in
                self?.micPermissionGranted = granted
            }
        }
    }

    // MARK: - Language

    func selectLanguage(_ language: SpeechLanguage) {
        guard !recordingState.isRecording else { return }
        selectedLanguage = language
        setupSpeechRecognizer()
    }

    // MARK: - Recording Control

    func startRecording() {
        guard speechPermissionGranted, micPermissionGranted else {
            recordingState = .error("Permission denied. Enable Microphone & Speech Recognition in Settings.")
            return
        }
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            recordingState = .error("Recognizer unavailable for \(selectedLanguage.displayName).")
            return
        }

        do {
            try beginAudioSession()
            try beginRecognition(recognizer: recognizer)
            recordingState = .recording
            confidenceAccumulator = []
            liveTranscript = ""
            startTimer()
        } catch {
            recordingState = .error(error.localizedDescription)
        }
    }

    func stopRecording() {
        recordingState = .processing
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Transcription Management

    func saveCurrentTranscription() {
        guard !liveTranscript.isEmpty else { return }
        let avgConfidence = confidenceAccumulator.isEmpty
            ? 0.0
            : Double(confidenceAccumulator.reduce(0, +)) / Double(confidenceAccumulator.count)

        let t = Transcription(
            text: liveTranscript,
            language: selectedLanguage.displayName,
            duration: elapsedTime,
            averageConfidence: avgConfidence
        )
        savedTranscriptions.insert(t, at: 0)
        persistTranscriptions()
        resetSession()
    }

    func discardCurrent() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
            recognitionRequest?.endAudio()
        }
        timer?.invalidate()
        timer = nil
        resetSession()
    }

    func deleteTranscription(_ transcription: Transcription) {
        savedTranscriptions.removeAll { $0.id == transcription.id }
        persistTranscriptions()
    }

    func deleteTranscriptions(at offsets: IndexSet) {
        savedTranscriptions.remove(atOffsets: offsets)
        persistTranscriptions()
    }

    // MARK: - Private Helpers

    private func resetSession() {
        liveTranscript = ""
        elapsedTime = 0
        audioLevel = 0
        recordingState = .idle
    }

    private func beginAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true, options: .notifyOthersOnDeactivation)
    }

    private func beginRecognition(recognizer: SFSpeechRecognizer) throws {
        recognitionTask?.cancel()
        recognitionTask = nil

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            request.append(buffer)
            self?.updateAudioLevel(buffer: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor [weak self] in
                guard let self else { return }

                if let result {
                    self.liveTranscript = result.bestTranscription.formattedString
                    if let segment = result.bestTranscription.segments.last {
                        self.confidenceAccumulator.append(segment.confidence)
                    }
                    if result.isFinal {
                        self.recordingState = .processing
                    }
                }

                if let error {
                    let code = (error as NSError).code
                    if code != 1110 && code != 301 {
                        self.recordingState = .error(error.localizedDescription)
                    } else if self.recordingState == .recording {
                        self.recordingState = .processing
                    }
                    if self.audioEngine.isRunning {
                        self.audioEngine.stop()
                        self.audioEngine.inputNode.removeTap(onBus: 0)
                    }
                }
            }
        }
    }

    private func updateAudioLevel(buffer: AVAudioPCMBuffer) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<frameCount { sum += abs(data[i]) }
        let level = min((sum / Float(frameCount)) * 80, 1.0)
        Task { @MainActor [weak self] in
            self?.audioLevel = level
        }
    }

    private func startTimer() {
        elapsedTime = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.elapsedTime += 0.1
            }
        }
    }

    // MARK: - Persistence

    private func persistTranscriptions() {
        if let data = try? JSONEncoder().encode(savedTranscriptions) {
            UserDefaults.standard.set(data, forKey: transcriptionsKey)
        }
    }

    private func loadTranscriptions() {
        guard let data = UserDefaults.standard.data(forKey: transcriptionsKey),
              let transcriptions = try? JSONDecoder().decode([Transcription].self, from: data)
        else { return }
        savedTranscriptions = transcriptions
    }
}
