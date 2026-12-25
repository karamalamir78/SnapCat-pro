package com.camcat.camcat_camera

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Android registration point for camcat_camera.
 *
 * The native CameraX/texture pipeline is not implemented yet. Returning an
 * explicit error keeps callers from mistaking a placeholder for a working
 * camera implementation while allowing Flutter to resolve the plugin.
 */
class CamcatCameraPlugin : FlutterPlugin,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler {

    private var methods: MethodChannel? = null
    private var events: EventChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods = MethodChannel(binding.binaryMessenger, "camcat/camera").also {
            it.setMethodCallHandler(this)
        }
        events = EventChannel(binding.binaryMessenger, "camcat/faces").also {
            it.setStreamHandler(this)
        }
    }

    override fun onMethodCall(call: io.flutter.plugin.common.MethodCall,
                              result: io.flutter.plugin.common.MethodChannel.Result) {
        result.error(
            "camera_not_implemented",
            "The Android CameraX pipeline has not been implemented yet.",
            call.method
        )
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        // Face landmark streaming will be connected when the native pipeline is implemented.
    }

    override fun onCancel(arguments: Any?) {
        // No native stream is active in this placeholder implementation.
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods?.setMethodCallHandler(null)
        events?.setStreamHandler(null)
        methods = null
        events = null
    }
}
