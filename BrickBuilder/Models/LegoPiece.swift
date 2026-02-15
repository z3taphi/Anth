import Foundation
import SwiftData
import SwiftUI

/// Represents a single type of LEGO piece identified from scanning.
@Model
final class LegoPiece {
    var id: UUID
    var name: String
    var partNumber: String
    var color: String
    var colorHex: String
    var category: PieceCategory
    var quantity: Int
    var imageData: Data?
    var dateScanned: Date
    var confidence: Double

    init(
        name: String,
        partNumber: String = "",
        color: String = "Unknown",
        colorHex: String = "#808080",
        category: PieceCategory = .brick,
        quantity: Int = 1,
        imageData: Data? = nil,
        confidence: Double = 0.0
    ) {
        self.id = UUID()
        self.name = name
        self.partNumber = partNumber
        self.color = color
        self.colorHex = colorHex
        self.category = category
        self.quantity = quantity
        self.imageData = imageData
        self.dateScanned = Date()
        self.confidence = confidence
    }
}

enum PieceCategory: String, Codable, CaseIterable, Identifiable {
    case brick = "Brick"
    case plate = "Plate"
    case tile = "Tile"
    case slope = "Slope"
    case technic = "Technic"
    case minifigure = "Minifigure"
    case wheel = "Wheel"
    case window = "Window"
    case door = "Door"
    case arch = "Arch"
    case cone = "Cone"
    case cylinder = "Cylinder"
    case wedge = "Wedge"
    case hinge = "Hinge"
    case clip = "Clip"
    case connector = "Connector"
    case axle = "Axle"
    case beam = "Beam"
    case pin = "Pin"
    case gear = "Gear"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .brick: return "square.fill"
        case .plate: return "rectangle.fill"
        case .tile: return "rectangle.fill"
        case .slope: return "triangle.fill"
        case .technic: return "gear"
        case .minifigure: return "person.fill"
        case .wheel: return "circle.fill"
        case .window: return "window.vertical.open"
        case .door: return "door.left.hand.open"
        case .arch: return "archivebox.fill"
        case .cone: return "cone.fill"
        case .cylinder: return "cylinder.fill"
        case .wedge: return "triangle.fill"
        case .hinge: return "arrow.turn.down.right"
        case .clip: return "paperclip"
        case .connector: return "link"
        case .axle: return "minus"
        case .beam: return "rectangle.fill"
        case .pin: return "mappin"
        case .gear: return "gearshape.fill"
        case .other: return "questionmark.square.fill"
        }
    }

    var displayColor: Color {
        switch self {
        case .brick: return .red
        case .plate: return .blue
        case .tile: return .green
        case .slope: return .orange
        case .technic: return .gray
        case .minifigure: return .yellow
        case .wheel: return .black
        case .window: return .cyan
        case .door: return .brown
        case .arch: return .purple
        case .cone: return .pink
        case .cylinder: return .mint
        case .wedge: return .indigo
        case .hinge: return .teal
        case .clip: return .gray
        case .connector: return .orange
        case .axle: return .red
        case .beam: return .blue
        case .pin: return .green
        case .gear: return .gray
        default: return .secondary
        }
    }
}
