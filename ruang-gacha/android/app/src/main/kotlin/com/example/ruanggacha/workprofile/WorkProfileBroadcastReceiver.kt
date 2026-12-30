package com.example.ruanggacha.workprofile

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class WorkProfileBroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        val prefs = context.getSharedPreferences("ruang_gacha_persist", Context.MODE_PRIVATE)
        when (action) {
            Intent.ACTION_MANAGED_PROFILE_ADDED,
            Intent.ACTION_MANAGED_PROFILE_AVAILABLE -> {
                prefs.edit()
                    .putBoolean("work_profile_active", true)
                    .putLong("last_sync_ts", System.currentTimeMillis())
                    .apply()
            }
            Intent.ACTION_MANAGED_PROFILE_REMOVED -> {
                WorkProfileManager.clearLocalProfileState(context)
            }
            Intent.ACTION_MANAGED_PROFILE_UNAVAILABLE -> {
                prefs.edit()
                    .putBoolean("work_profile_available", false)
                    .putLong("last_sync_ts", System.currentTimeMillis())
                    .apply()
            }
        }
    }
}
