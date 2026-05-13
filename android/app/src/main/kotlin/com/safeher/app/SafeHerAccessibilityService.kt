package com.safeher.app

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.view.KeyEvent
import android.view.accessibility.AccessibilityEvent

class SafeHerAccessibilityService : AccessibilityService() {

    // ── Power button tracking ─────────────────────────────────────────────────
    private var powerPressCount = 0
    private val powerHandler = Handler(Looper.getMainLooper())
    private val powerResetRunnable = Runnable { powerPressCount = 0 }

    // ── Volume button tracking ────────────────────────────────────────────────
    private var volumeUpCount = 0
    private var volumeDownCount = 0
    private val volumeHandler = Handler(Looper.getMainLooper())
    private val volumeUpResetRunnable = Runnable { volumeUpCount = 0 }
    private val volumeDownResetRunnable = Runnable { volumeDownCount = 0 }

    private val debounceWindowMs = 600L   // window for each extra key press

    override fun onServiceConnected() {
        super.onServiceConnected()
        val info = AccessibilityServiceInfo().apply {
            flags = AccessibilityServiceInfo.FLAG_REQUEST_FILTER_KEY_EVENTS
            eventTypes = AccessibilityEvent.TYPES_ALL_MASK
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
        }
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Not used; we rely on key-event interception.
    }

    override fun onInterrupt() {}

    override fun onKeyEvent(event: KeyEvent): Boolean {
        if (event.action != KeyEvent.ACTION_DOWN) return super.onKeyEvent(event)

        when (event.keyCode) {
            KeyEvent.KEYCODE_POWER -> {
                powerPressCount++
                powerHandler.removeCallbacks(powerResetRunnable)
                when (powerPressCount) {
                    2 -> {
                        // Schedule: if no 3rd press, trigger SOS Call
                        powerHandler.postDelayed({
                            if (powerPressCount == 2) {
                                dispatchTrigger("TRIGGER_SOS_CALL")
                                powerPressCount = 0
                            }
                        }, debounceWindowMs)
                    }
                    3 -> {
                        // Triple press → SOS SMS
                        powerHandler.removeCallbacksAndMessages(null)
                        dispatchTrigger("TRIGGER_SOS_SMS")
                        powerPressCount = 0
                    }
                    else -> {
                        // Reset after debounce if just 1 press
                        powerHandler.postDelayed(powerResetRunnable, debounceWindowMs * 2)
                    }
                }
            }

            KeyEvent.KEYCODE_VOLUME_UP -> {
                volumeUpCount++
                volumeHandler.removeCallbacks(volumeUpResetRunnable)
                if (volumeUpCount >= 3) {
                    dispatchTrigger("TRIGGER_ALARM")
                    volumeUpCount = 0
                } else {
                    volumeHandler.postDelayed(volumeUpResetRunnable, 1500)
                }
            }

            KeyEvent.KEYCODE_VOLUME_DOWN -> {
                volumeDownCount++
                volumeHandler.removeCallbacks(volumeDownResetRunnable)
                if (volumeDownCount >= 3) {
                    dispatchTrigger("TRIGGER_FAKE_CALL")
                    volumeDownCount = 0
                } else {
                    volumeHandler.postDelayed(volumeDownResetRunnable, 1500)
                }
            }
        }

        return super.onKeyEvent(event)
    }

    private fun dispatchTrigger(action: String) {
        // Forward to foreground service via broadcast
        val intent = Intent(action)
        sendBroadcast(intent)
    }
}
