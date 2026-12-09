package com.sana.muslim.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * One link of the dhikr reminder chain.
 */
class DhikrRepeatReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent,
    ) {
        DhikrRepeatScheduler.onAlarm(context)
    }
}
