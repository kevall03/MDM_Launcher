import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'https://your-mdm-server.com/api';
  static const String _commandsEndpoint = '/commands';
  static const String _statusEndpoint = '/status';
  static const Duration _pollingInterval = Duration(seconds: 10);

  Timer? _pollingTimer;
  final StreamController<Command> _commandController =
      StreamController<Command>.broadcast();

  Stream<Command> get commandStream => _commandController.stream;

  /// Start polling for commands from the server
  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollingInterval, (timer) {
      _fetchCommands();
    });
  }

  /// Stop polling for commands
  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Fetch commands from the server
  Future<void> _fetchCommands() async {
    try {
      final url = Uri.parse('$_baseUrl$_commandsEndpoint');
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${await _getAuthToken()}',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final List<dynamic> commandsJson = json.decode(response.body);
        for (final commandJson in commandsJson) {
          final command = Command.fromJson(commandJson);
          _commandController.add(command);
        }
      } else if (response.statusCode == 401) {
        // Unauthorized, try to refresh token
        await _refreshAuthToken();
      } else {
        print(
          'Error fetching commands: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error fetching commands: $e');
    }
  }

  /// Send status update to the server
  Future<bool> sendStatus(DeviceStatus status) async {
    try {
      final url = Uri.parse('$_baseUrl$_statusEndpoint');
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${await _getAuthToken()}',
            },
            body: json.encode(status.toJson()),
          )
          .timeout(const Duration(seconds: 30));

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending status: $e');
      return false;
    }
  }

  /// Get stored authentication token
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Refresh authentication token
  Future<void> _refreshAuthToken() async {
    // Implement token refresh logic here
    // This would typically involve calling a refresh endpoint
    print('Token refresh not implemented');
  }

  /// Dispose resources
  void dispose() {
    stopPolling();
    _commandController.close();
  }
}

/// Represents a command from the MDM server
class Command {
  final String command;
  final String? id;
  final Map<String, dynamic>? parameters;
  final DateTime? timestamp;

  Command({required this.command, this.id, this.parameters, this.timestamp});

  factory Command.fromJson(Map<String, dynamic> json) {
    return Command(
      command: json['command'] as String,
      id: json['id'] as String?,
      parameters: json['parameters'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'command': command,
      'id': id,
      'parameters': parameters,
      'timestamp': timestamp?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Command(command: $command, id: $id, parameters: $parameters, timestamp: $timestamp)';
  }
}

/// Represents the device status to send to the server
class DeviceStatus {
  final String deviceId;
  final String status;
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  DeviceStatus({
    required this.deviceId,
    required this.status,
    this.details,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'status': status,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
