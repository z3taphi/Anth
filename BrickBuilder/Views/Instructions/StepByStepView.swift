import SwiftUI
import SwiftData

/// Full-screen step-by-step building instruction view with swipe navigation.
struct StepByStepView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var project: BuildProject
    @State private var currentStep: Int
    @State private var showCompletionAlert = false

    init(project: BuildProject, startAtStep: Int = 0) {
        self.project = project
        _currentStep = State(initialValue: startAtStep)
    }

    private var step: BuildStep? {
        guard currentStep >= 0, currentStep < project.steps.count else { return nil }
        return project.steps[currentStep]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar
                progressBar

                if let step = step {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // Step header
                            stepHeader(step)

                            // Main instruction
                            instructionCard(step)

                            // Pieces needed
                            piecesNeededSection(step)

                            // Tip
                            if !step.tips.isEmpty {
                                tipSection(step)
                            }
                        }
                        .padding()
                    }
                }

                // Navigation bar
                navigationBar
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        saveProgress()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("Step \(currentStep + 1) of \(project.steps.count)")
                        .font(.subheadline.bold())
                }
            }
            .alert("Build Complete!", isPresented: $showCompletionAlert) {
                Button("Done") {
                    project.status = .completed
                    try? modelContext.save()
                    dismiss()
                }
            } message: {
                Text("Congratulations! You've completed building your \(project.name)!")
            }
        }
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.systemGray5))

                Rectangle()
                    .fill(.blue)
                    .frame(width: geometry.size.width * CGFloat(currentStep + 1) / CGFloat(max(project.steps.count, 1)))
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
        .frame(height: 4)
    }

    // MARK: - Step Header

    private func stepHeader(_ step: BuildStep) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Step \(step.stepNumber)")
                .font(.subheadline)
                .foregroundStyle(.blue)
                .fontWeight(.semibold)

            Text(step.title)
                .font(.title2.bold())
        }
    }

    // MARK: - Instruction Card

    private func instructionCard(_ step: BuildStep) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(step.instruction)
                .font(.body)
                .lineSpacing(4)

            // Visual placeholder for where a 3D/diagram view would go
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 180)
                .overlay {
                    VStack(spacing: 8) {
                        Image(systemName: "cube.transparent")
                            .font(.system(size: 40))
                            .foregroundStyle(.blue.opacity(0.5))
                        Text("Visual Guide")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Pieces Needed

    private func piecesNeededSection(_ step: BuildStep) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pieces Needed")
                .font(.headline)

            ForEach(step.piecesNeeded) { requirement in
                HStack(spacing: 12) {
                    Image(systemName: requirement.isAvailable ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .foregroundStyle(requirement.isAvailable ? .green : .orange)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(requirement.pieceName)
                            .font(.subheadline)
                        Text(requirement.color)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("×\(requirement.quantity)")
                        .font(.subheadline.bold())
                        .monospacedDigit()
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Tip

    private func tipSection(_ step: BuildStep) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)

            Text(step.tips)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.yellow.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        HStack(spacing: 16) {
            // Previous
            Button {
                withAnimation {
                    currentStep = max(0, currentStep - 1)
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Previous")
                }
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.systemGray5))
                .foregroundStyle(currentStep > 0 ? .primary : .tertiary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(currentStep <= 0)

            // Mark Complete / Next
            if currentStep < project.steps.count - 1 {
                Button {
                    markCurrentComplete()
                    withAnimation {
                        currentStep += 1
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text("Next")
                        Image(systemName: "chevron.right")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            } else {
                Button {
                    markCurrentComplete()
                    showCompletionAlert = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "flag.checkered")
                        Text("Finish!")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.green)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
    }

    // MARK: - Helpers

    private func markCurrentComplete() {
        guard let step = step else { return }
        step.isCompleted = true
        project.currentStepIndex = min(currentStep + 1, project.steps.count - 1)
        project.status = .inProgress
        try? modelContext.save()
    }

    private func saveProgress() {
        project.currentStepIndex = currentStep
        if project.status == .ready || project.status == .missingPieces {
            project.status = .inProgress
        }
        try? modelContext.save()
    }
}
