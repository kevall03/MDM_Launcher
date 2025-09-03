import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/device_policy_service.dart';
import '../services/api_service.dart';
import '../services/command_handler.dart';

class LauncherProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  CommandHandler? _commandHandler;

  bool _isDeviceOwner = false;
  bool _isInitialized = false;
  List<AppInfo> _installedApps = [];
  bool _isLoading = false;
  String? _errorMessage;

  bool get isDeviceOwner => _isDeviceOwner;
  bool get isInitialized => _isInitialized;
  List<AppInfo> get installedApps => _installedApps;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize the launcher
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    print('DEBUG: LauncherProvider.initialize() called');
    _setLoading(true);
    
    try {
      // Check device owner status
      print('DEBUG: Checking device owner status...');
      _isDeviceOwner = await DevicePolicyService.isDeviceOwner();
      print('DEBUG: Device owner status: $_isDeviceOwner');
      
      // Start API polling if device owner
      if (_isDeviceOwner) {
        print('DEBUG: Device owner confirmed, starting API polling');
        _apiService.startPolling();
        _commandHandler = CommandHandler(_apiService);
      } else {
        print('DEBUG: Not device owner, API polling not started');
      }
      
      // Load installed apps
      print('DEBUG: Loading installed apps...');
      await _loadInstalledApps();
      
      _isInitialized = true;
      _errorMessage = null;
      print('DEBUG: Launcher initialization completed successfully');
    } catch (e) {
      _errorMessage = 'Initialization failed: $e';
      print('DEBUG: Launcher initialization error: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load list of installed applications
  Future<void> _loadInstalledApps() async {
    try {
      // This would typically use package_info_plus or similar to get app list
      // For now, we'll create a mock list
      _installedApps = [
        AppInfo(
          packageName: 'com.android.settings',
          appName: 'Settings',
          icon: Icons.settings,
          isSystemApp: true,
        ),
        AppInfo(
          packageName: 'com.android.camera',
          appName: 'Camera',
          icon: Icons.camera_alt,
          isSystemApp: true,
        ),
        AppInfo(
          packageName: 'com.android.gallery',
          appName: 'Gallery',
          icon: Icons.photo_library,
          isSystemApp: true,
        ),
        AppInfo(
          packageName: 'com.android.calculator',
          appName: 'Calculator',
          icon: Icons.calculate,
          isSystemApp: true,
        ),
      ];

      notifyListeners();
    } catch (e) {
      print('Error loading installed apps: $e');
      _errorMessage = 'Failed to load apps: $e';
    }
  }

  /// Refresh the list of installed applications
  Future<void> refreshApps() async {
    await _loadInstalledApps();
  }

  /// Request device owner privileges
  Future<void> requestDeviceOwner() async {
    try {
      _setLoading(true);
      final success = await DevicePolicyService.requestDeviceOwner();

      if (success) {
        _isDeviceOwner = true;
        _apiService.startPolling();
        _commandHandler = CommandHandler(_apiService);
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to obtain device owner privileges';
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error requesting device owner: $e';
      print('Error requesting device owner: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Open device settings
  void openSettings() {
    // This would typically launch the device settings
    print('Opening device settings');
  }

  /// Launch an application
  Future<void> launchApp(String packageName) async {
    try {
      // This would typically use url_launcher or similar to launch apps
      print('Launching app: $packageName');
    } catch (e) {
      _errorMessage = 'Failed to launch app: $e';
      notifyListeners();
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _commandHandler?.dispose();
    _apiService.dispose();
    super.dispose();
  }
}

/// Represents an installed application
class AppInfo {
  final String packageName;
  final String appName;
  final IconData icon;
  final bool isSystemApp;

  AppInfo({
    required this.packageName,
    required this.appName,
    required this.icon,
    this.isSystemApp = false,
  });
}
