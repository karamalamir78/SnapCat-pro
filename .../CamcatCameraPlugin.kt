package com.camcat.camcat_camera

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.*
import io.flutter.view.FlutterView

class CamcatCameraPlugin : FlutterPlugin, MethodCallHandler, EventChannel.StreamHandler {
    private lateinit var channels: ChannelApi
    private var pipeline: CameraPipeline? = null
    private var sink: EventChannel.EventSink? = null

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        channels = ChannelApi(b.binaryMessenger, b.flutterEngine.renderer)
        pipeline = CameraPipeline(b.applicationContext, b.flutterEngine.renderer)
    }
    override fun onMethodCall(call: MethodCall, r: MethodChannel.Result) {
        when (call.method) {
            "open" -> r.success(pipeline!!.open(call.argument("front") ?: true))
            "close" -> { pipeline?.close(); r.success(null) }
            "setFilter" -> { @Suppress("UNCHECKED_CAST")
                pipeline?.setFilter(call.argument<String>("id")!!,
                    call.argument<HashMap<String, Double>>("params") ?: hashMapOf(),
                    (call.argument<Double>("intensity") ?: 0.8).toFloat())
                r.success(null) }
            "setMakeup" -> { pipeline?.setMakeup(call.argument("pack") ?: "none",
                (call.argument<Double>("strength") ?: 0.5).toFloat()); r.success(null) }
            "setFlash" -> { pipeline?.setFlash(call.argument("on") ?: false); r.success(null) }
            "capturePhoto" -> r.success(pipeline?.capturePhoto())
            "startVideo" -> r.success(pipeline?.startVideo())
            "stopVideo" -> r.success(pipeline?.stopVideo())
            else -> r.notImplemented()
        }
    }
    override fun onListen(a: Any?, s: EventChannel.EventSink) { sink = s; pipeline?.onFaces = { lm -> s.success(lm) } }
    override fun onCancel(a: Any?) { sink = null; pipeline?.onFaces = null }
    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) { channels.dispose(); pipeline?.close() }
    private class ChannelApi(m: BinaryMessenger, v: FlutterView) {
        val m = MethodChannel(m, "camcat/camera"); val e = EventChannel(m, "camcat/faces")
        fun dispose() {}
    }
}
