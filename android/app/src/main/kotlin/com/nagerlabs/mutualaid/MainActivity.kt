package com.nagerlabs.mutualaid

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paylas/local_notifications")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val title = call.argument<String>("title") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        val at = call.argument<Long>("atMillis") ?: 0L
                        if (at > System.currentTimeMillis()) {
                            LocalAlarms.schedule(this, id, title, body, at)
                        }
                        result.success(null)
                    }
                    "cancel" -> {
                        LocalAlarms.cancel(this, call.argument<Int>("id") ?: 0)
                        result.success(null)
                    }
                    "requestPermission" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            ContextCompat.checkSelfPermission(
                                this, Manifest.permission.POST_NOTIFICATIONS
                            ) != PackageManager.PERMISSION_GRANTED
                        ) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                4101
                            )
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Initial share-link intent (https://.../?listing=<id>),
        // read once by DeepLink.captureInitial() at startup.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paylas/deep_link")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialLink" -> result.success(intent?.data?.toString())
                    else -> result.notImplemented()
                }
            }
    }
}
