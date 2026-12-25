// CameraX (CameraPipe موحّد عالي الأداء) [[29]] → ImageAnalysis → OpenGL ES 3.1
// → SurfaceTexture مسجّل كـ External Texture لـ Flutter.
class CameraPipeline(private val ctx: Context, private val flutter: FlutterPlugin.FlutterPluginBinding) {
    private lateinit var egl: EglCore; private var texId: Long = -1
    private var shader = R.string.beauty_frag // نفس GLSL أعلاه بنسخة GLES
    private var intensity = 0.8f; private var smooth = 0.6f; private var whiten = 0.4f

    fun open(front: Boolean, onTexture: (Int) -> Unit) {
        val provider = ProcessCameraProvider.getInstance(ctx).get()
        val analysis = ImageAnalysis.Builder()
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).build()
        val surface = SurfaceTexture(0).apply {
            setOnFrameAvailableListener {
                egl.makeCurrent(); updateTexImage(); drawBeautyPass()
                flutter.surfaceTextureRegistry.onFrameAvailable(texId)
            }
        }
        texId = flutter.surfaceTextureRegistry.create(surface)
        analysis.setAnalyzer(Executors.newSingleThreadExecutor()) { img ->
            uploadToYuvPlane(img); img.close()
        }
        provider.bindToLifecycle(ctx as LifecycleOwner,
            if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA,
            analysis)
        onTexture(texId.toInt())
    }
    fun setFilter(id: String, p: Map<String,Double>, i: Double) {
        intensity = i.toFloat(); smooth = (p["smooth"]?:0.0).toFloat(); whiten = (p["whiten"]?:0.0).toFloat()
    }
    private fun drawBeautyPass() { /* glUseProgram + glDrawArrays على quad */ }
}
