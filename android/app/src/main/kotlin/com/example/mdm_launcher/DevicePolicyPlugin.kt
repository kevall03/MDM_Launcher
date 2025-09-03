package com.example.mdm_launcher

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.os.Bundle
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class DevicePolicyPlugin: FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private lateinit var devicePolicyManager: DevicePolicyManager
    private lateinit var adminComponentName: ComponentName

    companion object {
        private const val CHANNEL = "com.example.mdm_launcher/device_policy"
    }

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        devicePolicyManager = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        adminComponentName = ComponentName(context, DeviceAdminReceiver::class.java)
        
        android.util.Log.d("DevicePolicyPlugin", "=== Plugin attached to engine ===")
        android.util.Log.d("DevicePolicyPlugin", "Context package name: ${context.packageName}")
        android.util.Log.d("DevicePolicyPlugin", "Admin component: $adminComponentName")
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        android.util.Log.d("DevicePolicyPlugin", "=== Method called: ${call.method} ===")
        android.util.Log.d("DevicePolicyPlugin", "Context package name: ${context.packageName}")
        android.util.Log.d("DevicePolicyPlugin", "Admin component: $adminComponentName")
        
        when (call.method) {
            "lockDevice" -> {
                android.util.Log.d("DevicePolicyPlugin", "Lock device requested")
                val deviceOwnerStatus = isDeviceOwner()
                android.util.Log.d("DevicePolicyPlugin", "Device owner check result: $deviceOwnerStatus")
                
                if (deviceOwnerStatus) {
                    android.util.Log.d("DevicePolicyPlugin", "Device owner check PASSED, calling lockDevice")
                    lockDevice(result)
                } else {
                    android.util.Log.d("DevicePolicyPlugin", "Device owner check FAILED")
                    android.util.Log.d("DevicePolicyPlugin", "DevicePolicyManager.isDeviceOwnerApp returned false")
                    result.error("NOT_DEVICE_OWNER", "App is not device owner", null)
                }
            }
            "wipeData" -> {
                android.util.Log.d("DevicePolicyPlugin", "Wipe data requested")
                if (isDeviceOwner()) {
                    wipeData(result)
                } else {
                    result.error("NOT_DEVICE_OWNER", "App is not device owner", null)
                }
            }
            "enableKioskMode" -> {
                android.util.Log.d("DevicePolicyPlugin", "Enable kiosk mode requested")
                if (isDeviceOwner()) {
                    enableKioskMode(result)
                } else {
                    result.error("NOT_DEVICE_OWNER", "App is not device owner", null)
                }
            }
            "disableKioskMode" -> {
                android.util.Log.d("DevicePolicyPlugin", "Disable kiosk mode requested")
                if (isDeviceOwner()) {
                    disableKioskMode(result)
                } else {
                    result.error("NOT_DEVICE_OWNER", "App is not device owner", null)
                }
            }
            "isDeviceOwner" -> {
                android.util.Log.d("DevicePolicyPlugin", "isDeviceOwner method called")
                val isOwner = isDeviceOwner()
                android.util.Log.d("DevicePolicyPlugin", "isDeviceOwner result: $isOwner")
                result.success(isOwner)
            }
            "requestDeviceOwner" -> {
                android.util.Log.d("DevicePolicyPlugin", "requestDeviceOwner method called")
                requestDeviceOwner(result)
            }
            else -> {
                android.util.Log.d("DevicePolicyPlugin", "Unknown method: ${call.method}")
                result.notImplemented()
            }
        }
    }

    private fun isDeviceOwner(): Boolean {
        android.util.Log.d("DevicePolicyPlugin", "=== isDeviceOwner() called ===")
        android.util.Log.d("DevicePolicyPlugin", "Build.VERSION.SDK_INT: ${Build.VERSION.SDK_INT}")
        android.util.Log.d("DevicePolicyPlugin", "LOLLIPOP: ${Build.VERSION_CODES.LOLLIPOP}")
        
        val isOwner = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            android.util.Log.d("DevicePolicyPlugin", "API level supported, checking device owner")
            val result = devicePolicyManager.isDeviceOwnerApp(context.packageName)
            android.util.Log.d("DevicePolicyPlugin", "devicePolicyManager.isDeviceOwnerApp(${context.packageName}) returned: $result")
            result
        } else {
            android.util.Log.d("DevicePolicyPlugin", "API level not supported")
            false
        }
        
        android.util.Log.d("DevicePolicyPlugin", "Final isDeviceOwner result: $isOwner")
        return isOwner
    }

    private fun lockDevice(result: Result) {
        try {
            android.util.Log.d("DevicePolicyPlugin", "lockDevice() executing...")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                android.util.Log.d("DevicePolicyPlugin", "Calling devicePolicyManager.lockNow()")
                devicePolicyManager.lockNow()
                android.util.Log.d("DevicePolicyPlugin", "lockNow() called successfully")
                result.success(true)
            } else {
                android.util.Log.d("DevicePolicyPlugin", "API level not supported")
                result.error("API_LEVEL", "API level not supported", null)
            }
        } catch (e: Exception) {
            android.util.Log.e("DevicePolicyPlugin", "Error in lockDevice: ${e.message}", e)
            result.error("LOCK_ERROR", e.message, null)
        }
    }

    private fun wipeData(result: Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                devicePolicyManager.wipeData(0)
                result.success(true)
            } else {
                result.error("API_LEVEL", "API level not supported", null)
            }
        } catch (e: Exception) {
            result.error("WIPE_ERROR", e.message, null)
        }
    }

    private fun enableKioskMode(result: Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                // Set app restrictions for kiosk mode
                val restrictions = Bundle().apply {
                    putBoolean("no_safe_boot", true)
                    putBoolean("no_factory_reset", true)
                    putBoolean("no_add_user", true)
                    putBoolean("no_install_apps", true)
                    putBoolean("no_uninstall_apps", true)
                }
                
                devicePolicyManager.setApplicationRestrictions(adminComponentName, context.packageName, restrictions)
                
                // Set lock task features
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    devicePolicyManager.setLockTaskFeatures(adminComponentName, 
                        DevicePolicyManager.LOCK_TASK_FEATURE_NONE)
                }
                
                result.success(true)
            } else {
                result.error("API_LEVEL", "API level not supported", null)
            }
        } catch (e: Exception) {
            result.error("KIOSK_ERROR", e.message, null)
        }
    }

    private fun disableKioskMode(result: Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                // Remove app restrictions
                devicePolicyManager.setApplicationRestrictions(adminComponentName, context.packageName, Bundle())
                
                // Clear lock task features
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    devicePolicyManager.setLockTaskFeatures(adminComponentName, 
                        DevicePolicyManager.LOCK_TASK_FEATURE_NONE)
                }
                
                result.success(true)
            } else {
                result.error("API_LEVEL", "API level not supported", null)
            }
        } catch (e: Exception) {
            result.error("KIOSK_DISABLE_ERROR", e.message, null)
        }
    }

    private fun requestDeviceOwner(result: Result) {
        // For now, we'll just return success since we can't easily handle the activity result
        // In a production app, you would need to implement a more sophisticated approach
        // such as using a custom activity or handling the result through the MainActivity
        result.success(true)
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
