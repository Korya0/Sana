package com.sana.muslim.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import java.util.Calendar

/**
 * The repeating salawat reminder.
 *
 * The chain lives here rather than in Dart: every firing schedules the next
 * one, so it keeps running with the app closed and across reboots. The window
 * rules mirror SalawatRepeatSchedule on the Dart side.
 */
object SalawatRepeatScheduler {
    const val CHANNEL_NAME = "sana/salawat_repeat"

    private const val PREFS = "salawat_repeat"
    private const val REQUEST_CODE = 4101
    private const val NOTIFICATION_ID = 4101
    private const val CONFIRM_NOTIFICATION_ID = 4102
    private const val MINUTES_PER_DAY = 24 * 60

    private const val KEY_ENABLED = "enabled"
    private const val KEY_SOUND = "sound"
    private const val KEY_INTERVAL = "interval_minutes"
    private const val KEY_WINDOW_START = "window_start_minute"
    private const val KEY_WINDOW_END = "window_end_minute"
    private const val KEY_CHANNEL_ID = "channel_id"
    private const val KEY_CHANNEL_NAME = "channel_name"
    private const val KEY_TITLE = "title"
    private const val KEY_BODY = "body"
    private const val KEY_NEXT_FIRE = "next_fire_epoch_ms"

    // Mirrors SalawatRepeatConstants.notificationPayload
    private const val PAYLOAD = "salawat_repeat:open"

    private var previewPlayer: MediaPlayer? = null
    private var previewFocusRequest: AudioFocusRequest? = null
    private var previewContext: Context? = null

    // Saves the settings, arms the next alarm and returns when it will fire.
    //
    // A resync (the screen opened, or the app came back) never moves a reminder
    // that is still in the future: otherwise opening the app more often than
    // the interval would push it back forever. It re-arms the stored time with
    // the same pending intent, which is idempotent, makes the alarm exact once
    // the permission is granted, and repairs an alarm the system dropped. Only
    // a real save or a lapsed time computes a new one.
    fun sync(
        context: Context,
        args: Map<*, *>,
    ): Long? {
        val enabled = args["enabled"] as? Boolean ?: false
        val resync = args["resync"] as? Boolean ?: false
        val interval = (args["interval_minutes"] as? Number)?.toInt() ?: 30
        val windowStart = (args["window_start_minute"] as? Number)?.toInt() ?: 0
        val windowEnd = (args["window_end_minute"] as? Number)?.toInt() ?: 0
        val now = System.currentTimeMillis()

        prefs(context)
            .edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_SOUND, args["sound"] as? String ?: DEFAULT_SOUND)
            .putInt(KEY_INTERVAL, interval)
            .putInt(KEY_WINDOW_START, windowStart)
            .putInt(KEY_WINDOW_END, windowEnd)
            .putString(KEY_CHANNEL_ID, args["channel_id"] as? String ?: "")
            .putString(KEY_CHANNEL_NAME, args["channel_name"] as? String ?: "")
            .putString(KEY_TITLE, args["title"] as? String ?: "")
            .putString(KEY_BODY, args["body"] as? String ?: "")
            .apply()

        val stored = read(context)
        if (resync && enabled && stored.nextFireEpochMs > now) {
            arm(context, stored.nextFireEpochMs)
            storeNextFire(context, stored.nextFireEpochMs)
            return stored.nextFireEpochMs
        }

        cancel(context)
        if (!enabled) return null

