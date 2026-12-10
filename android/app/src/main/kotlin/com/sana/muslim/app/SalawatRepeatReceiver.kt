package com.sana.muslim.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * One link of the salawat reminder chain.
 */
class SalawatRepeatReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent,
    ) {
        SalawatRepeatScheduler.onAlarm(context)
    }
}
