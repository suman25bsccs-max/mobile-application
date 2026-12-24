import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/main_shell.dart';
import 'services/leak_alert_controller.dart';

void main() {
  runApp(const LeakAlertApp());
}

class LeakAlertApp extends StatefulWidget {
  const LeakAlertApp({super.key});

  @override
  State<LeakAlertApp> createState() => _LeakAlertAppState();
}

class _LeakAlertAppState extends State<LeakAlertApp> {
  final LeakAlertController _controller = LeakAlertController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _controller.settings.darkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: MainShell(controller: _controller),
        );
      },
    );
  }
}
