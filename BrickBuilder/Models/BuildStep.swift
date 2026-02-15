import Foundation
import SwiftData

/// A single step in the building instructions.
@Model
final class BuildStep {
    var id: UUID
    var stepNumber: Int
    var title: String
    var instruction: String
    var piecesNeeded: [PieceRequirement]
    var tips: String
    var isCompleted: Bool

    init(
        stepNumber: Int,
        title: String,
        instruction: String,
        piecesNeeded: [PieceRequirement] = [],
        tips: String = ""
    ) {
        self.id = UUID()
        self.stepNumber = stepNumber
        self.title = title
        self.instruction = instruction
        self.piecesNeeded = piecesNeeded
        self.tips = tips
        self.isCompleted = false
    }
}

/// Describes a piece requirement for a build step.
@Model
final class PieceRequirement {
    var id: UUID
    var pieceName: String
    var color: String
    var quantity: Int
    var isAvailable: Bool

    init(
        pieceName: String,
        color: String = "Any",
        quantity: Int = 1,
        isAvailable: Bool = true
    ) {
        self.id = UUID()
        self.pieceName = pieceName
        self.color = color
        self.quantity = quantity
        self.isAvailable = isAvailable
    }
}
