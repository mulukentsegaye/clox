import 'package:flutter/material.dart';
import 'core/supabase_config.dart';
import 'core/theme.dart';
import 'services/supabase_service.dart';
import 'state/tracker_controller.dart';
import 'views/dashboard_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Supabase if credentials are provided
  await SupabaseConfig.initialize();

  // Initialize service repository & state controller
  final repository = SupabaseTrackerService();
  final controller = TrackerController(repository: repository);

  runApp(STrackerApp(controller: controller));
}

class STrackerApp extends StatelessWidget {
  final TrackerController controller;

  const STrackerApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'S-Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.darkTheme,
      home: DashboardView(controller: controller),
    );
  }
}
