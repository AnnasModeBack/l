package com.example.ruanggacha.workprofile

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle

class CrossProfileBridgeActivity : Activity() {
    companion object {
        const val ACTION_PROVIDE_APK_FOR_WORK = "com.example.ruanggacha.action.PROVIDE_APK_FOR_WORK"
        const val EXTRA_APK_URI = "extra_apk_uri"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri: Uri? = intent?.getParcelableExtra(EXTRA_APK_URI)
        if (uri != null) {
            try {
                val viewIntent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(uri, "application/vnd.android.package-archive")
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(viewIntent)
            } catch (_: Exception) {
                WorkProfileManager.openFallbackSettings(this)
            }
        } else {
            WorkProfileManager.openFallbackSettings(this)
        }
        finish()
    }
}
