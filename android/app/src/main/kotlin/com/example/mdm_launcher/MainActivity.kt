package com.example.mdm_launcher

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    
    private lateinit var devicePolicyPlugin: DevicePolicyPlugin
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        devicePolicyPlugin = DevicePolicyPlugin()
        flutterEngine.plugins.add(devicePolicyPlugin)
    }
}
