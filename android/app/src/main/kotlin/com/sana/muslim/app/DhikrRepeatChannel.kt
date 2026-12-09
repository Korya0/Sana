package com.sana.muslim.app

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Bridge between the dhikr repeat settings screen and the native chain.
 */
class DhikrRepeatChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        when (call.method) {
            "sync" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.error("invalid_arguments", "Missing settings", null)
                    return
                }
                result.success(DhikrRepeatScheduler.sync(context, args))
            }

            "cancel" -> {
                DhikrRepeatScheduler.cancel(context)
                result.success(null)
            }

            "confirm" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.error("invalid_arguments", "Missing settings", null)
                    return
                }
                result.success(DhikrRepeatScheduler.confirm(context, args))
            }

            "preview" -> {
                val played = DhikrRepeatScheduler.preview(context, call.arguments as? String ?: "")
                result.success(played)
            }

            "stopPreview" -> {
                DhikrRepeatScheduler.stopPreview()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }
}
