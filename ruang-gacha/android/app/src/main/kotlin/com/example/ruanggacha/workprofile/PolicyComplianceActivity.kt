package com.example.ruanggacha.workprofile

import android.app.Activity
import android.os.Bundle

class PolicyComplianceActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WorkProfileManager.setProvisioningInProgress(this, false)
        setResult(Activity.RESULT_OK)
        finish()
    }
}
