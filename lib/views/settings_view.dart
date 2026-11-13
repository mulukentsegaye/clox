import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../state/tracker_controller.dart';
import 'widgets/pressable_scale.dart';

class SettingsView extends StatefulWidget {
  final TrackerController controller;

  const SettingsView({super.key, required this.controller});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  // ---------------------------------------------------------------------------
  // Export Data Dialog
  // ---------------------------------------------------------------------------
  Future<void> _exportData() async {
    final messenger = ScaffoldMessenger.of(context);
    final jsonString = await widget.controller.exportBackupJson();
    final bytes = utf8.encode(jsonString).length;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppTheme.border),
          ),
          title: Row(
            children: [
              const Icon(Icons.file_download_outlined, color: AppTheme.emerald, size: 20),
              const SizedBox(width: 8),
              Text(
                'EXPORT BACKUP',
                style: AppTheme.monoStyle(
                  color: AppTheme.emerald,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Complete local snapshot containing all courses, chapters, and deadlines (${(bytes / 1024).toStringAsFixed(1)} KB).',
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                height: 140,
                width: double.maxFinite,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.border),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    jsonString,
                    style: AppTheme.monoStyle(
                      fontSize: 11,
                      color: AppTheme.alabaster,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy JSON'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: jsonString));
                if (ctx.mounted) Navigator.of(ctx).pop();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Backup JSON copied to clipboard!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Import Data Dialog
  // ---------------------------------------------------------------------------
  Future<void> _importData() async {
    final textController = TextEditingController();
    bool replaceAll = false;
    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppTheme.border),
              ),
              title: Row(
                children: [
                  const Icon(Icons.file_upload_outlined, color: AppTheme.emerald, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'RESTORE BACKUP',
                    style: AppTheme.monoStyle(
                      color: AppTheme.emerald,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paste valid Clox JSON backup data below to restore your courses and progress.',
                      style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: textController,
                      maxLines: 6,
                      style: AppTheme.monoStyle(fontSize: 11, color: AppTheme.alabaster),
                      decoration: const InputDecoration(
                        hintText: '[{"id": "c-1", "name": "...", ...}]',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: replaceAll,
                          activeColor: AppTheme.emerald,
                          checkColor: AppTheme.darkBg,
                          onChanged: (val) {
                            setDialogState(() {
                              replaceAll = val ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                replaceAll = !replaceAll;
                              });
                            },
                            child: Text(
                              'Overwrite all existing data (uncheck to merge)',
                              style: AppTheme.bodyStyle(fontSize: 12, color: AppTheme.alabaster),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final raw = textController.text.trim();
                    if (raw.isEmpty) return;

                    try {
                      final count = await widget.controller.importBackupJson(
                        raw,
                        replaceAll: replaceAll,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Successfully imported $count courses!'),
                          backgroundColor: AppTheme.surfaceElevated,
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Invalid backup JSON: $e'),
                          backgroundColor: AppTheme.errorSurface,
                        ),
                      );
                    }
                  },
                  child: const Text('Import'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Wipe All Data Dialog
  // ---------------------------------------------------------------------------
  Future<void> _confirmWipeData() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppTheme.errorRed),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.errorRed, size: 22),
              const SizedBox(width: 8),
              Text(
                'WIPE ALL DATA',
                style: AppTheme.monoStyle(
                  color: AppTheme.errorRed,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          content: Text(
            'This will permanently delete all enrolled courses, syllabus chapters, and deadline deliverables from this device.\n\nThis action cannot be undone.',
            style: AppTheme.bodyStyle(color: AppTheme.alabaster, fontSize: 13, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete Everything'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.controller.clearAllData();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('All local courses and data have been wiped.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Widget Info Dialog
  // ---------------------------------------------------------------------------
  void _showWidgetGuide() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: Row(
          children: [
            const Icon(Icons.widgets_outlined, color: AppTheme.emerald, size: 20),
            const SizedBox(width: 8),
            Text(
              'HOME SCREEN WIDGET',
              style: AppTheme.monoStyle(
                color: AppTheme.emerald,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add the Clox widget to your Android home screen to view countdowns at a glance without opening the app.',
              style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('1. Go to your phone\'s Home Screen.', style: AppTheme.bodyStyle(fontSize: 12, color: AppTheme.alabaster)),
                  const SizedBox(height: 4),
                  Text('2. Touch & hold any empty space on the screen.', style: AppTheme.bodyStyle(fontSize: 12, color: AppTheme.alabaster)),
                  const SizedBox(height: 4),
                  Text('3. Tap "Widgets" and find "Clox".', style: AppTheme.bodyStyle(fontSize: 12, color: AppTheme.alabaster)),
                  const SizedBox(height: 4),
                  Text('4. Drag "Upcoming Deliverables" to your screen.', style: AppTheme.bodyStyle(fontSize: 12, color: AppTheme.alabaster)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.sync_rounded, size: 16),
            label: const Text('Sync Now'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(ctx).pop();
              await widget.controller.syncWidget();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Widget telemetry synchronized!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final totalCourses = widget.controller.totalCourses;
        final totalUrgent = widget.controller.totalUrgentTasks;
        final urgencyDays = widget.controller.urgencyDays;
        final sortOption = widget.controller.sortOption;
        final compactView = widget.controller.compactView;
        final defaultChapters = widget.controller.defaultChapters;

        // Count chapters & tasks
        int totalChapters = 0;
        int completedChapters = 0;
        int totalTasks = 0;
        for (final c in widget.controller.courses) {
          totalChapters += c.totalChapters;
          completedChapters += c.completedChapters;
          totalTasks += c.tasks.length;
        }

        return Scaffold(
          backgroundColor: AppTheme.darkBg,
          appBar: AppBar(
            backgroundColor: AppTheme.darkBg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.alabaster),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SETTINGS',
                  style: AppTheme.monoStyle(
                    color: AppTheme.emerald,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  '// Preferences & Telemetry',
                  style: AppTheme.monoStyle(
                    color: AppTheme.subtleText,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: [
              // ---------------------------------------------------------------
              // SECTION 1: ACADEMIC PREFERENCES
              // ---------------------------------------------------------------
              _buildSectionHeader('ACADEMIC & DEADLINES'),
              const SizedBox(height: 8),

              // Urgency Horizon
              _buildSettingTile(
                icon: Icons.timer_outlined,
                title: 'Urgent Deadline Horizon',
                subtitle: 'Tasks due within $urgencyDays ${urgencyDays == 1 ? "day" : "days"} are flagged as "Due soon" (Currently: $totalUrgent)',
                trailing: DropdownButton<int>(
                  value: urgencyDays,
                  dropdownColor: AppTheme.surfaceElevated,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.arrow_drop_down, color: AppTheme.emerald),
                  style: AppTheme.monoStyle(color: AppTheme.emerald, fontSize: 12, fontWeight: FontWeight.w700),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1 Day')),
                    DropdownMenuItem(value: 2, child: Text('2 Days')),
                    DropdownMenuItem(value: 3, child: Text('3 Days (Default)')),
                    DropdownMenuItem(value: 5, child: Text('5 Days')),
                    DropdownMenuItem(value: 7, child: Text('7 Days')),
                  ],
                  onChanged: (val) {
                    if (val != null) widget.controller.setUrgencyDays(val);
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Course Sort Order
              _buildSettingTile(
                icon: Icons.sort_rounded,
                title: 'Sort Courses By',
                subtitle: sortOption.label,
                trailing: DropdownButton<CourseSortOption>(
                  value: sortOption,
                  dropdownColor: AppTheme.surfaceElevated,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.arrow_drop_down, color: AppTheme.emerald),
                  style: AppTheme.monoStyle(color: AppTheme.emerald, fontSize: 12, fontWeight: FontWeight.w700),
                  items: CourseSortOption.values.map((opt) {
                    return DropdownMenuItem(
                      value: opt,
                      child: Text(opt.label),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) widget.controller.setSortOption(val);
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Default Chapters for New Courses
              _buildSettingTile(
                icon: Icons.format_list_numbered_rounded,
                title: 'Default Chapters Preset',
                subtitle: defaultChapters == 0
                    ? 'Start with empty syllabus (0 chapters)'
                    : 'Auto-fill $defaultChapters chapters when adding course',
                trailing: DropdownButton<int>(
                  value: defaultChapters,
                  dropdownColor: AppTheme.surfaceElevated,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.arrow_drop_down, color: AppTheme.emerald),
                  style: AppTheme.monoStyle(color: AppTheme.emerald, fontSize: 12, fontWeight: FontWeight.w700),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('0 (Empty)')),
                    DropdownMenuItem(value: 4, child: Text('4 Chapters')),
                    DropdownMenuItem(value: 6, child: Text('6 Chapters')),
                    DropdownMenuItem(value: 8, child: Text('8 Chapters')),
                    DropdownMenuItem(value: 10, child: Text('10 Chapters')),
                    DropdownMenuItem(value: 12, child: Text('12 Chapters')),
                  ],
                  onChanged: (val) {
                    if (val != null) widget.controller.setDefaultChapters(val);
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ---------------------------------------------------------------
              // SECTION 2: DISPLAY & INTERFACE
              // ---------------------------------------------------------------
              _buildSectionHeader('DISPLAY & INTERFACE'),
              const SizedBox(height: 8),

              _buildSettingTile(
                icon: Icons.view_agenda_outlined,
                title: 'Compact Cards View',
                subtitle: 'Compress course cards for high vertical information density',
                trailing: Switch(
                  value: compactView,
                  activeColor: AppTheme.emerald,
                  activeTrackColor: AppTheme.emeraldSurface,
                  inactiveThumbColor: AppTheme.mutedText,
                  inactiveTrackColor: AppTheme.surfaceElevated,
                  onChanged: (val) => widget.controller.setCompactView(val),
                ),
              ),

              const SizedBox(height: 20),

              // ---------------------------------------------------------------
              // SECTION 3: DATA & BACKUP (100% OFFLINE)
              // ---------------------------------------------------------------
              _buildSectionHeader('LOCAL DATA & BACKUP'),
              const SizedBox(height: 8),

              _buildActionTile(
                icon: Icons.file_download_outlined,
                title: 'Export Backup (JSON)',
                subtitle: 'Copy complete courses snapshot to clipboard or file',
                onTap: _exportData,
              ),

              const SizedBox(height: 8),

              _buildActionTile(
                icon: Icons.file_upload_outlined,
                title: 'Import Backup (JSON)',
                subtitle: 'Restore or merge courses from a previous JSON backup',
                onTap: _importData,
              ),

              const SizedBox(height: 8),

              _buildActionTile(
                icon: Icons.delete_forever_outlined,
                title: 'Wipe All Local Data',
                subtitle: 'Permanently delete all courses and deadlines on this device',
                iconColor: AppTheme.errorRed,
                onTap: _confirmWipeData,
              ),

              const SizedBox(height: 20),

              // ---------------------------------------------------------------
              // SECTION 4: HOME SCREEN WIDGET
              // ---------------------------------------------------------------
              _buildSectionHeader('ANDROID HOME SCREEN WIDGET'),
              const SizedBox(height: 8),

              _buildActionTile(
                icon: Icons.sync_rounded,
                title: 'Force Widget Telemetry Sync',
                subtitle: 'Instantly push latest upcoming deadlines to the Android widget',
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await widget.controller.syncWidget();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Widget telemetry synchronized!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),

              _buildActionTile(
                icon: Icons.info_outline_rounded,
                title: 'Widget Pinning Guide',
                subtitle: 'Instructions on adding the Clox widget to your home screen',
                onTap: _showWidgetGuide,
              ),

              const SizedBox(height: 20),

              // ---------------------------------------------------------------
              // SECTION 5: TELEMETRY & SYSTEM DIAGNOSTICS
              // ---------------------------------------------------------------
              _buildSectionHeader('DEVICE TELEMETRY & ABOUT'),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    _buildTelemetryRow('ENROLLED COURSES', totalCourses.toString()),
                    const Divider(color: AppTheme.border, height: 16),
                    _buildTelemetryRow('TOTAL CHAPTERS', totalChapters.toString()),
                    const Divider(color: AppTheme.border, height: 16),
                    _buildTelemetryRow('COMPLETED CHAPTERS', completedChapters.toString()),
                    const Divider(color: AppTheme.border, height: 16),
                    _buildTelemetryRow('TOTAL DELIVERABLES', totalTasks.toString()),
                    const Divider(color: AppTheme.border, height: 16),
                    _buildTelemetryRow('OFFLINE ARCHITECTURE', '100% On-Device'),
                    const Divider(color: AppTheme.border, height: 16),
                    _buildTelemetryRow('PLATFORM BUILD', 'Clox v2.6.0'),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Security & Privacy Guarantee Callout
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.emeraldSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.emeraldBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, size: 18, color: AppTheme.emerald),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Zero cloud analytics, zero account tracking, zero network dependencies. All data is stored in your device\'s private storage sandbox.',
                        style: AppTheme.bodyStyle(
                          color: AppTheme.alabaster,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTheme.monoStyle(
        color: AppTheme.subtleText,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.emerald),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.alabaster,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTheme.bodyStyle(
                    fontSize: 11,
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppTheme.emerald,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.98,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.alabaster,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.bodyStyle(
                        fontSize: 11,
                        color: AppTheme.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppTheme.subtleText),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.monoStyle(
            fontSize: 11,
            color: AppTheme.mutedText,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: AppTheme.monoStyle(
            fontSize: 12,
            color: AppTheme.emerald,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
