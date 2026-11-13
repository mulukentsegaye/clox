import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/course_model.dart';
import '../state/tracker_controller.dart';
import 'course_detail_view.dart';
import 'widgets/add_course_dialog.dart';
import 'widgets/course_card.dart';
import 'widgets/pressable_scale.dart';

class DashboardView extends StatefulWidget {
  final TrackerController controller;

  const DashboardView({super.key, required this.controller});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Future<void> _showAddCourseDialog() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const AddCourseDialog(),
    );

    if (result != null) {
      await widget.controller.addCourse(
        name: result['name'] as String,
        code: result['code'] as String?,
        initialChapters: result['chapters'] as int? ?? 0,
      );
    }
  }

  void _confirmDeleteCourse(CourseModel course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: Text(
          'Delete Course',
          style: AppTheme.displayStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.errorRed),
        ),
        content: Text(
          'Are you sure you want to delete "${course.name}"? All associated chapters and tasks will be removed.',
          style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
              foregroundColor: AppTheme.alabaster,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.controller.deleteCourse(course.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showStorageInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 2,
                color: AppTheme.border,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.save_outlined,
                  color: AppTheme.emerald,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Saved on Device',
                  style: AppTheme.displayStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'All your courses, chapters, and tasks are stored locally on your device. The app is completely private and works offline without internet or account sign-in.',
              style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWidgetInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 2,
                color: AppTheme.border,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.widgets_outlined,
                  color: AppTheme.emerald,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Home Screen Widget',
                  style: AppTheme.displayStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Add the Clox widget to your Android home screen to view your most urgent upcoming deliverables and countdowns at a glance without opening the app.',
              style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HOW TO PIN TO HOME SCREEN:',
                    style: AppTheme.monoStyle(
                      color: AppTheme.emerald,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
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
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.emerald,
                      side: const BorderSide(color: AppTheme.emerald),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 16),
                    label: const Text('Sync Now'),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(ctx);
                      await widget.controller.syncWidget();
                      navigator.pop();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Widget data synchronized!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final courses = widget.controller.courses;
        final isLoading = widget.controller.isLoading;
        final totalUrgent = widget.controller.totalUrgentTasks;
        final avgProgress = widget.controller.averageProgress;

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              color: AppTheme.emerald,
              backgroundColor: AppTheme.surfaceElevated,
              onRefresh: () => widget.controller.loadCourses(),
              child: CustomScrollView(
                slivers: [
                  // Header & Telemetry Strip
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // App Title Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.emerald,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'STUDENT TRACKER',
                                        style: AppTheme.monoStyle(
                                          color: AppTheme.emerald,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Courses',
                                    style: AppTheme.displayStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              // Widget & Offline Quick Access Pills
                              Row(
                                children: [
                                  PressableScale(
                                    onTap: _showWidgetInfo,
                                    pressedScale: 0.94,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceElevated,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: AppTheme.border),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.widgets_outlined, size: 12, color: AppTheme.emerald),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Widget',
                                            style: AppTheme.bodyStyle(
                                              color: AppTheme.emerald,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  PressableScale(
                                    onTap: _showStorageInfo,
                                    pressedScale: 0.94,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceElevated,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: AppTheme.border),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.offline_pin_outlined, size: 12, color: AppTheme.emerald),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Offline',
                                            style: AppTheme.bodyStyle(
                                              color: AppTheme.emerald,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Summary Stats HUD
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.border),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildTelemetryBlock(
                                    tag: 'COURSES',
                                    value: courses.length.toString(),
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildTelemetryBlock(
                                    tag: 'AVG PROGRESS',
                                    value: '${avgProgress.toStringAsFixed(0)}%',
                                    valueColor: AppTheme.emerald,
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildTelemetryBlock(
                                    tag: 'DUE SOON',
                                    value: totalUrgent.toString(),
                                    valueColor: totalUrgent > 0 ? AppTheme.emerald : AppTheme.alabaster,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Section Header
                          Text(
                            'My Courses (${courses.length})',
                            style: AppTheme.bodyStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Course List or Empty State
                  if (isLoading && courses.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.emerald,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  else if (courses.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.school_outlined, size: 40, color: AppTheme.subtleText),
                              const SizedBox(height: 12),
                              Text(
                                'No courses yet',
                                style: AppTheme.displayStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Add your courses to start tracking chapters and deadlines.',
                                textAlign: TextAlign.center,
                                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
                              ),
                              const SizedBox(height: 18),
                              OutlinedButton(
                                onPressed: _showAddCourseDialog,
                                child: const Text('Add Course'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final course = courses[index];
                            return CourseCard(
                              course: course,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (ctx) => CourseDetailView(
                                      courseId: course.id,
                                      controller: widget.controller,
                                    ),
                                  ),
                                );
                              },
                              onDelete: () => _confirmDeleteCourse(course),
                            );
                          },
                          childCount: courses.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          floatingActionButton: PressableScale(
            pressedScale: 0.90,
            child: FloatingActionButton(
              onPressed: _showAddCourseDialog,
              tooltip: 'Add Course',
              child: const Icon(Icons.add, size: 22),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTelemetryBlock({
    required String tag,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tag,
          style: AppTheme.monoStyle(
            color: AppTheme.subtleText,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTheme.monoStyle(
              color: valueColor ?? AppTheme.alabaster,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
