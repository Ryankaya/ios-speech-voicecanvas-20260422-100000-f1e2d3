import SwiftUI

struct RecordingView: View {
    @EnvironmentObject var viewModel: SpeechViewModel
    @State private var showLanguagePicker = false
    @State private var showSavePrompt = false

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient
                VStack(spacing: 20) {
                    languageButton
                    statusBadge
                    WaveformView(audioLevel: viewModel.audioLevel, isRecording: viewModel.recordingState.isRecording)
                    transcriptArea
                    timerDisplay
                    Spacer(minLength: 0)
                    controlButtons
                        .padding(.bottom, 24)
                }
                .padding(.horizontal)
            }
            .navigationTitle("VoiceCanvas")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showLanguagePicker) {
                LanguagePickerView()
                    .environmentObject(viewModel)
            }
            .alert("Save Transcription?", isPresented: $showSavePrompt) {
                Button("Save", action: viewModel.saveCurrentTranscription)
                Button("Discard", role: .destructive, action: viewModel.discardCurrent)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You have \(viewModel.liveTranscript.split(separator: " ").count) words recorded.")
            }
        }
    }

    // MARK: - Subviews

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(.systemBackground), Color.indigo.opacity(0.05)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var languageButton: some View {
        Button { showLanguagePicker = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "globe")
                Text(viewModel.selectedLanguage.displayName)
                Image(systemName: "chevron.down").font(.caption)
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.indigo)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.indigo.opacity(0.1), in: Capsule())
        }
        .disabled(viewModel.recordingState.isRecording)
    }

    private var statusBadge: some View {
        HStack(spacing: 6) {
            if viewModel.recordingState.isRecording {
                Circle()
                    .fill(.red)
                    .frame(width: 8, height: 8)
                    .scaleEffect(viewModel.audioLevel > 0.02 ? 1.4 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: viewModel.audioLevel)
            }
            Text(viewModel.recordingState.displayTitle)
                .font(.caption.weight(.semibold))
                .foregroundStyle(statusColor)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(statusColor.opacity(0.12), in: Capsule())
    }

    private var statusColor: Color {
        switch viewModel.recordingState {
        case .recording: return .red
        case .processing: return .orange
        case .error: return .red
        default: return .secondary
        }
    }

    private var transcriptArea: some View {
        ScrollView {
            Text(viewModel.liveTranscript.isEmpty ? placeholderText : viewModel.liveTranscript)
                .font(.body)
                .foregroundStyle(viewModel.liveTranscript.isEmpty ? .tertiary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .animation(.easeInOut(duration: 0.15), value: viewModel.liveTranscript)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.quaternary))
    }

    private var placeholderText: String {
        viewModel.recordingState.isRecording ? "Speak now…" : "Tap the microphone to start recording"
    }

    private var timerDisplay: some View {
        HStack(spacing: 4) {
            Image(systemName: "timer").font(.caption)
            Text(formattedTime(viewModel.elapsedTime)).monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .opacity(viewModel.elapsedTime > 0 ? 1 : 0)
        .animation(.easeInOut, value: viewModel.elapsedTime)
    }

    private var controlButtons: some View {
        HStack(spacing: 36) {
            let hasContent = !viewModel.liveTranscript.isEmpty

            if hasContent || viewModel.recordingState == .processing {
                CircleButton(icon: "square.and.arrow.down", color: .indigo) {
                    showSavePrompt = true
                }
            } else {
                Spacer().frame(width: 56)
            }

            recordButton

            if viewModel.recordingState.isRecording {
                CircleButton(icon: "trash", color: .red, action: viewModel.discardCurrent)
            } else {
                Spacer().frame(width: 56)
            }
        }
    }

    private var recordButton: some View {
        Button(action: recordAction) {
            ZStack {
                Circle()
                    .fill(recordButtonColor)
                    .frame(width: 84, height: 84)
                    .shadow(color: recordButtonColor.opacity(0.45), radius: 14, y: 6)

                Image(systemName: recordButtonIcon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .scaleEffect(viewModel.recordingState.isRecording ? 1.06 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: viewModel.recordingState.isRecording)
        .disabled(viewModel.recordingState == .processing)
    }

    private var recordButtonColor: Color {
        switch viewModel.recordingState {
        case .recording: return .red
        case .processing: return .orange
        default: return .indigo
        }
    }

    private var recordButtonIcon: String {
        switch viewModel.recordingState {
        case .recording: return "stop.fill"
        case .processing: return "ellipsis"
        default: return "mic.fill"
        }
    }

    private func recordAction() {
        switch viewModel.recordingState {
        case .recording: viewModel.stopRecording()
        case .idle, .error: viewModel.startRecording()
        default: break
        }
    }

    private func formattedTime(_ s: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(s) / 60, Int(s) % 60)
    }
}

// MARK: - Helpers

private struct CircleButton: View {
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 56, height: 56)
                .background(color.opacity(0.12), in: Circle())
        }
    }
}
