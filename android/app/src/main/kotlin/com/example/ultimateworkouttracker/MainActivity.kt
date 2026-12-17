package com.example.ultimateworkouttracker

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "com.example.ultimateworkouttracker/health_settings"
        private const val ACTION_HC_SETTINGS_API34 =
            "android.health.connect.action.HEALTH_CONNECT_SETTINGS"
        private const val ACTION_HC_SETTINGS_SUPPORT =
            "androidx.health.ACTION_HEALTH_CONNECT_SETTINGS"
        private const val ACTION_MANAGE_HC_PERMS_API34 =
            "android.health.connect.action.MANAGE_HEALTH_PERMISSIONS"
        private const val HC_PACKAGE = "com.google.android.apps.healthdata"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openHealthConnectSettings" -> {
                        result.success(openHealthConnectSettings())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openHealthConnectSettings(): Boolean {
        val candidates = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            candidates.add(
                Intent(ACTION_MANAGE_HC_PERMS_API34).putExtra(
                    Intent.EXTRA_PACKAGE_NAME,
                    packageName,
                ),
            )
            candidates.add(Intent(ACTION_HC_SETTINGS_API34))
        }
        candidates.add(Intent(ACTION_HC_SETTINGS_SUPPORT))
        packageManager.getLaunchIntentForPackage(HC_PACKAGE)?.let { candidates.add(it) }
        candidates.add(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).setData(
                Uri.fromParts("package", packageName, null),
            ),
        )

        for (intent in candidates) {
            try {
                if (intent.resolveActivity(packageManager) != null) {
                    startActivity(intent)
                    return true
                }
            } catch (_: ActivityNotFoundException) {
                // Try next fallback intent.
            } catch (_: SecurityException) {
                // Try next fallback intent.
            }
        }
        return false
    }
}
