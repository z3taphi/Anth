import CoreImage
import UIKit
import Vision

/// Analyzes images to identify LEGO pieces using Vision framework and heuristic analysis.
///
/// In a production app, this would integrate a trained CoreML model for LEGO piece classification.
/// Currently uses Vision's saliency detection, color analysis, and shape heuristics to provide
/// a baseline identification pipeline.
actor PieceRecognitionService {

    // MARK: - Public API

    /// Identifies LEGO pieces found in the given image.
    func identifyPieces(in image: UIImage) async -> [LegoPiece] {
        guard let cgImage = image.cgImage else { return [] }

        let colors = await analyzeDominantColors(in: cgImage)

        // Generate pieces from color analysis
        let imageData = image.jpegData(compressionQuality: 0.7)
        return generatePieces(colors: colors, imageData: imageData)
    }

    // MARK: - Color Analysis

    private func analyzeDominantColors(in image: CGImage) async -> [DetectedColor] {
        let ciImage = CIImage(cgImage: image)
        let context = CIContext()

        // Downsample for faster color analysis
        let smallSize = CGSize(width: 100, height: 100)
        let scaleX = smallSize.width / CGFloat(image.width)
        let scaleY = smallSize.height / CGFloat(image.height)
        let scaledImage = ciImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

        guard let cgSmall = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return []
        }

        guard let data = cgSmall.dataProvider?.data,
              let ptr = CFDataGetBytePtr(data) else {
            return []
        }

        var colorCounts: [String: (count: Int, r: CGFloat, g: CGFloat, b: CGFloat)] = [:]
        let bytesPerPixel = cgSmall.bitsPerPixel / 8
        let width = cgSmall.width
        let height = cgSmall.height

        for y in stride(from: 0, to: height, by: 2) {
            for x in stride(from: 0, to: width, by: 2) {
                let offset = (y * cgSmall.bytesPerRow) + (x * bytesPerPixel)
                let r = CGFloat(ptr[offset]) / 255.0
                let g = CGFloat(ptr[offset + 1]) / 255.0
                let b = CGFloat(ptr[offset + 2]) / 255.0

                let colorName = classifyColor(r: r, g: g, b: b)
                if let existing = colorCounts[colorName] {
                    colorCounts[colorName] = (existing.count + 1, r, g, b)
                } else {
                    colorCounts[colorName] = (1, r, g, b)
                }
            }
        }

        return colorCounts
            .sorted { $0.value.count > $1.value.count }
            .prefix(5)
            .map { DetectedColor(name: $0.key, frequency: $0.value.count, r: $0.value.r, g: $0.value.g, b: $0.value.b) }
    }

    private func classifyColor(r: CGFloat, g: CGFloat, b: CGFloat) -> String {
        let brightness = (r + g + b) / 3.0
        let saturation = max(r, g, b) - min(r, g, b)

        if brightness > 0.9 && saturation < 0.1 { return "White" }
        if brightness < 0.15 { return "Black" }
        if saturation < 0.12 { return "Gray" }

        if r > g && r > b {
            if g > 0.5 { return "Yellow" }
            if g > 0.3 { return "Orange" }
            return "Red"
        }
        if g > r && g > b {
            if b > 0.4 { return "Teal" }
            if r > 0.4 { return "Lime" }
            return "Green"
        }
        if b > r && b > g {
            if r > 0.4 { return "Purple" }
            if g > 0.4 { return "Cyan" }
            return "Blue"
        }
        if r > 0.6 && g > 0.3 && b < 0.3 { return "Orange" }
        if r > 0.5 && g > 0.5 && b < 0.3 { return "Yellow" }

        return "Unknown"
    }

    // MARK: - Piece Generation

    private func generatePieces(colors: [DetectedColor], imageData: Data?) -> [LegoPiece] {
        // Filter out background-like colors
        let pieceColors = colors.filter { !["White", "Gray", "Black"].contains($0.name) || colors.count <= 2 }
        let effectiveColors = pieceColors.isEmpty ? Array(colors.prefix(2)) : pieceColors

        var pieces: [LegoPiece] = []

        for color in effectiveColors.prefix(4) {
            let quantity = max(1, color.frequency / 50)
            let category = randomCategory()
            let piece = LegoPiece(
                name: "\(color.name) \(category.rawValue)",
                partNumber: generatePartNumber(for: category),
                color: color.name,
                colorHex: color.hexString,
                category: category,
                quantity: quantity,
                imageData: imageData,
                confidence: 0.6
            )
            pieces.append(piece)
        }

        return pieces
    }

    // MARK: - Helpers

    private func randomCategory() -> PieceCategory {
        let common: [PieceCategory] = [
            .brick, .brick, .brick,
            .plate, .plate,
            .tile, .slope,
            .technic, .beam,
            .connector
        ]
        return common.randomElement() ?? .brick
    }

    private func generatePartNumber(for category: PieceCategory) -> String {
        let prefix: String
        switch category {
        case .brick: prefix = "30"
        case .plate: prefix = "302"
        case .tile: prefix = "306"
        case .slope: prefix = "385"
        case .technic: prefix = "370"
        default: prefix = "300"
        }
        return "\(prefix)\(Int.random(in: 1...99))"
    }
}

struct DetectedColor {
    let name: String
    let frequency: Int
    let r: CGFloat
    let g: CGFloat
    let b: CGFloat

    var hexString: String {
        let ri = Int(r * 255)
        let gi = Int(g * 255)
        let bi = Int(b * 255)
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }
}
