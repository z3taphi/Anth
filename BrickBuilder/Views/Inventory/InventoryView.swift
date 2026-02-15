import SwiftUI
import SwiftData

/// Displays the user's catalogued LEGO piece inventory with filtering and search.
struct InventoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LegoPiece.dateScanned, order: .reverse) private var pieces: [LegoPiece]
    @State private var searchText = ""
    @State private var selectedCategory: PieceCategory?
    @State private var showDeleteConfirmation = false
    @State private var pieceToDelete: LegoPiece?

    private var filteredPieces: [LegoPiece] {
        var result = pieces
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.color.localizedCaseInsensitiveContains(searchText) ||
                $0.partNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }

    private var groupedByColor: [String: [LegoPiece]] {
        Dictionary(grouping: filteredPieces, by: \.color)
    }

    private var totalPieceCount: Int {
        pieces.reduce(0) { $0 + $1.quantity }
    }

    var body: some View {
        NavigationStack {
            Group {
                if pieces.isEmpty {
                    emptyInventoryView
                } else {
                    inventoryListView
                }
            }
            .navigationTitle("My Pieces")
            .searchable(text: $searchText, prompt: "Search pieces...")
            .toolbar {
                if !pieces.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button(role: .destructive) {
                                showDeleteConfirmation = true
                            } label: {
                                Label("Clear All Pieces", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .alert("Clear Inventory?", isPresented: $showDeleteConfirmation) {
                Button("Delete All", role: .destructive) {
                    for piece in pieces {
                        modelContext.delete(piece)
                    }
                    try? modelContext.save()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove all \(totalPieceCount) pieces from your inventory. This action cannot be undone.")
            }
        }
    }

    private var emptyInventoryView: some View {
        ContentUnavailableView {
            Label("No Pieces Yet", systemImage: "tray")
        } description: {
            Text("Scan LEGO pieces using the camera to build your inventory.")
        }
    }

    private var inventoryListView: some View {
        VStack(spacing: 0) {
            // Stats bar
            statsBar

            // Category filter
            categoryFilter

            // Piece list
            List {
                ForEach(groupedByColor.keys.sorted(), id: \.self) { color in
                    Section(color) {
                        ForEach(groupedByColor[color] ?? []) { piece in
                            PieceRowView(piece: piece)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        modelContext.delete(piece)
                                        try? modelContext.save()
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        piece.quantity += 1
                                        try? modelContext.save()
                                    } label: {
                                        Label("+1", systemImage: "plus")
                                    }
                                    .tint(.green)
                                }
                        }
                    }
                }
            }
        }
    }

    private var statsBar: some View {
        HStack(spacing: 16) {
            StatBadge(label: "Types", value: "\(pieces.count)", icon: "square.grid.2x2")
            StatBadge(label: "Total", value: "\(totalPieceCount)", icon: "number")
            StatBadge(label: "Colors", value: "\(Set(pieces.map(\.color)).count)", icon: "paintpalette")
        }
        .padding()
        .background(.ultraThinMaterial)
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }

                ForEach(categoriesInInventory, id: \.self) { category in
                    FilterChip(
                        title: category.rawValue,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private var categoriesInInventory: [PieceCategory] {
        Array(Set(pieces.map(\.category))).sorted { $0.rawValue < $1.rawValue }
    }
}

// MARK: - Supporting Views

struct PieceRowView: View {
    let piece: LegoPiece

    var body: some View {
        HStack(spacing: 12) {
            // Color swatch / thumbnail
            if let imageData = piece.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: piece.colorHex) ?? .gray)
                    .frame(width: 48, height: 48)
                    .overlay {
                        Image(systemName: piece.category.icon)
                            .foregroundStyle(.white)
                            .font(.title3)
                    }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(piece.name)
                    .font(.subheadline.bold())

                HStack(spacing: 8) {
                    if !piece.partNumber.isEmpty {
                        Text("#\(piece.partNumber)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(piece.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(piece.category.displayColor.opacity(0.15))
                        .foregroundStyle(piece.category.displayColor)
                        .clipShape(Capsule())
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("×\(piece.quantity)")
                    .font(.title3.bold())
                    .monospacedDigit()

                if piece.confidence > 0 {
                    Text("\(Int(piece.confidence * 100))%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct StatBadge: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(value)
                    .font(.headline.bold())
                    .monospacedDigit()
            }
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? .blue : .gray.opacity(0.15))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Color Extension

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        guard hexSanitized.count == 6 else { return nil }

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        self.init(
            red: Double((rgb & 0xFF0000) >> 16) / 255.0,
            green: Double((rgb & 0x00FF00) >> 8) / 255.0,
            blue: Double(rgb & 0x0000FF) / 255.0
        )
    }
}
