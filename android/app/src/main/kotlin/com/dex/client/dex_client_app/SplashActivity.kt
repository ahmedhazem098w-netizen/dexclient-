package com.dex.client.dex_client_app

import android.annotation.SuppressLint
import android.content.Intent
import android.media.MediaPlayer
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import android.widget.VideoView
import androidx.appcompat.app.AppCompatActivity
import com.dex.android.R
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * SplashActivity — تشتغل قبل MainActivity (Flutter).
 *
 * الخطة:
 * 1. تشغيل الفيديو Native فوراً → لا شاشة سودا.
 * 2. تسخين Flutter engine في الـ background أثناء الفيديو.
 * 3. لما الفيديو يخلص → MainActivity تفتح بـ engine جاهز → لا شاشة سودا بعد الفيديو.
 */
@SuppressLint("CustomSplashScreen")
class SplashActivity : AppCompatActivity() {

    companion object {
        const val ENGINE_ID = "splash_pre_warmed_engine"
    }

    /** يصبح true فور ما يُحفظ الـ engine في الـ cache */
    @Volatile private var isFlutterReady = false

    /** يصبح true لو الفيديو خلّص قبل ما Flutter تجهز */
    @Volatile private var isVideoWaiting = false

    private lateinit var videoView: VideoView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        makeFullScreen()
        setupVideoView()

        // ── تسخين Flutter في الـ background أثناء الفيديو ──────────────────
        // Dart code (main + Supabase + Firebase) بيشتغل أثناء ما الفيديو بيشتغل
        // لما الفيديو يخلص → Flutter يكون جاهز تماماً → لا شاشة سودا
        preWarmFlutter()
    }

    private fun setupVideoView() {
        videoView = VideoView(this).apply {
            layoutParams = android.widget.FrameLayout.LayoutParams(
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT
            )
            setZOrderOnTop(true)
        }

        val container = android.widget.FrameLayout(this).apply {
            setBackgroundColor(android.graphics.Color.BLACK)
            addView(videoView)
        }
        setContentView(container)

        val videoUri = Uri.parse(
            "android.resource://${packageName}/${R.raw.splash_video}"
        )
        videoView.setVideoURI(videoUri)

        videoView.setOnPreparedListener { mp: MediaPlayer ->
            mp.setVolume(0f, 0f) // بدون صوت
            mp.isLooping = false  // نتحكم يدوياً عشان نُعيد الفيديو لو Flutter مش جاهز

            // Scale الفيديو ليملأ الشاشة (centerCrop)
            val videoWidth  = mp.videoWidth
            val videoHeight = mp.videoHeight
            val screenWidth  = resources.displayMetrics.widthPixels
            val screenHeight = resources.displayMetrics.heightPixels

            val scaleX = screenWidth.toFloat()  / videoWidth
            val scaleY = screenHeight.toFloat() / videoHeight
            val scale  = maxOf(scaleX, scaleY)

            val scaledWidth  = (videoWidth  * scale).toInt()
            val scaledHeight = (videoHeight * scale).toInt()
            val offsetX = (scaledWidth  - screenWidth)  / 2
            val offsetY = (scaledHeight - screenHeight) / 2

            videoView.layoutParams = android.widget.FrameLayout.LayoutParams(
                scaledWidth, scaledHeight
            ).apply {
                leftMargin = -offsetX
                topMargin  = -offsetY
            }
        }

        // لما الفيديو يخلص:
        //   • لو Flutter جاهز  → انتقل للتطبيق
        //   • لو مش جاهز بعد  → أعد تشغيل الفيديو من الأول (loop يدوي)
        //     وارفع علامة isVideoWaiting عشان preWarmFlutter يعرف ينتقل
        videoView.setOnCompletionListener {
            if (isFlutterReady) {
                goToFlutter()
            } else {
                isVideoWaiting = true
                videoView.seekTo(0)
                videoView.start()
            }
        }

        // في حالة خطأ → افتح Flutter على طول
        videoView.setOnErrorListener { _, _, _ ->
            goToFlutter()
            true
        }

        videoView.start()
    }

    /**
     * يسخّن Flutter engine في background thread عشان ما يحجبش UI thread.
     * الفيديو يبدأ فوراً بدون أي تأخير.
     * بعد ما Flutter يُحفظ في الـ cache:
     *   - لو الفيديو لسه شغال  → الـ completion listener هيتولى الانتقال
     *   - لو الفيديو خلّص وبينتظر → ننتقل مباشرةً من هنا على main thread
     */
    private fun preWarmFlutter() {
        Thread {
            try {
                val engine = FlutterEngine(applicationContext)
                engine.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint.createDefault()
                )
                FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
            } catch (_: Exception) {
                // cold start مقبول لو فشل التسخين
            } finally {
                isFlutterReady = true
                // لو الفيديو خلّص قبلنا → ننتقل على main thread
                if (isVideoWaiting) {
                    runOnUiThread { goToFlutter() }
                }
            }
        }.start()
    }

    private fun goToFlutter() {
        if (isFinishing || isDestroyed) return
        startActivity(
            Intent(this, MainActivity::class.java).apply {
                // لا animation عشان الانتقال يكون سلس
                addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION)
            }
        )
        finish()
        overridePendingTransition(0, 0)
    }

    private fun makeFullScreen() {
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        @Suppress("DEPRECATION")
        window.decorView.systemUiVisibility = (
            View.SYSTEM_UI_FLAG_FULLSCREEN
                or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                or View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                or View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        )
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        // منع الرجوع أثناء الـ splash
    }

    override fun onDestroy() {
        if (::videoView.isInitialized) {
            videoView.stopPlayback()
        }
        super.onDestroy()
    }
}
