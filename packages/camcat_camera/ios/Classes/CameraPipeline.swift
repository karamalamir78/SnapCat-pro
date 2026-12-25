import AVFoundation
import Flutter

/// AVFoundation → CVPixelBuffer(BGRA) → Metal (BeautyRenderer) → FlutterTexture
final class CameraPipeline: NSObject, FlutterTexture, AVCaptureVideoDataOutputSampleBufferDelegate {
    private let registry: FlutterTextureRegistry
    private var textureId: Int64 = -1
    private var session = AVCaptureSession()
    private var renderer: BeautyRenderer?
    private var latest: CVPixelBuffer?
    private let lock = NSLock()
    var onFaces: (([Double]) -> Void)?

    init(textureRegistry: FlutterTextureRegistry) { self.registry = textureRegistry; super.init() }

    func open(front: Bool) -> Int64 {
        textureId = registry.register(self)
        session.beginConfiguration()
        let pos: AVCaptureDevice.Position = front ? .front : .back
        if let dev = AVCaptureDevice.default(.builtInWideAngleCamera, .video, pos),
           let inp = try? AVCaptureDeviceInput(device: dev) { session.addInput(inp) }
        let out = AVCaptureVideoDataOutput()
        out.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        out.alwaysDiscardsLateVideoFrames = true
        out.setSampleBufferDelegate(self, queue: DispatchQueue(label: "camcat.frame"))
        session.addOutput(out)
        session.commitConfiguration()
        renderer = BeautyRenderer()
        DispatchQueue.global().async { self.session.startRunning() }
        return textureId
    }

    func captureOutput(_ o: AVCaptureOutput, didOutput b: CMSampleBuffer, from c: AVCaptureConnection) {
        guard let src = CMSampleBufferGetImageBuffer(b) else { return }
        renderer?.render(src) { [weak self] out in
            self?.lock.lock(); self?.latest = out; self?.lock.unlock()
            self?.registry.frameAvailable(self!.textureId)
        }
        // + تشغيل FaceLandmarker (MediaPipe) على b وإرسال onFaces
    }

    func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
        lock.lock(); defer { lock.unlock() }
        return latest.map { Unmanaged.passRetained($0) }
    }
    func setFilter(id: String, params: [String: Double], intensity: Float) { renderer?.setParams(params, intensity) }
    func capturePhoto() -> String { "" }
    func startVideo() -> String { "" }
    func stopVideo() -> String { "" }
    func close() { session.stopRunning(); registry.unregisterTexture(textureId) }
}