        val next = nextFireAt(now, interval, windowStart, windowEnd)
        arm(context, next)
        storeNextFire(context, next)
        return next
    }

    // Drops the pending alarm
    fun cancel(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(pendingIntent(context))
        storeNextFire(context, 0)
    }

    // Re-arms after a reboot or an app update.
    //
    // Alarms do not survive a reboot, and an update may drop them, so the alarm
    // is always re-armed here. A stored time that is still in the future keeps
    // its moment; only a lapsed one starts a fresh interval.
    fun restore(context: Context) {
        val state = read(context)
        if (!state.enabled) return
        val now = System.currentTimeMillis()
        val next =
            if (state.nextFireEpochMs > now) {
                state.nextFireEpochMs
            } else {
                nextFireAt(
                    now,
                    state.intervalMinutes,
                    state.windowStartMinute,
                    state.windowEndMinute,
                )
            }
        arm(context, next)
        storeNextFire(context, next)
    }

    // One firing: chain the next one, then notify
    fun onAlarm(context: Context) {
        val state = read(context)
        if (!state.enabled) return

        // The next link is armed first, so a crash while notifying cannot
        // end the chain
        val next =
            nextFireAt(
                System.currentTimeMillis(),
                state.intervalMinutes,
                state.windowStartMinute,
                state.windowEndMinute,
            )
        arm(context, next)
        storeNextFire(context, next)

        showNotification(context, state)
    }

    // Shows the save confirmation right away, with the chosen sound
    fun confirm(
        context: Context,
        args: Map<*, *>,
    ): Boolean {
        val state =
            State(
                enabled = true,
                sound = args["sound"] as? String ?: DEFAULT_SOUND,
                intervalMinutes = (args["interval_minutes"] as? Number)?.toInt() ?: 30,
                windowStartMinute = (args["window_start_minute"] as? Number)?.toInt() ?: 0,
                windowEndMinute = (args["window_end_minute"] as? Number)?.toInt() ?: 0,
                channelId = args["channel_id"] as? String ?: CHANNEL_NAME,
                channelName = args["channel_name"] as? String ?: "",
                title = args["title"] as? String ?: "",
                body = args["body"] as? String ?: "",
                nextFireEpochMs = read(context).nextFireEpochMs,
            )
        return showNotification(context, state, CONFIRM_NOTIFICATION_ID)
    }

    // Plays one bundled sound inside the screen; false when it is missing
    fun preview(
        context: Context,
        soundKey: String,
    ): Boolean {
        stopPreview()
        val resId = context.resources.getIdentifier(soundKey, "raw", context.packageName)
        if (resId == 0) return false
        val player = MediaPlayer()
        try {
            val attributes =
                AudioAttributes
                    .Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            player.setAudioAttributes(attributes)
            // Focus changes never interrupt the preview sound
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val focusRequest =
                    AudioFocusRequest
                        .Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                        .setAudioAttributes(attributes)
                        .setOnAudioFocusChangeListener { }
                        .build()
                val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                if (audioManager.requestAudioFocus(focusRequest) != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
                    player.release()
                    return false
                }
                previewFocusRequest = focusRequest
                previewContext = context.applicationContext
            }
            player.setDataSource(context, Uri.parse("android.resource://${context.packageName}/$resId"))
            player.setOnCompletionListener { stopPreview() }
            player.setOnErrorListener { _, _, _ ->
                stopPreview()
                true
            }
            player.prepare()
            player.start()
            previewPlayer = player
            return true
        } catch (e: Exception) {
            player.release()
            return false
        }
    }

    // Stops the preview
    fun stopPreview() {
        previewPlayer?.let { player ->
            if (player.isPlaying) player.stop()
            player.release()
        }
        previewPlayer = null
        previewFocusRequest?.let { request ->
            val audioManager =
                previewContext?.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
            audioManager?.abandonAudioFocusRequest(request)
        }
        previewFocusRequest = null
        previewContext = null
    }

    // Next firing for the given rule
    fun nextFireAt(
        now: Long,
        intervalMinutes: Int,
        windowStartMinute: Int,
        windowEndMinute: Int,
    ): Long {
        val candidate = now + intervalMinutes * 60_000L
        if (isAllDay(windowStartMinute, windowEndMinute)) return candidate
        if (isInsideWindow(candidate, windowStartMinute, windowEndMinute)) return candidate
        return nextWindowStart(candidate, windowStartMinute)
    }

    // Whether a moment sits inside the window, midnight crossing included
    private fun isInsideWindow(
        moment: Long,
        windowStartMinute: Int,
        windowEndMinute: Int,
    ): Boolean {
        val minute = minuteOfDay(moment)
        return if (windowStartMinute < windowEndMinute) {
            minute >= windowStartMinute && minute < windowEndMinute
        } else {
            minute >= windowStartMinute || minute < windowEndMinute
        }
    }

    // A window that opens and closes at the same minute runs all day
    private fun isAllDay(
        windowStartMinute: Int,
        windowEndMinute: Int,
    ): Boolean = windowStartMinute == windowEndMinute

    // Minute of the day for a moment
    private fun minuteOfDay(moment: Long): Int {
        val calendar = Calendar.getInstance().apply { timeInMillis = moment }
        return calendar.get(Calendar.HOUR_OF_DAY) * 60 + calendar.get(Calendar.MINUTE)
    }

    // First window opening at or after a moment
    private fun nextWindowStart(
        from: Long,
        windowStartMinute: Int,
    ): Long {
        val calendar =
            Calendar.getInstance().apply {
                timeInMillis = from
                set(Calendar.HOUR_OF_DAY, windowStartMinute / 60)
                set(Calendar.MINUTE, windowStartMinute % 60)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
        if (calendar.timeInMillis > from) return calendar.timeInMillis
        calendar.add(Calendar.DAY_OF_YEAR, 1)
        return calendar.timeInMillis
    }

    // Arms the alarm, exact when the system allows it
    private fun arm(
        context: Context,
        at: Long,
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = pendingIntent(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            return
        }
        alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
    }

    // Pending intent for the chain alarm
    private fun pendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, SalawatRepeatReceiver::class.java)
        return PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    // Shows the reminder with the chosen sound; false when it cannot show
    private fun showNotification(
        context: Context,
        state: State,
        notificationId: Int = NOTIFICATION_ID,
    ): Boolean {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!manager.areNotificationsEnabled()) return false

        ensureChannel(context, state, manager)

        val builder =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, state.channelId)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
                    .setPriority(Notification.PRIORITY_HIGH)
                    .setSound(soundUri(context, state.sound))
            }

        val notification =
            builder
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(state.title)
                .setContentText(state.body)
                .setAutoCancel(true)
                .setCategory(Notification.CATEGORY_REMINDER)
                .setContentIntent(launchIntent(context, notificationId))
                .build()

        manager.notify(notificationId, notification)
        return true
    }

    // One channel per sound, created once per channel version
    private fun ensureChannel(
        context: Context,
        state: State,
        manager: NotificationManager,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        if (state.channelId.isEmpty()) return
        if (manager.getNotificationChannel(state.channelId) != null) return

        val attributes =
            AudioAttributes
                .Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

        val channel =
            NotificationChannel(
                state.channelId,
                state.channelName.ifEmpty { CHANNEL_NAME },
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = state.title
                setSound(soundUri(context, state.sound), attributes)
                enableVibration(true)
            }
        manager.createNotificationChannel(channel)
    }

    // Uri of a bundled sound, or the system notification sound
    private fun soundUri(
        context: Context,
        soundKey: String,
    ): Uri {
        val resId = context.resources.getIdentifier(soundKey, "raw", context.packageName)
        if (resId == 0) return RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        return Uri.parse("android.resource://${context.packageName}/$resId")
    }

    // Opens the app when the reminder is tapped
    private fun launchIntent(
        context: Context,
        notificationId: Int,
    ): PendingIntent {
        val intent =
            context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)
        // The notifications plugin forwards a tap only when the action is
        // SELECT_NOTIFICATION (its own constant); without it the payload
        // is dropped on both cold and warm launches.
        intent.action = "SELECT_NOTIFICATION"
        intent.putExtra("notificationId", notificationId)
        intent.putExtra("payload", PAYLOAD)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    // Stored settings
    private fun read(context: Context): State {
        val prefs = prefs(context)
        return State(
            enabled = prefs.getBoolean(KEY_ENABLED, false),
            sound = prefs.getString(KEY_SOUND, DEFAULT_SOUND) ?: DEFAULT_SOUND,
            intervalMinutes = prefs.getInt(KEY_INTERVAL, 30).coerceIn(15, 120),
            windowStartMinute = prefs.getInt(KEY_WINDOW_START, 0).coerceIn(0, MINUTES_PER_DAY - 1),
            windowEndMinute = prefs.getInt(KEY_WINDOW_END, 0).coerceIn(0, MINUTES_PER_DAY - 1),
            channelId = prefs.getString(KEY_CHANNEL_ID, CHANNEL_NAME) ?: CHANNEL_NAME,
            channelName = prefs.getString(KEY_CHANNEL_NAME, "") ?: "",
            title = prefs.getString(KEY_TITLE, "") ?: "",
            body = prefs.getString(KEY_BODY, "") ?: "",
            nextFireEpochMs = prefs.getLong(KEY_NEXT_FIRE, 0L),
        )
    }

    // Remembers when the pending alarm will fire
    private fun storeNextFire(
        context: Context,
        at: Long,
    ) {
        prefs(context).edit().putLong(KEY_NEXT_FIRE, at).apply()
    }

    // Shared preferences holding the chain state
    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private const val DEFAULT_SOUND = "salawat_nabi_1"

    // Everything the chain needs after the app is gone
    private data class State(
        val enabled: Boolean,
        val sound: String,
        val intervalMinutes: Int,
        val windowStartMinute: Int,
        val windowEndMinute: Int,
        val channelId: String,
        val channelName: String,
        val title: String,
        val body: String,
        val nextFireEpochMs: Long,
    )
}
