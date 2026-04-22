import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: SpeechViewModel

    var body: some View {
        TabView {
            RecordingView()
                .tabItem {
                    Label("Record", systemImage: "mic.fill")
                }

            TranscriptionListView()
                .tabItem {
                    Label("Library", systemImage: "doc.text.fill")
                }
        }
        .tint(.indigo)
    }
}
