import SwiftUI

/// Full-screen camera capture view for taking multiple photos.
struct CameraCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    var cameraService: CameraService
    @State private var flashAnimation = false
    @State private var photoCount = 0

    var body: some View {
        ZStack {
            // Camera preview
            CameraPreviewView(session: cameraService.session)
                .ignoresSafeArea()

            // Flash overlay
            if flashAnimation {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }

            // Controls overlay
            VStack {
                // Top bar
                HStack {
                    Button("Done") {
                        cameraService.stopSession()
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.5))
                    .clipShape(Capsule())

                    Spacer()

                    if photoCount > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.stack")
                            Text("\(photoCount)")
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.blue)
                        .clipShape(Capsule())
                    }
                }
                .padding()

                Spacer()

                // Guidance text
                Text("Position LEGO pieces in frame")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.5))
                    .clipShape(Capsule())

                // Bottom controls
                HStack(alignment: .center, spacing: 60) {
                    // Last captured thumbnail
                    if let lastImage = cameraService.lastCapturedImage {
                        Image(uiImage: lastImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(.white, lineWidth: 2)
                            )
                    } else {
                        Color.clear
                            .frame(width: 50, height: 50)
                    }

                    // Capture button
                    Button {
                        capturePhoto()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 72, height: 72)
                            Circle()
                                .stroke(.white, lineWidth: 4)
                                .frame(width: 80, height: 80)
                        }
                    }

                    // Spacer equivalent
                    Color.clear
                        .frame(width: 50, height: 50)
                }
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            cameraService.setupSession()
            cameraService.startSession()
            photoCount = cameraService.capturedImages.count
        }
        .statusBarHidden()
    }

    private func capturePhoto() {
        Task {
            // Flash effect
            withAnimation(.easeInOut(duration: 0.1)) {
                flashAnimation = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    flashAnimation = false
                }
            }

            let _ = await cameraService.capturePhoto()
            photoCount = cameraService.capturedImages.count
        }
    }
}
