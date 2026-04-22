import SwiftUI

struct TranscriptionListView: View {
    @EnvironmentObject var viewModel: SpeechViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.savedTranscriptions.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 56))
                .foregroundStyle(.quaternary)
            Text("No Transcriptions Yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("Record your voice and save transcriptions to see them here.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var list: some View {
        List {
            ForEach(viewModel.savedTranscriptions) { transcription in
                NavigationLink(destination: TranscriptionDetailView(transcription: transcription)) {
                    TranscriptionRowView(transcription: transcription)
                }
            }
            .onDelete(perform: viewModel.deleteTranscriptions)
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Row

private struct TranscriptionRowView: View {
    let transcription: Transcription

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(transcription.text)
                .font(.subheadline)
                .lineLimit(2)

            HStack(spacing: 10) {
                Label(transcription.language, systemImage: "globe")
                Label(transcription.formattedDuration, systemImage: "timer")
                Label("\(transcription.wordCount)w", systemImage: "text.word.spacing")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            HStack {
                Text(transcription.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                ConfidenceBadge(level: transcription.confidenceLevel)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Badge

struct ConfidenceBadge: View {
    let level: ConfidenceLevel

    var color: Color {
        switch level {
        case .high: return .green
        case .medium: return .orange
        case .low: return .red
        }
    }

    var body: some View {
        Text(level.label)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12), in: Capsule())
    }
}
