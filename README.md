# VoiceCanvas

A production-quality iOS app demonstrating **Apple's Speech framework** (`SFSpeechRecognizer`) with real-time multilingual transcription, animated waveform visualization, confidence scoring, and a persistent transcription library.

## Feature Showcase

| Feature | Details |
|---------|---------|
| **Real-time Speech Recognition** | Live transcription powered by `SFSpeechRecognizer` with partial results |
| **12 Languages** | English (US/UK), Spanish, French, German, Italian, Japanese, Chinese, Portuguese, Korean, Turkish, Arabic |
| **Animated Waveform** | 32-bar animated waveform that reacts to live audio level from `AVAudioPCMBuffer` |
| **Confidence Scoring** | Per-segment confidence from `SFTranscriptionSegment` aggregated and visualized |
| **Transcription Library** | Persistent storage via `UserDefaults` with delete, copy, and `ShareLink` |
| **Audio Session** | Proper `AVAudioSession` setup with `.duckOthers` and deactivation handling |

## Architecture

Strict MVVM:

```
VoiceCanvas/
├── App/
│   └── VoiceCanvasApp.swift         — @main entry, injects environment object
├── Models/
│   ├── Transcription.swift          — Codable value type, computed stats
│   ├── RecordingState.swift         — Enum with associated error value
│   └── SpeechLanguage.swift         — Locale wrappers for all supported languages
├── ViewModels/
│   └── SpeechViewModel.swift        — @MainActor ObservableObject, owns audio engine & recognizer
└── Views/
    ├── ContentView.swift             — TabView root
    ├── Recording/
    │   ├── RecordingView.swift       — Main mic UI, live transcript, controls
    │   └── WaveformView.swift        — Animated bar visualizer driven by audioLevel
    ├── Transcriptions/
    │   ├── TranscriptionListView.swift — Swipe-to-delete list
    │   └── TranscriptionDetailView.swift — Stats grid, copy, share, delete
    └── Settings/
        └── LanguagePickerView.swift  — Language selection sheet
```

## Key APIs Used

- [`SFSpeechRecognizer`](https://developer.apple.com/documentation/speech/sfspeechrecognizer) — on-device and server-side speech recognition
- [`SFSpeechAudioBufferRecognitionRequest`](https://developer.apple.com/documentation/speech/sfspeechaudiobufferrecognitionrequest) — streams live audio buffers to the recognizer
- [`SFSpeechRecognitionTask`](https://developer.apple.com/documentation/speech/sfspeechrecognitiontask) — manages the lifecycle of a recognition session
- [`SFTranscriptionSegment`](https://developer.apple.com/documentation/speech/sftranscriptionsegment) — provides per-word confidence scores
- [`AVAudioEngine`](https://developer.apple.com/documentation/avfaudio/avaudioengine) — captures PCM audio from the microphone
- [`AVAudioSession`](https://developer.apple.com/documentation/avfaudio/avaudiosession) — configures audio category and handles interruptions

## Apple Documentation

- [Speech Framework Overview](https://developer.apple.com/documentation/speech)
- [Recognizing Speech in Live Audio](https://developer.apple.com/documentation/speech/recognizing_speech_in_live_audio)

## Requirements

- iOS 16.2+
- Xcode 15+
- Microphone permission (`NSMicrophoneUsageDescription`)
- Speech recognition permission (`NSSpeechRecognitionUsageDescription`)

## Build

```bash
xcodegen generate
open VoiceCanvas.xcodeproj
```
