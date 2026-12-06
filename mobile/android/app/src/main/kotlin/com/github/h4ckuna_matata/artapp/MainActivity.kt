package com.github.h4ckuna_matata.artapp

import androidx.work.WorkManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val wallpaperExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "artapp/wallpaper")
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
                                if (enabled) {
                                    RandomWallpaperWorker.schedule(
                                        applicationContext,
                                        apiBaseUrl,
                                        intervalMinutes,
                                        setNow,
                                    )
                                } else {
                                    WorkManager.getInstance(applicationContext)
                                        .cancelUniqueWork(RandomWallpaperWorker.PERIODIC_WORK)
                                    WorkManager.getInstance(applicationContext)
                                        .cancelUniqueWork(RandomWallpaperWorker.INITIAL_WORK)
                                }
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
