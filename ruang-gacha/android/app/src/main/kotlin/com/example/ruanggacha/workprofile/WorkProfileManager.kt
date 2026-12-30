package com.example.ruanggacha.workprofile

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.LauncherApps
import android.content.pm.PackageManager
import android.os.Build
import android.os.UserHandle
import android.os.UserManager
import android.provider.Settings
import java.io.File

object WorkProfileManager {
    private const val PREFS_NAME = "ruang_gacha_work_profile_v50"
    private const val KEY_PROVISIONING_IN_PROGRESS = "provisioning_in_progress"
    private const val KEY_APP_CREATED_PROFILE = "app_created_profile"

    fun adminComponent(context: Context): ComponentName =
        ComponentName(context.applicationContext, WorkProfileAdminReceiver::class.java)

    fun isWorkProfileSupported(context: Context): Boolean {
        val pm = context.packageManager
        val hasFeature = pm.hasSystemFeature(PackageManager.FEATURE_MANAGED_USERS)
        if (!hasFeature) return false
        return try {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                dpm?.isProvisioningAllowed(DevicePolicyManager.ACTION_PROVISION_MANAGED_PROFILE) ?: true
            } else {
                true
            }
        } catch (_: Exception) {
            true
        }
    }

    fun isDeviceAdminActive(context: Context): Boolean {
        return try {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            dpm?.isAdminActive(adminComponent(context)) ?: false
        } catch (_: Exception) {
            false
        }
    }

    fun isProfileOwner(context: Context): Boolean {
        return try {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            dpm?.isProfileOwnerApp(context.packageName) ?: false
        } catch (_: Exception) {
            false
        }
    }

    fun isRunningInsideManagedProfile(context: Context): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val um = context.getSystemService(Context.USER_SERVICE) as? UserManager
                um?.isManagedProfile ?: false
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }

    fun getSecondaryUserHandle(context: Context): UserHandle? {
        return try {
            val launcherApps = context.getSystemService(Context.LAUNCHER_APPS_SERVICE) as? LauncherApps
            val profiles = launcherApps?.profiles ?: emptyList()
            val myUser = android.os.Process.myUserHandle()
            profiles.firstOrNull { it != myUser }
        } catch (_: Exception) {
            null
        }
    }

    /**
     * Strict check so Dual Apps / Secure Folder / OEM secondary profiles
     * do NOT falsely trigger "Profil Kerja Aktif".
     */
    fun isProfileOwnerOrManaged(context: Context): Boolean {
        val isPO = isProfileOwner(context)
        val isManaged = isRunningInsideManagedProfile(context)
        val createdByApp = getAppCreatedProfile(context) && getSecondaryUserHandle(context) != null
        return isPO || isManaged || createdByApp
    }

    fun setProvisioningInProgress(context: Context, inProgress: Boolean) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit().putBoolean(KEY_PROVISIONING_IN_PROGRESS, inProgress).apply()
    }

    fun isProvisioningInProgress(context: Context): Boolean =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getBoolean(KEY_PROVISIONING_IN_PROGRESS, false)

    fun setAppCreatedProfile(context: Context, created: Boolean) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit().putBoolean(KEY_APP_CREATED_PROFILE, created).apply()
    }

    fun getAppCreatedProfile(context: Context): Boolean =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getBoolean(KEY_APP_CREATED_PROFILE, false)

    fun buildDeviceAdminIntent(context: Context): Intent =
        Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
            putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent(context))
            putExtra(
                DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                "Aktifkan Device Admin untuk menyiapkan dan mengelola Profil Kerja Ruang Gacha."
            )
        }

    @Suppress("DEPRECATION")
    fun buildProvisionIntent(context: Context): Intent {
        val comp = adminComponent(context)
        return Intent(DevicePolicyManager.ACTION_PROVISION_MANAGED_PROFILE).apply {
            putExtra(DevicePolicyManager.EXTRA_PROVISIONING_DEVICE_ADMIN_COMPONENT_NAME, comp)
            putExtra(DevicePolicyManager.EXTRA_PROVISIONING_DEVICE_ADMIN_PACKAGE_NAME, context.packageName)
            putExtra(DevicePolicyManager.EXTRA_PROVISIONING_LEAVE_ALL_SYSTEM_APPS_ENABLED, true)
        }
    }

    fun canResolve(context: Context, intent: Intent): Boolean =
        intent.resolveActivity(context.packageManager) != null

    fun openFallbackSettings(context: Context): Boolean {
        val candidates = listOf(
            Intent("android.settings.MANAGED_PROFILE_SETTINGS"),
            Intent(Settings.ACTION_SECURITY_SETTINGS),
            Intent(Settings.ACTION_SETTINGS)
        )
        for (intent in candidates) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (canResolve(context, intent)) {
                return try {
                    context.startActivity(intent)
                    true
                } catch (_: Exception) {
                    false
                }
            }
        }
        return false
    }

    fun installExistingPackageToWorkProfile(context: Context, packageName: String): Boolean {
        if (packageName.isBlank()) return false
        return try {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            val comp = adminComponent(context)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && dpm != null && dpm.isProfileOwnerApp(context.packageName)) {
                dpm.installExistingPackage(comp, packageName)
                true
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }

    fun destroyWorkProfileAutomatically(context: Context): Boolean {
        var removed = false
        try {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
            val comp = adminComponent(context)
            if (dpm != null && dpm.isProfileOwnerApp(context.packageName)) {
                try {
                    dpm.wipeData(DevicePolicyManager.WIPE_EXTERNAL_STORAGE)
                    removed = true
                } catch (_: Exception) {}
            }
            if (dpm != null && dpm.isAdminActive(comp)) {
                try {
                    dpm.removeActiveAdmin(comp)
                } catch (_: Exception) {}
            }
        } catch (_: Exception) {}

        clearLocalProfileState(context)
        if (!removed && isProfileOwner(context)) {
            openFallbackSettings(context)
        }
        return !isProfileOwnerOrManaged(context)
    }

    fun clearLocalProfileState(context: Context) {
        try {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit().clear().apply()
            File(context.cacheDir, "work_profile_cache").deleteRecursively()
        } catch (_: Exception) {}
    }

    fun getStatusMap(context: Context): Map<String, Any> {
        val supported = isWorkProfileSupported(context)
        val adminActive = isDeviceAdminActive(context)
        val profileActive = isProfileOwnerOrManaged(context)
        val provisioning = isProvisioningInProgress(context)
        val hasOtherProfile = getSecondaryUserHandle(context) != null && !profileActive
        return mapOf(
            "supported" to supported,
            "deviceAdminActive" to adminActive,
            "profileActive" to profileActive,
            "provisioningInProgress" to provisioning,
            "hasOtherProfile" to hasOtherProfile
        )
    }
}
