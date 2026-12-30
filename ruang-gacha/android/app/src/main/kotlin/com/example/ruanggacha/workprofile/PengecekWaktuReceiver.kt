package com.example.ruanggacha.workprofile

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class PengecekWaktuReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Aman untuk BOOT_COMPLETED, MY_PACKAGE_REPLACED, TIME_SET, TIMEZONE_CHANGED
    }
}
