import AVFoundation
import SwiftUI
import UIKit

/// Manages camera capture sessions for scanning LEGO pieces.
@Observable
final class CameraService: NSObject {
    var capturedImages: [UIImage] = []
    var isSessionRunning = false
    var error: CameraError?
    var lastCapturedImage: UIImage?

    private let captureSession = AVCaptureSession()
    private var photoOutput = AVCapturePhotoOutput()
    private var continuation: CheckedContinuation<UIImage?, Never>?

    enum CameraError: LocalizedError {
        case cameraUnavailable
        case cannotAddInput
        case cannotAddOutput
        case permissionDenied

        var errorDescription: String? {
            switch self {
            case .cameraUnavailable: return "Camera is not available on this device."
            case .cannotAddInput: return "Cannot configure camera input."
            case .cannotAddOutput: return "Cannot configure camera output."
            case .permissionDenied: return "Camera permission was denied. Please enable it in Settings."
            }
        }
    }

    var session: AVCaptureSession { captureSession }

    func checkPermissions() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            error = .permissionDenied
            return false
        }
    }

    func setupSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            error = .cameraUnavailable
            captureSession.commitConfiguration()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: camera)
            guard captureSession.canAddInput(input) else {
                error = .cannotAddInput
                captureSession.commitConfiguration()
                return
            }
            captureSession.addInput(input)
        } catch {
            self.error = .cannotAddInput
            captureSession.commitConfiguration()
            return
        }

        guard captureSession.canAddOutput(photoOutput) else {
            error = .cannotAddOutput
            captureSession.commitConfiguration()
            return
        }

        captureSession.addOutput(photoOutput)
        photoOutput.isHighResolutionCaptureEnabled = true

        captureSession.commitConfiguration()
    }

    func startSession() {
        guard !captureSession.isRunning else { return }
        Task.detached(priority: .userInitiated) { [weak self] in
            self?.captureSession.startRunning()
            await MainActor.run {
                self?.isSessionRunning = true
            }
        }
    }

    func stopSession() {
        guard captureSession.isRunning else { return }
        Task.detached(priority: .userInitiated) { [weak self] in
            self?.captureSession.stopRunning()
            await MainActor.run {
                self?.isSessionRunning = false
            }
        }
    }

    func capturePhoto() async -> UIImage? {
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            let settings = AVCapturePhotoSettings()
            settings.isHighResolutionPhotoEnabled = true
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    func clearCaptures() {
        capturedImages.removeAll()
        lastCapturedImage = nil
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            continuation?.resume(returning: nil)
            continuation = nil
            return
        }

        Task { @MainActor in
            self.lastCapturedImage = image
            self.capturedImages.append(image)
        }

        continuation?.resume(returning: image)
        continuation = nil
    }
}
