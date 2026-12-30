package com.example

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Bundle
import androidx.core.content.FileProvider
import com.example.ruanggacha.workprofile.CrossProfileBridgeActivity
import com.example.ruanggacha.workprofile.InstallStatusReceiver
import com.example.ruanggacha.workprofile.WorkProfileManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.util.zip.ZipInputStream

class MainActivity : FlutterActivity() {
    private val legacyChannelName = "workprofile"
    private val enterpriseChannelName = "ruanggacha/work_profile"
    private val reqAdmin = 2001
    private val reqProvision = 2002
    private var legacyChannel: MethodChannel? = null
    private var enterpriseChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        Thread.setDefaultUncaughtExceptionHandler { t, e ->
            android.util.Log.e("RuangGacha", "Uncaught on ${t.name}", e)
        }
        super.configureFlutterEngine(flutterEngine)

        legacyChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, legacyChannelName).apply {
            setMethodCallHandler { call, result -> handleMethod(call.method, call.arguments as? Map<*, *>, result) }
        }
        enterpriseChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, enterpriseChannelName).apply {
            setMethodCallHandler { call, result -> handleMethod(call.method, call.arguments as? Map<*, *>, result) }
        }
    }

    private fun handleMethod(method: String, args: Map<*, *>?, result: MethodChannel.Result) {
        when (method) {
            "getWorkProfileStatus", "getStatus" -> {
                result.success(WorkProfileManager.getStatusMap(this))
            }
            "startWorkProfileSetup" -> {
                if (!WorkProfileManager.isWorkProfileSupported(this)) {
                    result.success(false)
                    return
                }
                WorkProfileManager.setProvisioningInProgress(this, true)
                if (!WorkProfileManager.isDeviceAdminActive(this)) {
                    val intent = WorkProfileManager.buildDeviceAdminIntent(this)
                    if (!WorkProfileManager.canResolve(this, intent)) {
                        WorkProfileManager.openFallbackSettings(this)
                        result.success(false)
                        return
                    }
                    startActivityForResult(intent, reqAdmin)
                    result.success(true)
                    return
                }
                val provIntent = WorkProfileManager.buildProvisionIntent(this)
                if (!WorkProfileManager.canResolve(this, provIntent)) {
                    WorkProfileManager.openFallbackSettings(this)
                    result.success(false)
                    return
                }
                startActivityForResult(provIntent, reqProvision)
                result.success(true)
            }
            "requestDeviceAdmin" -> {
                val intent = WorkProfileManager.buildDeviceAdminIntent(this)
                if (!WorkProfileManager.canResolve(this, intent)) {
                    WorkProfileManager.openFallbackSettings(this)
                    result.success(false)
                    return
                }
                startActivityForResult(intent, reqAdmin)
                result.success(true)
            }
            "createWorkProfile" -> {
                val intent = WorkProfileManager.buildProvisionIntent(this)
                if (!WorkProfileManager.canResolve(this, intent)) {
                    WorkProfileManager.openFallbackSettings(this)
                    result.success(false)
                    return
                }
                WorkProfileManager.setProvisioningInProgress(this, true)
                startActivityForResult(intent, reqProvision)
                result.success(true)
            }
            "openFallbackSettings" -> {
                result.success(WorkProfileManager.openFallbackSettings(this))
            }
            "installAppToWorkProfile", "installApkToWork" -> {
                val pkg = (args?.get("packageName") as? String).orEmpty()
                if (pkg.isNotBlank() && WorkProfileManager.installExistingPackageToWorkProfile(this, pkg)) {
                    result.success(true)
                    return
                }
                val apkPath = (args?.get("apkPath") as? String).orEmpty()
                val file = File(apkPath)
                if (!file.exists() || file.length() <= 0L) {
                    result.success(false)
                    return
                }
                if (!file.name.endsWith(".apk", ignoreCase = true)) {
                    result.success(installBundleWithSession(file))
                    return
                }
                try {
                    val uri = FileProvider.getUriForFile(this, "${packageName}.fileprovider", file)
                    val bridgeIntent = Intent(this, CrossProfileBridgeActivity::class.java).apply {
                        action = CrossProfileBridgeActivity.ACTION_PROVIDE_APK_FOR_WORK
                        putExtra(CrossProfileBridgeActivity.EXTRA_APK_URI, uri)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    startActivity(bridgeIntent)
                    result.success(true)
                } catch (_: Exception) {
                    try {
                        val uri = FileProvider.getUriForFile(this, "${packageName}.fileprovider", file)
                        val directIntent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(directIntent)
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(installBundleWithSession(file))
                    }
                }
            }
            "installBundleSession" -> {
                val bundlePath = (args?.get("bundlePath") as? String).orEmpty()
                val file = File(bundlePath)
                if (!file.exists() || file.length() <= 0L) {
                    result.success(false)
                    return
                }
                result.success(installBundleWithSession(file))
            }
            "removeWorkProfile", "destroyWorkProfile", "wipeWorkProfile" -> {
                val ok = WorkProfileManager.destroyWorkProfileAutomatically(this)
                pushStatus()
                result.success(ok)
            }
            else -> result.notImplemented()
        }
    }

    private fun installBundleWithSession(file: File): Boolean {
        val extractDir = File(cacheDir, "pkg_extract_${System.currentTimeMillis()}").apply { mkdirs() }
        return try {
            val apks = mutableListOf<File>()
            if (file.name.endsWith(".apk", ignoreCase = true)) {
                apks.add(file)
            } else {
                ZipInputStream(FileInputStream(file)).use { zis ->
                    var entry = zis.nextEntry
                    while (entry != null) {
                        val safeName = File(entry.name).name
                        if (!entry.isDirectory && safeName.endsWith(".apk", ignoreCase = true)) {
                            val outApk = File(extractDir, safeName)
                            FileOutputStream(outApk).use { out -> zis.copyTo(out) }
                            apks.add(outApk)
                        }
                        zis.closeEntry()
                        entry = zis.nextEntry
                    }
                }
            }
            if (apks.isEmpty()) return false
            val installer = packageManager.packageInstaller
            val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
            val sessionId = installer.createSession(params)
            installer.openSession(sessionId).use { session ->
                for (apk in apks) {
                    FileInputStream(apk).use { src ->
                        session.openWrite(apk.name, 0, apk.length()).use { out ->
                            src.copyTo(out)
                            session.fsync(out)
                        }
                    }
                }
                val callbackIntent = Intent(this, InstallStatusReceiver::class.java)
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
                val pending = PendingIntent.getBroadcast(this, sessionId, callbackIntent, flags)
                session.commit(pending.intentSender)
            }
            true
        } catch (_: Exception) {
            false
        } finally {
            extractDir.deleteRecursively()
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == reqAdmin) {
            if (resultCode == Activity.RESULT_OK && WorkProfileManager.isDeviceAdminActive(this)) {
                val prov = WorkProfileManager.buildProvisionIntent(this)
                if (WorkProfileManager.canResolve(this, prov)) {
                    startActivityForResult(prov, reqProvision)
                }
            } else {
                WorkProfileManager.setProvisioningInProgress(this, false)
            }
            pushStatus()
        } else if (requestCode == reqProvision) {
            WorkProfileManager.setProvisioningInProgress(this, false)
            if (resultCode == Activity.RESULT_OK) {
                WorkProfileManager.setAppCreatedProfile(this, true)
            }
            pushStatus()
        }
    }

    private fun pushStatus() {
        val status = WorkProfileManager.getStatusMap(this)
        legacyChannel?.invokeMethod("onStatusChanged", status)
        enterpriseChannel?.invokeMethod("onStatusChanged", status)
    }

    override fun onResume() {
        super.onResume()
        pushStatus()
    }
}
