import SwiftUI
import SwiftData

/// Shows project overview with all steps and progress tracking.
struct ProjectDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var project: BuildProject
    @State private var showStepView = false
    @State private var selectedStepIndex = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                headerCard

                // Progress section
                if !project.steps.isEmpty {
                    progressSection
                }

                // Warnings
                if project.status == .missingPieces {
                    warningsSection
                }

                // Steps list
                stepsSection

                // Action buttons
                actionButtons
            }
            .padding()
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showStepView) {
            StepByStepView(project: project, startAtStep: selectedStepIndex)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.title2.bold())

                    HStack(spacing: 4) {
                        Image(systemName: project.status.icon)
                        Text(project.status.rawValue)
                    }
                    .font(.subheadline)
                    .foregroundStyle(statusColor)
                }

                Spacer()

                // Difficulty stars
                VStack(spacing: 2) {
                    HStack(spacing: 2) {
                        ForEach(0..<4, id: \.self) { i in
                            Image(systemName: i < project.difficulty.stars ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundStyle(i < project.difficulty.stars ? .yellow : .gray.opacity(0.3))
                        }
                    }
                    Text(project.difficulty.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Text(project.userDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            HStack(spacing: 20) {
                Label("\(project.steps.count) steps", systemImage: "list.number")
                Label("~\(project.estimatedPieceCount) pieces", systemImage: "cube")
                if project.completedSteps > 0 {
                    Label("\(project.completedSteps) done", systemImage: "checkmark.circle")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Progress")
                    .font(.subheadline.bold())
                Spacer()
                Text("\(Int(project.progress * 100))%")
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
            }

            ProgressView(value: project.progress)
                .tint(.blue)
        }
    }

    private var warningsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Some pieces may be missing", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.orange)

            Text("You can still follow the instructions — substitute similar pieces where needed.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Steps")
                .font(.headline)

            ForEach(Array(project.steps.enumerated()), id: \.element.id) { index, step in
                Button {
                    selectedStepIndex = index
                    showStepView = true
                } label: {
                    StepPreviewRow(step: step, index: index)
                }
                .foregroundStyle(.primary)
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                selectedStepIndex = project.currentStepIndex
                showStepView = true
            } label: {
                HStack {
                    Image(systemName: project.completedSteps > 0 ? "play.fill" : "play.fill")
                    Text(project.completedSteps > 0 ? "Continue Building" : "Start Building")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.orange)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            if project.completedSteps > 0 {
                Button {
                    for step in project.steps {
                        step.isCompleted = false
                    }
                    project.currentStepIndex = 0
                    project.status = .ready
                    try? modelContext.save()
                } label: {
                    Text("Reset Progress")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    private var statusColor: Color {
        switch project.status {
        case .generating: return .blue
        case .ready: return .green
        case .inProgress: return .orange
        case .completed: return .green
        case .missingPieces: return .orange
        }
    }
}

// MARK: - Step Preview Row

struct StepPreviewRow: View {
    let step: BuildStep
    let index: Int

    var body: some View {
        HStack(spacing: 12) {
            // Step number / completion indicator
            ZStack {
                Circle()
                    .fill(step.isCompleted ? .green : .blue.opacity(0.15))
                    .frame(width: 36, height: 36)

                if step.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                } else {
                    Text("\(step.stepNumber)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.blue)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.subheadline.bold())
                    .strikethrough(step.isCompleted)

                Text("\(step.piecesNeeded.count) piece type(s) needed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(step.isCompleted ? .green.opacity(0.05) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
