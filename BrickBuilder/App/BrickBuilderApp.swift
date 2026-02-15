import SwiftUI
import SwiftData

@main
struct BrickBuilderApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [
            LegoPiece.self,
            ScanSession.self,
            ScanPhoto.self,
            BuildProject.self,
            BuildStep.self,
            PieceRequirement.self
        ])
    }
}
