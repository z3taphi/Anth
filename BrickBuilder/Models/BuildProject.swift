import Foundation
import SwiftData

/// A user-created build project with a description and generated instructions.
@Model
final class BuildProject {
    var id: UUID
    var name: String
    var userDescription: String
    var dateCreated: Date
    var dateModified: Date
    var status: BuildStatus
    var steps: [BuildStep]
    var estimatedPieceCount: Int
    var difficulty: Difficulty
    var currentStepIndex: Int

    init(
        name: String,
        userDescription: String
    ) {
        self.id = UUID()
        self.name = name
        self.userDescription = userDescription
        self.dateCreated = Date()
        self.dateModified = Date()
        self.status = .generating
        self.steps = []
        self.estimatedPieceCount = 0
        self.difficulty = .medium
        self.currentStepIndex = 0
    }

    var progress: Double {
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count)
    }

    var completedSteps: Int {
        steps.filter { $0.isCompleted }.count
    }
}

enum BuildStatus: String, Codable {
    case generating = "Generating"
    case ready = "Ready"
    case inProgress = "In Progress"
    case completed = "Completed"
    case missingPieces = "Missing Pieces"

    var icon: String {
        switch self {
        case .generating: return "gearshape.2"
        case .ready: return "checkmark.circle"
        case .inProgress: return "hammer.fill"
        case .completed: return "flag.checkered"
        case .missingPieces: return "exclamationmark.triangle"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    case expert = "Expert"

    var color: String {
        switch self {
        case .easy: return "green"
        case .medium: return "yellow"
        case .hard: return "orange"
        case .expert: return "red"
        }
    }

    var stars: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        case .expert: return 4
        }
    }
}
