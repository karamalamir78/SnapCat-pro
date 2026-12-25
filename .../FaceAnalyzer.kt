package com.camcat.camcat_camera

import android.content.Context
import androidx.camera.core.ImageProxy
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.facelandmarker.FaceLandmarker
import com.google.mediapipe.tasks.vision.facelandmarker.FaceLandmarkerOptions
import java.util.concurrent.Executors

/** MediaPipe Face Landmarker (468 نقطة) — LIVE_STREAM، على الجهاز بالكامل. */
class FaceAnalyzer(ctx: Context, private val emit: (List<Double>) -> Unit) : androidx.camera.core.ImageAnalysis.Analyzer {
    val executor = Executors.newSingleThreadExecutor()
    private val landmarker = FaceLandmarker.createFromOptions(ctx,
        FaceLandmarkerOptions.builder()
            .setBaseOptions(BaseOptions.builder().setModelAssetPath("models/face_landmarker.task").build())
            .setRunningMode(FaceLandmarkerOptions.RUNNING_MODE_LIVE_STREAM)
            .setNumFaces(1)
            .setResultListener { r, _ ->
                val lm = r.faceLandmarks().firstOrNull() ?: return@setResultListener
                emit(lm.flatMap { listOf(it.x().toDouble(), it.y().toDouble(), it.z().toDouble()) })
            }.build())

    override fun analyze(image: ImageProxy) {
        // حوّل ImageProxy → Bitmap ثم landmarker.detectAsync(BitmapImageBuilder(bmp).build(), ts)
        image.close()
    }
}
