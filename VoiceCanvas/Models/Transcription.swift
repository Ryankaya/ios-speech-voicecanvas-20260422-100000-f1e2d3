import Foundation

struct Transcription: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var language: String
    var duration: TimeInterval
    var createdAt: Date
    var averageConfidence: Double

    init(
        id: UUID = UUID(),
        text: String,
        language: String,
        duration: TimeInterval,
        createdAt: Date = Date(),
        averageConfidence: Double
    ) {
        self.id = id
        self.text = text
        self.language = language
        self.duration = duration
        self.createdAt = createdAt
        self.averageConfidence = averageConfidence
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var wordCount: Int {
        text.split(separator: " ").count
    }

    var confidenceLevel: ConfidenceLevel {
        switch averageConfidence {
        case 0.8...: return .high
        case 0.5..<0.8: return .medium
        default: return .low
        }
    }
}

enum ConfidenceLevel {
    case high, medium, low

    var label: String {
        switch self {
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        }
    }
}
