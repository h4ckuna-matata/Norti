package com.github.h4ckuna_matata.artapp

import android.content.Intent
import android.os.Handler
import android.os.Looper
import com.google.ar.core.ArCoreApk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val wallpaperExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "artapp/wall").setMethodCallHandler { call, result ->
            when (call.method) {
                "isArSupported" -> checkAr(result, tries = 10)
                "open" -> {
                    openWall(call)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "artapp/wallpaper")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setCurrent" -> {
                        val imageUrl = call.argument<String>("imageUrl")
                        if (imageUrl.isNullOrBlank()) {
                            result.error("invalid_image", "An image URL is required.", null)
                        } else {
                            runWallpaperTask(result) {
                                RandomWallpaperWorker.setWallpaper(applicationContext, imageUrl)
                            }
                        }
                    }
                    "setRandomSchedule" -> {
                        val enabled = call.argument<Boolean>("enabled")
                        val intervalMinutes = call.argument<Int>("intervalMinutes")
                        val apiBaseUrl = call.argument<String>("apiBaseUrl")
                        val setNow = call.argument<Boolean>("setNow") ?: false
                        if (
                            enabled == null ||
                            intervalMinutes == null ||
                            intervalMinutes !in 15..(30 * 24 * 60) ||
                            apiBaseUrl.isNullOrBlank()
                        ) {
                            result.error("invalid_settings", "Wallpaper settings are invalid.", null)
                        } else {
                            try {
                                RandomWallpaperWorker.updateSchedule(
                                    applicationContext,
                                    apiBaseUrl,
                                    intervalMinutes,
                                    enabled,
                                    setNow,
                                )
                                result.success(null)
                            } catch (error: Exception) {
                                result.error("schedule_failed", error.localizedMessage, null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // The first availability check can be "still checking"; retry briefly before answering.
    private fun checkAr(result: MethodChannel.Result, tries: Int) {
        val availability = ArCoreApk.getInstance().checkAvailability(this)
        if (availability.isTransient && tries > 0) {
            Handler(Looper.getMainLooper()).postDelayed({ checkAr(result, tries - 1) }, 200)
        } else {
            result.success(availability.isSupported)
        }
    }

    private fun openWall(call: MethodCall) {
        val file = File(cacheDir, "wall_artwork")
        file.writeBytes(call.argument<ByteArray>("bytes")!!)
        startActivity(Intent(this, WallArActivity::class.java).apply {
            putExtra(WallArActivity.EXTRA_PATH, file.path)
            putExtra(WallArActivity.EXTRA_WIDTH_CM, call.argument<Double>("widthCm")!!.toFloat())
            putExtra(WallArActivity.EXTRA_HEIGHT_CM, call.argument<Double>("heightCm")!!.toFloat())
            putExtra(WallArActivity.EXTRA_TITLE, call.argument<String>("title"))
        })
    }

    private fun runWallpaperTask(result: MethodChannel.Result, task: () -> Unit) {
        wallpaperExecutor.execute {
            try {
                task()
                runOnUiThread { result.success(null) }
            } catch (error: Exception) {
                runOnUiThread {
                    result.error("wallpaper_failed", error.localizedMessage, null)
                }
            }
        }
    }

    override fun onDestroy() {
        wallpaperExecutor.shutdown()
        super.onDestroy()
    }
}
