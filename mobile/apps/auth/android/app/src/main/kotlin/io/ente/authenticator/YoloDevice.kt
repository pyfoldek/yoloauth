package io.ente.auth

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.PersistableBundle
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Clipboard, wallpaper colour and the face-down gesture, used by lib/yolo/yolo_device.dart. */
class YoloDevice(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : SensorEventListener {
    private val channel = MethodChannel(messenger, "yoloauth/device")
    private val sensors = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var enabled = false
    private var resumed = false
    private var listening = false
    private var wasFaceUp = false
    private var faceDownSince = 0L

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "copy" -> {
                    val text = call.argument<String>("text")
                    if (text == null) {
                        result.error("no_text", null, null)
                    } else {
                        copy(text, call.argument<Int>("clearAfter") ?: 0)
                        result.success(true)
                    }
                }
                "wallpaperColor" -> result.success(wallpaperColor())
                "watchFaceDown" -> {
                    enabled = call.arguments == true
                    update()
                    result.success(null)
                }
                "hideApp" -> {
                    activity.moveTaskToBack(true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onResume() {
        resumed = true
        update()
    }

    fun onPause() {
        resumed = false
        update()
    }

    fun dispose() {
        enabled = false
        update()
        channel.setMethodCallHandler(null)
    }

    private fun copy(text: String, clearAfter: Int) {
        val clip = ClipData.newPlainText("", text)
        clip.description.extras = PersistableBundle().apply {
            // ClipDescription.EXTRA_IS_SENSITIVE, honoured from Android 13:
            // the copy preview shows dots instead of the code.
            putBoolean("android.content.extra.IS_SENSITIVE", true)
        }
        val clipboard = activity.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(clip)
        ClipboardClearService.schedule(activity, clearAfter)
    }

    private fun wallpaperColor(): Int? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            activity.getColor(android.R.color.system_accent1_500)
        } else {
            null
        }

    // The sensor runs only while the app is on screen.
    private fun update() {
        val wanted = enabled && resumed
        if (wanted == listening) return
        listening = wanted
        wasFaceUp = false
        faceDownSince = 0L
        if (wanted) {
            sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
                sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
            }
        } else {
            sensors.unregisterListener(this)
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        val z = event.values[2]
        if (z > FACE_UP) wasFaceUp = true
        // Reading in bed holds the phone face down too, but never this flat.
        if (z > FACE_DOWN) {
            faceDownSince = 0L
            return
        }
        if (!wasFaceUp) return
        if (faceDownSince == 0L) {
            faceDownSince = event.timestamp
        } else if (event.timestamp - faceDownSince > HOLD_NANOS) {
            wasFaceUp = false
            faceDownSince = 0L
            channel.invokeMethod("faceDown", null)
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private companion object {
        const val FACE_UP = 0f
        const val FACE_DOWN = -9f
        const val HOLD_NANOS = 400_000_000L
    }
}
