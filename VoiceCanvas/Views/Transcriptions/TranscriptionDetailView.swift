import SwiftUI

struct TranscriptionDetailView: View {
    let transcription: Transcription
    @EnvironmentObject var viewModel: SpeechViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                statsGrid
                Divider()
                Text(transcription.text)
                    .font(.body)
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .padding()
        }
        .navigationTitle("Transcription")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    UIPasteboard.general.string = transcription.text
                    withAnimation { copied = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { copied = false }
                    }
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                }

                ShareLink(item: transcription.text) {
                    Image(systemName: "square.and.arrow.up")
                }

                Button(role: .destructive) {
                    viewModel.deleteTranscription(transcription)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
    }

    private var statsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
            spacing: 12
        ) {
            StatCard(title: "Language", value: shortLanguage, icon: "globe")
            StatCard(title: "Duration", value: transcription.formattedDuration, icon: "timer")
            StatCard(title: "Words", value: "\(transcription.wordCount)", icon: "text.word.spacing")
            StatCard(title: "Confidence", value: transcription.confidenceLevel.label, icon: "chart.bar.fill")
            StatCard(title: "Accuracy", value: String(format: "%.0f%%", transcription.averageConfidence * 100), icon: "target")
            StatCard(title: "Characters", value: "\(transcription.text.count)", icon: "character")
        }
    }

    private var shortLanguage: String {
        transcription.language.components(separatedBy: " ").first ?? transcription.language
    }
}

// MARK: - Stat Card

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.indigo)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.quaternary))
    }
}
