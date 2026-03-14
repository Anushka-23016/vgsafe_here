package com.example.vision_guard.data.repository

import android.content.Context
import android.content.SharedPreferences

class ReportRepository(context: Context) {

    private val prefs: SharedPreferences =
        context.getSharedPreferences("vision_guard_reports", Context.MODE_PRIVATE)

    // -------- ADD SCREEN TIME --------
    fun addScreenTime(durationMillis: Long) {
        val total = prefs.getLong("screen_time_today", 0L)
        prefs.edit()
            .putLong("screen_time_today", total + durationMillis)
            .apply()
    }

    // -------- ADD UNSAFE TIME --------
    fun addUnsafeTime(durationMillis: Long) {
        val total = prefs.getLong("unsafe_time_today", 0L)
        prefs.edit()
            .putLong("unsafe_time_today", total + durationMillis)
            .apply()
    }

    // -------- INCREMENT ALERT COUNT --------
    fun incrementAlertCount() {
        val count = prefs.getInt("alert_count_today", 0)
        prefs.edit()
            .putInt("alert_count_today", count + 1)
            .apply()
    }

    // -------- SAVE AVERAGE DISTANCE --------
    fun saveAverageDistance(distance: Float) {
        prefs.edit()
            .putFloat("average_distance_today", distance)
            .apply()
    }

    // -------- GET VALUES (for Reports screen later) --------
    fun getScreenTime(): Long {
        return prefs.getLong("screen_time_today", 0L)
    }

    fun getUnsafeTime(): Long {
        return prefs.getLong("unsafe_time_today", 0L)
    }

    fun getAlertCount(): Int {
        return prefs.getInt("alert_count_today", 0)
    }

    fun getAverageDistance(): Float {
        return prefs.getFloat("average_distance_today", 0f)
    }
}