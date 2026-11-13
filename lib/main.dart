import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'services/local_tracker_service.dart';
import 'state/tracker_controller.dart';
import 'views/dashboard_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 100% offline local tracker repository & state controller
  final repository = LocalTrackerService();
  final controller = TrackerController(repository: repository);

  runApp(STrackerApp(controller: controller));
}

class STrackerApp extends StatefulWidget {
  final TrackerController controller;

  const STrackerApp({super.key, required this.controller});

  @override
  State<STrackerApp> createState() => _STrackerAppState();
}

class _STrackerAppState extends State<STrackerApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) {
      widget.controller.syncWidget();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clox',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.darkTheme,
      home: DashboardView(controller: widget.controller),
    );
  }
}
