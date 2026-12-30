package com.example.ruanggacha.workprofile

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent

class WorkProfileAdminReceiver : DeviceAdminReceiver() {
    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
    }

    override fun onProfileProvisioningComplete(context: Context, intent: Intent) {
        super.onProfileProvisioningComplete(context, intent)
    }
}
