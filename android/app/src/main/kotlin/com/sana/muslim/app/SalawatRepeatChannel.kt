package com.sana.muslim.app

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Bridge between the salawat repeat settings screen and the native chain.
 */
class SalawatRepeatChannel(private val context: Context) : MethodChannel.MethodCallHandler {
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
                result.success(SalawatRepeatScheduler.sync(context, args))
            }

            "cancel" -> {
                SalawatRepeatScheduler.cancel(context)
                result.success(null)
            }

            "confirm" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.error("invalid_arguments", "Missing settings", null)
                    return
                }
                result.success(SalawatRepeatScheduler.confirm(context, args))
            }

            "preview" -> {
                val played = SalawatRepeatScheduler.preview(context, call.arguments as? String ?: "")
                result.success(played)
            }

            "stopPreview" -> {
                SalawatRepeatScheduler.stopPreview()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }
}
