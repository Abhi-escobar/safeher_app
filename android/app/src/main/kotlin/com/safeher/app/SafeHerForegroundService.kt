package com.safeher.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder
import io.flutter.plugin.common.MethodChannel

class SafeHerForegroundService : Service() {
    private val channelId = "safeher_foreground_channel"

    companion object {
        // Set by MainActivity so we can forward triggers to Flutter
        var flutterChannel: MethodChannel? = null

        const val ACTION_SOS_CALL = "TRIGGER_SOS_CALL"
        const val ACTION_SOS_SMS = "TRIGGER_SOS_SMS"
        const val ACTION_ALARM = "TRIGGER_ALARM"
        const val ACTION_FAKE_CALL = "TRIGGER_FAKE_CALL"
    }

    private val triggerReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ACTION_SOS_CALL  -> forwardToFlutter("onTriggerSosCall")
                ACTION_SOS_SMS   -> forwardToFlutter("onTriggerSosSms")
                ACTION_ALARM     -> forwardToFlutter("onTriggerAlarm")
                ACTION_FAKE_CALL -> forwardToFlutter("onTriggerFakeCall")
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(101, buildNotification())
        registerTriggerReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        try { unregisterReceiver(triggerReceiver) } catch (_: Exception) {}
        super.onDestroy()
    }

    private fun registerTriggerReceiver() {
        val filter = IntentFilter().apply {
            addAction(ACTION_SOS_CALL)
            addAction(ACTION_SOS_SMS)
            addAction(ACTION_ALARM)
            addAction(ACTION_FAKE_CALL)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(triggerReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(triggerReceiver, filter)
        }
    }

    private fun forwardToFlutter(method: String) {
        val channel = flutterChannel
        if (channel != null) {
            // App is open — invoke Flutter method directly
            channel.invokeMethod(method, null)
        }
        // When app is closed: native fallback can be added here (e.g. direct SMS via SmsManager)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "SafeHer Active Guard",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "SafeHer emergency protection is running"
                setShowBadge(false)
            }
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return Notification.Builder(this, channelId)
            .setContentTitle("🛡️ SafeHer Active")
            .setContentText("Emergency protection running in background")
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }
}
