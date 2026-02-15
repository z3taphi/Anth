import Foundation
import SwiftData

/// Represents a single scanning session where the user photographs LEGO pieces.
@Model
final class ScanSession {
    var id: UUID
    var dateCreated: Date
    var photos: [ScanPhoto]
    var isProcessed: Bool
    var notes: String

    init(notes: String = "") {
        self.id = UUID()
        self.dateCreated = Date()
        self.photos = []
        self.isProcessed = false
        self.notes = notes
    }
}

/// A photo captured during a scan session.
@Model
final class ScanPhoto {
    var id: UUID
    var imageData: Data
    var dateCaptured: Date
    var piecesFound: Int

    init(imageData: Data) {
        self.id = UUID()
        self.imageData = imageData
        self.dateCaptured = Date()
        self.piecesFound = 0
    }
}
