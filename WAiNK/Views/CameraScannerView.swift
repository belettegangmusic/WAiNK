import SwiftUI
import AVFoundation
import Vision

struct CameraScannerView: UIViewRepresentable {
    var onRecognized: (String) -> Void

    func makeUIView(context: Context) -> CameraPreview {
        let view = CameraPreview()
        context.coordinator.attach(to: view)
        return view
    }

    func updateUIView(_ uiView: CameraPreview, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onRecognized: onRecognized) }

    final class Coordinator: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
        private let session = AVCaptureSession()
        private let queue = DispatchQueue(label: "waink.camera.queue")
        private let onRecognized: (String) -> Void
        private var lastText = ""
        private var lastTime = Date.distantPast

        init(onRecognized: @escaping (String) -> Void) {
            self.onRecognized = onRecognized
            super.init()
            configure()
        }

        func attach(to preview: CameraPreview) {
            preview.previewLayer.session = session
            preview.previewLayer.videoGravity = .resizeAspectFill
            if AVCaptureDevice.authorizationStatus(for: .video) == .authorized {
                queue.async { self.session.startRunning() }
            } else {
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    if granted { self.queue.async { self.session.startRunning() } }
                }
            }
        }

        private func configure() {
            session.beginConfiguration()
            session.sessionPreset = .high
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: camera),
                  session.canAddInput(input) else { session.commitConfiguration(); return }
            session.addInput(input)
            let output = AVCaptureVideoDataOutput()
            output.setSampleBufferDelegate(self, queue: queue)
            output.alwaysDiscardsLateVideoFrames = true
            if session.canAddOutput(output) { session.addOutput(output) }
            session.commitConfiguration()
        }

        func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
            guard Date().timeIntervalSince(lastTime) > 1.2,
                  let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            request.recognitionLanguages = ["fr-FR", "en-US"]
            do {
                try VNImageRequestHandler(cvPixelBuffer: pixelBuffer).perform([request])
                let candidates = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                guard let candidate = candidates.first(where: { Self.looksLikePlate($0) }) else { return }
                let normalized = candidate.uppercased().filter { $0.isLetter || $0.isNumber }
                guard normalized != lastText else { return }
                lastText = normalized
                lastTime = Date()
                DispatchQueue.main.async { self.onRecognized(candidate) }
            } catch { }
        }

        private static func looksLikePlate(_ text: String) -> Bool {
            let value = text.uppercased().filter { $0.isLetter || $0.isNumber }
            return value.count >= 6 && value.count <= 10 && value.contains(where: \.isNumber)
        }
    }
}

final class CameraPreview: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}
