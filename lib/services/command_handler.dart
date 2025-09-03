import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'device_policy_service.dart';
import 'api_service.dart';

class CommandHandler {
  final ApiService _apiService;
  StreamSubscription<Command>? _commandSubscription;

  CommandHandler(this._apiService) {
    _commandSubscription = _apiService.commandStream.listen(_handleCommand);
  }

  /// Handle incoming commands from the API
  Future<void> _handleCommand(Command command) async {
    print('Processing command: ${command.command}');

    try {
      bool success = false;
      String status = 'FAILED';
      String? errorMessage;

      switch (command.command.toUpperCase()) {
        case 'LOCK':
          success = await DevicePolicyService.lockDevice();
          status = success ? 'LOCKED' : 'FAILED';
          break;

        case 'WIPE':
          success = await DevicePolicyService.wipeData();
          status = success ? 'WIPE_INITIATED' : 'FAILED';
          break;

        case 'KIOSK_ON':
          success = await DevicePolicyService.enableKioskMode();
          status = success ? 'KIOSK_ENABLED' : 'FAILED';
          break;

        case 'KIOSK_OFF':
          success = await DevicePolicyService.disableKioskMode();
          status = success ? 'KIOSK_DISABLED' : 'FAILED';
          break;

        default:
          errorMessage = 'Unknown command: ${command.command}';
          status = 'UNKNOWN_COMMAND';
          break;
      }

      // Send status update to server
      await _sendCommandResult(command, success, status, errorMessage);

      if (success) {
        print('Command ${command.command} executed successfully');
      } else {
        print('Command ${command.command} failed: $errorMessage');
      }
    } catch (e) {
      print('Error handling command ${command.command}: $e');
      await _sendCommandResult(command, false, 'ERROR', e.toString());
    }
  }

  /// Send command execution result to the server
  Future<void> _sendCommandResult(
    Command command,
    bool success,
    String status,
    String? errorMessage,
  ) async {
    try {
      final deviceId = await _getDeviceId();
      final details = <String, dynamic>{
        'command': command.command,
        'commandId': command.id,
        'success': success,
        'errorMessage': errorMessage,
      };

      final deviceStatus = DeviceStatus(
        deviceId: deviceId,
        status: status,
        details: details,
      );

      await _apiService.sendStatus(deviceStatus);
    } catch (e) {
      print('Error sending command result: $e');
    }
  }

  /// Get or generate a unique device ID
  Future<String> _getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('device_id');

    if (deviceId == null) {
      // Generate a new device ID if none exists
      deviceId =
          'device_${DateTime.now().millisecondsSinceEpoch}_${(1000 + (DateTime.now().millisecondsSinceEpoch % 9000))}';
      await prefs.setString('device_id', deviceId);
    }

    return deviceId;
  }

  /// Dispose resources
  void dispose() {
    _commandSubscription?.cancel();
  }
}
