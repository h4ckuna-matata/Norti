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

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "artapp/wall").setMethodCallHandler { call, result ->
            when (call.method) {
                "isArSupported" -> checkAr(result, tries = 10)
                "open" -> {
                    openWall(call)
                    result.success(null)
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
}
