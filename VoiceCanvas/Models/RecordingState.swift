import Foundation

enum RecordingState: Equatable {
    case idle
    case requestingPermission
    case recording
    case processing
    case error(String)

    var isRecording: Bool {
        self == .recording
    }

    var displayTitle: String {
        switch self {
        case .idle: return "Ready"
        case .requestingPermission: return "Requesting Permission..."
        case .recording: return "Listening..."
        case .processing: return "Processing..."
        case .error(let msg): return "Error: \(msg)"
        }
    }
}
