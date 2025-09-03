# MDM Launcher - Flutter Device Policy Controller

A Flutter-based launcher application that replaces the default Android home screen and provides device policy control capabilities through REST API integration.

## Features

- **Launcher Functionality**: Replaces default Android home screen with custom app grid
- **Device Policy Control**: Lock device, wipe data, enable/disable kiosk mode
- **REST API Integration**: Polls server every 10 seconds for remote commands
- **Device Owner Management**: Requests and manages device admin privileges
- **Modern UI**: Clean, dark-themed interface with Material Design 3

## Supported Commands

The app responds to the following REST API commands:

```json
{ "command": "LOCK" }           // Lock the device
{ "command": "WIPE" }           // Wipe all device data
{ "command": "KIOSK_ON" }       // Enable kiosk mode
{ "command": "KIOSK_OFF" }      // Disable kiosk mode
```

## Prerequisites

- Flutter SDK 3.8.1 or higher
- Android SDK with API level 21+ (Android 5.0+)
- Android device or emulator for testing
- MDM server with REST API endpoints

## Installation & Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd mdm_launcher
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure API Endpoints

Edit `lib/services/api_service.dart` and update the following constants:

```dart
static const String _baseUrl = 'https://your-mdm-server.com/api';
static const String _commandsEndpoint = '/commands';
static const String _statusEndpoint = '/status';
```

### 4. Build and Install

```bash
# For debug build
flutter run

# For release build
flutter build apk --release
```

## Android Configuration

### 1. Device Admin Permissions

The app requires the following permissions in `android/app/src/main/AndroidManifest.xml`:

- `BIND_DEVICE_ADMIN`
- `MANAGE_DEVICE_ADMINS`
- `WRITE_SECURE_SETTINGS`
- `SYSTEM_ALERT_WINDOW`
- `INTERNET`
- `ACCESS_NETWORK_STATE`

### 2. Launcher Intent Filters

The app is configured as a launcher with both `MAIN` and `HOME` intent filters to replace the default home screen.

### 3. Device Admin Receiver

The app includes a custom `DeviceAdminReceiver` that handles device policy events and requests.

## Usage

### 1. First Launch

1. Install the app on your Android device
2. Grant device admin privileges when prompted
3. Set as default launcher if prompted
4. Configure your MDM server URL in settings

### 2. Device Owner Setup

For full device policy control, the app needs device owner privileges:

1. Go to Settings > Security > Device Administrators
2. Enable MDM Launcher
3. Use the "Admin" quick action button to request device owner status

### 3. Remote Control

Once configured, the app will:
- Poll your MDM server every 10 seconds for commands
- Execute received commands automatically
- Send status updates back to the server
- Handle errors gracefully with user feedback

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── providers/
│   └── launcher_provider.dart # State management
├── screens/
│   ├── launcher_screen.dart  # Main launcher interface
│   └── settings_screen.dart  # Configuration screen
├── services/
│   ├── api_service.dart      # REST API communication
│   ├── command_handler.dart  # Command processing
│   └── device_policy_service.dart # Native Android integration
└── widgets/
    ├── app_grid.dart         # App grid display
    ├── quick_actions.dart    # Quick action buttons
    └── status_bar.dart       # Status information bar
```

## API Integration

### Command Endpoint

**GET** `/api/commands`

Returns a list of commands to execute:

```json
[
  {
    "command": "LOCK",
    "id": "cmd_123",
    "timestamp": "2024-01-01T12:00:00Z"
  }
]
```

### Status Endpoint

**POST** `/api/status`

Sends command execution results:

```json
{
  "deviceId": "device_123",
  "status": "LOCKED",
  "details": {
    "command": "LOCK",
    "commandId": "cmd_123",
    "success": true,
    "errorMessage": null
  },
  "timestamp": "2024-01-01T12:00:01Z"
}
```

## Customization

### 1. App Grid Layout

Modify `lib/widgets/app_grid.dart` to change:
- Grid columns (currently 4)
- App icon size and spacing
- Visual styling and colors

### 2. Quick Actions

Edit `lib/widgets/quick_actions.dart` to add/remove:
- Lock device
- Refresh apps
- Request admin privileges
- Show device status

### 3. Status Bar

Customize `lib/widgets/status_bar.dart` for:
- Time format
- Battery indicator
- Signal strength display
- Connectivity status

## Troubleshooting

### Common Issues

1. **Device Admin Not Working**
   - Ensure app has required permissions
   - Check if device supports device admin policies
   - Verify Android API level compatibility

2. **API Connection Failed**
   - Check network connectivity
   - Verify server URL and endpoints
   - Ensure proper authentication tokens

3. **App Not Launching**
   - Check if set as default launcher
   - Verify app permissions
   - Clear app data and reinstall

### Debug Mode

Enable debug logging by running:

```bash
flutter run --debug
```

Check console output for detailed error messages and API communication logs.

## Security Considerations

- The app requires device admin privileges for policy control
- All API communication should use HTTPS
- Implement proper authentication (JWT tokens, API keys)
- Consider certificate pinning for production use
- Regular security updates and vulnerability assessments

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review Android device policy documentation

## Changelog

### Version 1.0.0
- Initial release
- Basic launcher functionality
- Device policy control
- REST API integration
- Modern Material Design 3 UI
