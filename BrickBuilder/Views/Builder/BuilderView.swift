import SwiftUI
import SwiftData

/// View where the user describes what they want to build and initiates instruction generation.
struct BuilderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BuildProject.dateCreated, order: .reverse) private var projects: [BuildProject]
    @Query private var pieces: [LegoPiece]
    @State private var showNewProject = false
    @State private var projectToDelete: BuildProject?

    var body: some View {
        NavigationStack {
            Group {
                if projects.isEmpty {
                    emptyStateView
                } else {
                    projectListView
                }
            }
            .navigationTitle("Build")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showNewProject) {
                NewProjectSheet(pieces: pieces)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "hammer.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            VStack(spacing: 8) {
                Text("Ready to Build?")
                    .font(.title2.bold())

                Text("Describe what you want to create and\nget step-by-step building instructions.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if pieces.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                    Text("Scan some pieces first for best results")
                }
                .font(.caption)
                .foregroundStyle(.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.orange.opacity(0.1))
                .clipShape(Capsule())
            } else {
                Text("\(pieces.reduce(0) { $0 + $1.quantity }) pieces available")
                    .font(.caption)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.green.opacity(0.1))
                    .clipShape(Capsule())
            }

            Button {
                showNewProject = true
            } label: {
                Label("New Build Project", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 40)

            Spacer()
        }
        .padding()
    }

    private var projectListView: some View {
        List {
            Section {
                Button {
                    showNewProject = true
                } label: {
                    Label("New Build Project", systemImage: "plus.circle.fill")
                        .font(.subheadline.bold())
                }
            }

            Section("Your Projects") {
                ForEach(projects) { project in
                    NavigationLink(destination: ProjectDetailView(project: project)) {
                        ProjectRowView(project: project)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            modelContext.delete(project)
                            try? modelContext.save()
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Project Row

struct ProjectRowView: View {
    let project: BuildProject

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(project.name)
                    .font(.headline)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: project.status.icon)
                    Text(project.status.rawValue)
                }
                .font(.caption)
                .foregroundStyle(statusColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.1))
                .clipShape(Capsule())
            }

            Text(project.userDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            HStack(spacing: 16) {
                Label("\(project.steps.count) steps", systemImage: "list.number")
                Label(project.difficulty.rawValue, systemImage: "star.fill")

                if project.status == .inProgress {
                    Spacer()
                    ProgressView(value: project.progress)
                        .frame(width: 60)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch project.status {
        case .generating: return .blue
        case .ready: return .green
        case .inProgress: return .orange
        case .completed: return .green
        case .missingPieces: return .red
        }
    }
}

// MARK: - New Project Sheet

struct NewProjectSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let pieces: [LegoPiece]

    @State private var projectName = ""
    @State private var buildDescription = ""
    @State private var isGenerating = false
    @State private var showSuggestions = true

    let suggestions = [
        ("House", "A small cozy house with a red roof, windows, and a front door"),
        ("Car", "A sporty race car with big wheels and a spoiler"),
        ("Tower", "A tall medieval castle tower with battlements"),
        ("Robot", "A friendly robot with movable arms and glowing eyes"),
        ("Airplane", "A passenger airplane with wings and a tail"),
        ("Bridge", "An arched bridge with road and side railings"),
        ("Boat", "A sailboat with a cabin and tall mast"),
        ("Animal", "A cute dog with four legs and a wagging tail"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Name field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Project Name")
                            .font(.subheadline.bold())
                        TextField("My Awesome Build", text: $projectName)
                            .textFieldStyle(.roundedBorder)
                    }

                    // Description field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What do you want to build?")
                            .font(.subheadline.bold())
                        Text("Describe your creation in detail")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        TextEditor(text: $buildDescription)
                            .frame(minHeight: 100)
                            .padding(8)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }

                    // Suggestions
                    if showSuggestions {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Quick Start Ideas")
                                .font(.subheadline.bold())

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(suggestions, id: \.0) { suggestion in
                                    Button {
                                        projectName = suggestion.0
                                        buildDescription = suggestion.1
                                        showSuggestions = false
                                    } label: {
                                        Text(suggestion.0)
                                            .font(.subheadline)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(Color(.systemGray6))
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    .foregroundStyle(.primary)
                                }
                            }
                        }
                    }

                    // Piece availability
                    if !pieces.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("\(pieces.reduce(0) { $0 + $1.quantity }) pieces in your inventory")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Generate button
                    Button {
                        generateProject()
                    } label: {
                        HStack {
                            if isGenerating {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text(isGenerating ? "Generating Instructions..." : "Generate Instructions")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canGenerate ? .orange : .gray)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(!canGenerate || isGenerating)
                }
                .padding()
            }
            .navigationTitle("New Build")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var canGenerate: Bool {
        !projectName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !buildDescription.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func generateProject() {
        isGenerating = true

        let project = BuildProject(
            name: projectName.trimmingCharacters(in: .whitespaces),
            userDescription: buildDescription.trimmingCharacters(in: .whitespaces)
        )
        modelContext.insert(project)

        Task {
            let service = BuildInstructionService()
            let result = await service.generateInstructions(
                description: project.userDescription,
                availablePieces: pieces
            )

            await MainActor.run {
                for step in result.steps {
                    modelContext.insert(step)
                    project.steps.append(step)
                }
                project.difficulty = result.difficulty
                project.estimatedPieceCount = result.estimatedPieceCount
                project.status = result.warnings.isEmpty ? .ready : .missingPieces
                try? modelContext.save()
                isGenerating = false
                dismiss()
            }
        }
    }
}
