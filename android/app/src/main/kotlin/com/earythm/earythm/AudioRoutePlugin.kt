package com.earythm.earythm

import android.content.Context
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Reports the active audio output (AudioManager.getDevices).
 * Read-only: never scans for or pairs Bluetooth devices.
 */
class AudioRoutePlugin(
    private val context: Context,
    private val messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val audioManager =
        context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val channel = MethodChannel(messenger, CHANNEL)
    private var callback: AudioDeviceCallback? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getActiveOutput" -> result.success(describeActiveOutput())
            "startWatching" -> {
                startWatching()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun describeActiveOutput(): Map<String, Any?>? {
        val output = findActiveOutput() ?: return null
        val (category, connection) = categorize(output)
        return mapOf(
            "name" to (output.productName?.toString()?.takeIf { it.isNotBlank() }
                ?: "Audio output"),
            "category" to category,
            "connection" to connection,
            "sampleRate" to output.sampleRate.takeIf { it > 0 },
        )
    }

    private fun findActiveOutput(): AudioDeviceInfo? {
        @Suppress("DEPRECATION")
        val outputs = audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
        // Prefer external outputs over the built-in speaker.
        return outputs.firstOrNull {
            it.type == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP ||
                it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO ||
                it.type == AudioDeviceInfo.TYPE_WIRED_HEADPHONES ||
                it.type == AudioDeviceInfo.TYPE_WIRED_HEADSET ||
                it.type == AudioDeviceInfo.TYPE_USB_HEADSET ||
                it.type == AudioDeviceInfo.TYPE_USB_DEVICE
        } ?: outputs.firstOrNull { it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER }
            ?: outputs.firstOrNull()
    }

    private fun categorize(info: AudioDeviceInfo): Pair<String, String> =
        when (info.type) {
            AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO ->
                // A2DP can be earbuds or over-ears; the OS does not say which.
                "bluetoothEarbuds" to "bluetooth"
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
            AudioDeviceInfo.TYPE_WIRED_HEADSET ->
                "wiredHeadphones" to "wired"
            AudioDeviceInfo.TYPE_USB_HEADSET,
            AudioDeviceInfo.TYPE_USB_DEVICE ->
                "usbHeadphones" to "usb"
            AudioDeviceInfo.TYPE_BUILTIN_SPEAKER ->
                "phoneSpeaker" to "speaker"
            else -> "unknown" to "unknown"
        }

    private fun startWatching() {
        if (callback != null) return
        val cb = object : AudioDeviceCallback() {
            override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>) =
                emit()

            override fun onAudioDevicesRemoved(
                removedDevices: Array<out AudioDeviceInfo>,
            ) = emit()

            private fun emit() {
                val payload = describeActiveOutput() ?: return
                channel.invokeMethod("routeChanged", payload)
            }
        }
        callback = cb
        audioManager.registerAudioDeviceCallback(cb, Handler(Looper.getMainLooper()))
    }

    companion object {
        const val CHANNEL = "earythm/audio_route"
    }
}
