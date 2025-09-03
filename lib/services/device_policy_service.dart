import 'package:flutter/services.dart';

class DevicePolicyService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.mdm_launcher/device_policy',
  );

  /// Check if the app has device owner privileges
  static Future<bool> isDeviceOwner() async {
    try {
      print('DEBUG: DevicePolicyService.isDeviceOwner() called');
      final bool result = await _channel.invokeMethod('isDeviceOwner');
      print('DEBUG: DevicePolicyService.isDeviceOwner() result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.isDeviceOwner() PlatformException: ${e.code} - ${e.message}');
      print('Error checking device owner status: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.isDeviceOwner() general error: $e');
      return false;
    }
  }

  /// Request device owner privileges
  static Future<bool> requestDeviceOwner() async {
    try {
      print('DEBUG: DevicePolicyService.requestDeviceOwner() called');
      final bool result = await _channel.invokeMethod('requestDeviceOwner');
      print('DEBUG: DevicePolicyService.requestDeviceOwner() result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.requestDeviceOwner() PlatformException: ${e.code} - ${e.message}');
      print('Error requesting device owner: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.requestDeviceOwner() general error: $e');
      return false;
    }
  }

  /// Lock the device
  static Future<bool> lockDevice() async {
    try {
      print('DEBUG: DevicePolicyService.lockDevice() called');
      print('DEBUG: About to invoke native method: lockDevice');
      final bool result = await _channel.invokeMethod('lockDevice');
      print('DEBUG: DevicePolicyService.lockDevice() native result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.lockDevice() PlatformException: ${e.code} - ${e.message}');
      print('DEBUG: PlatformException details: ${e.details}');
      print('Error locking device: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.lockDevice() general error: $e');
      print('DEBUG: Error type: ${e.runtimeType}');
      return false;
    }
  }

  /// Wipe all data from the device
  static Future<bool> wipeData() async {
    try {
      print('DEBUG: DevicePolicyService.wipeData() called');
      final bool result = await _channel.invokeMethod('wipeData');
      print('DEBUG: DevicePolicyService.wipeData() result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.wipeData() PlatformException: ${e.code} - ${e.message}');
      print('Error wiping data: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.wipeData() general error: $e');
      return false;
    }
  }

  /// Enable kiosk mode
  static Future<bool> enableKioskMode() async {
    try {
      print('DEBUG: DevicePolicyService.enableKioskMode() called');
      final bool result = await _channel.invokeMethod('enableKioskMode');
      print('DEBUG: DevicePolicyService.enableKioskMode() result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.enableKioskMode() PlatformException: ${e.code} - ${e.message}');
      print('Error enabling kiosk mode: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.enableKioskMode() general error: $e');
      return false;
    }
  }

  /// Disable kiosk mode
  static Future<bool> disableKioskMode() async {
    try {
      print('DEBUG: DevicePolicyService.disableKioskMode() called');
      final bool result = await _channel.invokeMethod('disableKioskMode');
      print('DEBUG: DevicePolicyService.disableKioskMode() result: $result');
      return result;
    } on PlatformException catch (e) {
      print('DEBUG: DevicePolicyService.disableKioskMode() PlatformException: ${e.code} - ${e.message}');
      print('Error disabling kiosk mode: ${e.message}');
      return false;
    } catch (e) {
      print('DEBUG: DevicePolicyService.disableKioskMode() general error: $e');
      return false;
    }
  }
}
