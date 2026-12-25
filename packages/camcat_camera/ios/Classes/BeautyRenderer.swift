import Metal
import CoreVideo

/// Metal renderer بنفس خوارزمية beauty.frag (انظر Beauty.metal).
final class BeautyRenderer {
    private let device = MTLCreateSystemDefaultDevice()!
    private lazy var queue = device.makeCommandQueue()!
    private lazy var pipeline = device.makeLibrary(source: BeautyShaderSource, url: nil)!
        .makeFunction(name: "beautyFrag").flatMap { try? device.makeRenderPipelineState(
            descriptor: { let d = MTLRenderPipelineDescriptor()
                d.vertexFunction = device.makeDefaultLibrary()?.makeFunction(name: "passthroughVert")
                d.fragmentFunction = $0; d.colorAttachments[0].pixelFormat = .bgra8Unorm; return d }()) }!
    private var smooth: Float = 0.5, whiten: Float = 0.2, sharpen: Float = 0.25, intensity: Float = 0.8

    func render(_ input: CVPixelBuffer, output: @escaping (CVPixelBuffer) -> Void) {
        // CVMetalTextureCache → texture(0) → draw → CVPixelBuffer
    }
    func setParams(_ p: [String: Double], _ i: Float) {
        smooth = Float(p["smooth"] ?? 0); whiten = Float(p["whiten"] ?? 0)
        sharpen = Float(p["sharpen"] ?? 0); intensity = i
    }
}
