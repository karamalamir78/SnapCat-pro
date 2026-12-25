import Flutter
import UIKit

public class CamcatCameraPlugin: NSObject, FlutterPlugin {
    private var pipeline: CameraPipeline?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let m = FlutterMethodChannel(name: "camcat/camera", binaryMessenger: registrar.messenger())
        let e = FlutterEventChannel(name: "camcat/faces", binaryMessenger: registrar.messenger())
        let p = CamcatCameraPlugin()
        registrar.addMethodCallDelegate(p, channel: m)
        e.setStreamHandler(p)
        registrar.addApplicationDelegate(p)
    }
}
extension CamcatCameraPlugin: FlutterStreamHandler {
    public func onListen(withArguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
        pipeline?.onFaces = { sink(eventSink, $0) }; return nil
    }
    public func onCancel(withArguments: Any?) -> FlutterError? { pipeline?.onFaces = nil; return nil }
    private func sink(_ s: FlutterEventSink, _ lm: [Double]) { s(lm) }
}
extension CamcatCameraPlugin: FlutterPluginRegistrarProtocol {
    // MethodChannel
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let tex = FlutterPluginRegistrar.current()!.textures()
        switch call.method {
        case "open":
            pipeline = CameraPipeline(textureRegistry: tex)
            result(pipeline?.open(front: (call.arguments as? [String: Any])?["front"] as? Bool ?? true))
        case "setFilter":
            let a = call.arguments as! [String: Any]
            pipeline?.setFilter(id: a["id"] as! String, params: a["params"] as? [String: Double] ?? [:],
                                intensity: Float(a["intensity"] as? Double ?? 0.8))
            result(nil)
        case "capturePhoto": result(pipeline?.capturePhoto())
        case "startVideo": result(pipeline?.startVideo())
        case "stopVideo": result(pipeline?.stopVideo())
        case "close": pipeline?.close(); result(nil)
        default: result(FlutterMethodNotImplemented)
        }
    }
}
