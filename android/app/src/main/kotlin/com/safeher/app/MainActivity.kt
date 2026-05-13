package com.safeher.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "safeher/hardware_triggers"
    private var methodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "startMonitoring" -> {
                        startService(Intent(this, SafeHerForegroundService::class.java))
                        result.success(true)
                    }
                    "stopMonitoring" -> {
                        stopService(Intent(this, SafeHerForegroundService::class.java))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // Register as the active channel so foreground service can forward triggers
        SafeHerForegroundService.flutterChannel = methodChannel
    }

    override fun onDestroy() {
        SafeHerForegroundService.flutterChannel = null
        super.onDestroy()
    }

    /** Called by SafeHerForegroundService when a hardware trigger fires. */
    fun forwardTriggerToFlutter(triggerMethod: String) {
        runOnUiThread {
            methodChannel?.invokeMethod(triggerMethod, null)
        }
    }
}
