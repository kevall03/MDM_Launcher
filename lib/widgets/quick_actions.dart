import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/launcher_provider.dart';
import '../services/device_policy_service.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          QuickActionButton(
            icon: Icons.lock,
            label: 'Lock',
            color: Colors.blue,
            onTap: () => _lockDevice(context),
          ),
          QuickActionButton(
            icon: Icons.refresh,
            label: 'Refresh',
            color: Colors.green,
            onTap: () => _refreshApps(context),
          ),
          QuickActionButton(
            icon: Icons.security,
            label: 'Admin',
            color: Colors.orange,
            onTap: () => _requestAdmin(context),
          ),
          QuickActionButton(
            icon: Icons.info,
            label: 'Status',
            color: Colors.purple,
            onTap: () => _showStatus(context),
          ),
        ],
      ),
    );
  }

  Future<void> _lockDevice(BuildContext context) async {
    try {
      print('DEBUG: QuickActions._lockDevice() called');
      final success = await DevicePolicyService.lockDevice();
      print('DEBUG: QuickActions._lockDevice() result: $success');

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device locked successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to lock device'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('DEBUG: QuickActions._lockDevice() error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _refreshApps(BuildContext context) {
    context.read<LauncherProvider>().refreshApps();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Apps refreshed'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _requestAdmin(BuildContext context) async {
    final provider = context.read<LauncherProvider>();
    if (provider.isDeviceOwner) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Already have device owner privileges'),
          backgroundColor: Colors.blue,
        ),
      );
      return;
    }

    await provider.requestDeviceOwner();
  }

  void _showStatus(BuildContext context) {
    final provider = context.read<LauncherProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Device Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusRow(
              'Device Owner',
              provider.isDeviceOwner ? 'Yes' : 'No',
            ),
            _buildStatusRow(
              'Initialized',
              provider.isInitialized ? 'Yes' : 'No',
            ),
            _buildStatusRow(
              'Apps Loaded',
              provider.installedApps.length.toString(),
            ),
            _buildStatusRow('Loading', provider.isLoading ? 'Yes' : 'No'),
            if (provider.errorMessage != null)
              _buildStatusRow('Error', provider.errorMessage!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
