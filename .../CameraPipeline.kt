package com.camcat.camcat_camera

import android.content.Context
import android.graphics.SurfaceTexture
import android.media.MediaRecorder
import android.view.Surface
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.video.*
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import io.flutter.view.FlutterView
import java.io.File

/**
 * CameraX Preview → SurfaceTexture (Flutter) → OES texture → BeautyRenderer → Flutter Texture
 * + ImageAnalysis → FaceAnalyzer (MediaPipe) → EventChannel
 */
class CameraPipeline(private val ctx: Context, private val view: FlutterView) {
    private var textureId = -1L
    private var surfaceTexture: SurfaceTexture? = null
    private var renderer: BeautyRenderer? = null
    private var camera: Camera? = null
    private var recorder: MediaRecorder? = null
    private var analyzer: FaceAnalyzer? = null
    var onFaces: ((List<Double>) -> Unit)? = null

    fun open(front: Boolean): Long {
        close()
        textureId = view.createTexture()
        surfaceTexture = SurfaceTexture(textureId.toInt()).apply {
            setDefaultBufferSize(1080, 1920)
            setOnFrameAvailableListener { renderer?.requestRender() }
        }
        renderer = BeautyRenderer(surfaceTexture!!).also { it.start() }

        val provider = ProcessCameraProvider.getInstance(ctx).get()
        val preview = Preview.Builder().setResolutionSelector(
            ResolutionSelector.Builder().setResolutionStrategy(
                ResolutionStrategy(Size(1080, 1920), ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER)).build())
            .build().apply {
                setSurfaceProvider { p -> p.provideSurface(Surface(surfaceTexture!!), ContextCompat.getMainExecutor(ctx)) {} }
            }
        val analysis = ImageAnalysis.Builder()
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).build()
        analyzer = FaceAnalyzer(ctx) { lm -> onFaces?.invoke(lm) }
        analysis.setAnalyzer(analysis.executor, analyzer!!)

        val selector = if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA
        camera = provider.bindToLifecycle(ctx as LifecycleOwner, selector, preview, analysis)
        return textureId
    }

    fun setFilter(id: String, params: Map<String, Double>, intensity: Float) =
        renderer?.setParams(params["smooth"]?.toFloat() ?: 0f,
                            params["whiten"]?.toFloat() ?: 0f,
                            params["sharpen"]?.toFloat() ?: 0f, intensity)
    fun setMakeup(pack: String, strength: Float) { renderer?.setMakeup(pack, strength) }
    fun setFlash(on: Boolean) { camera?.cameraControl?.enableTorch(on) }
    fun capturePhoto(): String = renderer?.capture() ?: ""
    fun startVideo(): String { /* MediaRecorder على مسار الـ encoder */ return "/tmp/camcat_clip.mp4" }
    fun stopVideo(): String = "/tmp/camcat_clip.mp4"
    fun close() { renderer?.release(); surfaceTexture?.release(); textureId = -1 }
}
