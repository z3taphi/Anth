import SwiftUI
import SwiftData

/// Main scanning view with camera capture and photo gallery.
struct ScannerView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var cameraService = CameraService()
    @State private var showCamera = false
    @State private var isProcessing = false
    @State private var showPhotoReview = false
    @State private var scanCount = 0
    @State private var showPermissionAlert = false
    @State private var showImagePicker = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if cameraService.capturedImages.isEmpty {
                    emptyStateView
                } else {
                    capturedPhotosView
                }
            }
            .navigationTitle("Scan Pieces")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showImagePicker = true
                        } label: {
                            Label("Import from Photos", systemImage: "photo.on.rectangle")
                        }
                        if !cameraService.capturedImages.isEmpty {
                            Button(role: .destructive) {
                                cameraService.clearCaptures()
                            } label: {
                                Label("Clear All Photos", systemImage: "trash")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraCaptureView(cameraService: cameraService)
            }
            .sheet(isPresented: $showPhotoReview) {
                PhotoReviewView(
                    images: cameraService.capturedImages,
                    onProcess: processPhotos
                )
            }
            .sheet(isPresented: $showImagePicker) {
                PhotoLibraryPicker(images: $cameraService.capturedImages)
            }
            .alert("Camera Access Required", isPresented: $showPermissionAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Please enable camera access in Settings to scan LEGO pieces.")
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "camera.viewfinder")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
                .symbolEffect(.pulse, options: .repeating)

            VStack(spacing: 8) {
                Text("Scan Your LEGO Pieces")
                    .font(.title2.bold())

                Text("Take photos of your LEGO pieces to build\nyour inventory. You can take multiple photos.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 12) {
                Button {
                    startCamera()
                } label: {
                    Label("Open Camera", systemImage: "camera.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    showImagePicker = true
                } label: {
                    Label("Import from Photos", systemImage: "photo.on.rectangle")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }
            }
            .padding(.horizontal, 40)

            Spacer()

            scanTipsView
        }
        .padding()
    }

    private var scanTipsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tips for best results")
                .font(.footnote.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                tipItem(icon: "light.max", text: "Good lighting")
                tipItem(icon: "square.grid.2x2", text: "Spread pieces out")
                tipItem(icon: "camera.macro", text: "Get close up")
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func tipItem(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
            Text(text)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var capturedPhotosView: some View {
        VStack(spacing: 16) {
            // Photo count header
            HStack {
                Label("\(cameraService.capturedImages.count) photo(s) captured", systemImage: "photo.stack")
                    .font(.subheadline.bold())
                Spacer()
                Button("Add More") {
                    startCamera()
                }
                .font(.subheadline)
            }
            .padding(.horizontal)
            .padding(.top)

            // Photo grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(Array(cameraService.capturedImages.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    withAnimation {
                                        cameraService.capturedImages.remove(at: index)
                                    }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(.white)
                                        .shadow(radius: 2)
                                }
                                .padding(4)
                            }
                            .overlay(alignment: .bottomLeading) {
                                Text("#\(index + 1)")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(.black.opacity(0.6))
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                                    .padding(4)
                            }
                    }
                }
                .padding(.horizontal)
            }

            // Process button
            Button {
                showPhotoReview = true
            } label: {
                HStack {
                    if isProcessing {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isProcessing ? "Processing..." : "Identify Pieces")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isProcessing ? .gray : .blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(isProcessing)
            .padding(.horizontal)
            .padding(.bottom)
        }
    }

    private func startCamera() {
        Task {
            let granted = await cameraService.checkPermissions()
            if granted {
                showCamera = true
            } else {
                showPermissionAlert = true
            }
        }
    }

    private func processPhotos() {
        isProcessing = true
        Task {
            let recognitionService = PieceRecognitionService()
            for image in cameraService.capturedImages {
                let pieces = await recognitionService.identifyPieces(in: image)
                for piece in pieces {
                    modelContext.insert(piece)
                }
            }
            try? modelContext.save()
            isProcessing = false
            cameraService.clearCaptures()
        }
    }
}
