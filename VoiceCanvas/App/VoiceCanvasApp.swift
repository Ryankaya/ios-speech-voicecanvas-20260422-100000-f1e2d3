import SwiftUI

@main
struct VoiceCanvasApp: App {
    @StateObject private var speechViewModel = SpeechViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(speechViewModel)
        }
    }
}
