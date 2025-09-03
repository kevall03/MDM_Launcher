import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/launcher_provider.dart';
import 'screens/launcher_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const MDMLauncherApp());
}

class MDMLauncherApp extends StatelessWidget {
  const MDMLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LauncherProvider(),
      child: MaterialApp(
        title: 'MDM Launcher',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const LauncherScreen(),
        routes: {'/settings': (context) => const SettingsScreen()},
      ),
    );
  }
}
