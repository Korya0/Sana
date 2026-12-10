package com.sana.muslim.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Puts the salawat chain back after a reboot or an app update.
 */
class SalawatRepeatBootReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent,
    ) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            ACTION_QUICKBOOT_POWERON -> SalawatRepeatScheduler.restore(context)
        }
    }

    private companion object {
        const val ACTION_QUICKBOOT_POWERON = "android.intent.action.QUICKBOOT_POWERON"
    }
}
