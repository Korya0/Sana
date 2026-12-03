package com.sana.muslim.app

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class AppIconChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL_NAME = "sana/app_icon"

        private const val METHOD_SET_VARIANT = "setVariant"
        private const val VARIANT_LIGHT = "light"
        private const val VARIANT_DARK = "dark"
        private const val ERROR_INVALID_VARIANT = "invalid_variant"
        private const val ERROR_SWITCH_FAILED = "switch_failed"
        private const val ALIAS_LIGHT = ".IconLight"
        private const val ALIAS_DARK = ".IconDark"
    }

    private val lightAlias = ComponentName(context, context.packageName + ALIAS_LIGHT)
    private val darkAlias = ComponentName(context, context.packageName + ALIAS_DARK)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != METHOD_SET_VARIANT) {
            result.notImplemented()
            return
        }

        val target =
            when (call.arguments as? String) {
                VARIANT_LIGHT -> lightAlias
                VARIANT_DARK -> darkAlias
                else -> null
            }
        if (target == null) {
            result.error(
                ERROR_INVALID_VARIANT,
                "Unknown app icon variant: ${call.arguments}",
                null,
            )
            return
        }

        val other = if (target == lightAlias) darkAlias else lightAlias
        try {
            val manager = context.packageManager
            val targetEnabled =
                manager.getComponentEnabledSetting(target) ==
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            val otherDisabled =
                manager.getComponentEnabledSetting(other) ==
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            if (targetEnabled && otherDisabled) {
                result.success(null)
                return
            }

            // Enable the target first: the app never loses its launcher entry.
            manager.setComponentEnabledSetting(
                target,
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                PackageManager.DONT_KILL_APP,
            )
            manager.setComponentEnabledSetting(
                other,
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
            result.success(null)
        } catch (error: SecurityException) {
            result.error(ERROR_SWITCH_FAILED, error.message, null)
        } catch (error: IllegalArgumentException) {
            result.error(ERROR_SWITCH_FAILED, error.message, null)
        }
    }
}
