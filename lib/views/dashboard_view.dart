import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../state/tracker_controller.dart';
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
          '// TERMINATE_MODULE',
          style: AppTheme.monoStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.errorRed),
        ),
        content: Text(
          'Purge module "${course.name}"? Associated syllabus chapters and deadline telemetries will be erased.',
          style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('[ CANCEL ]', style: AppTheme.monoStyle(color: AppTheme.mutedText, fontSize: 12)),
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
            child: Text('[ PURGE ]', style: AppTheme.monoStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showConfigInfo() {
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
                  Icons.terminal,
                  color: AppTheme.emerald,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  SupabaseConfig.isConfigured ? '// BACKEND_STATUS: CLOUD_SYNC' : '// BACKEND_STATUS: LOCAL_BUFFER',
                  style: AppTheme.monoStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              SupabaseConfig.isConfigured
                  ? 'Real-time telemetry bound to endpoint:\n${SupabaseConfig.supabaseUrl}'
                  : 'Currently operating in standalone local mode. Live Supabase database synchronization ready via "lib/core/supabase_config.dart".',
              style: AppTheme.monoStyle(color: AppTheme.mutedText, fontSize: 11, height: 1.5),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('[ ACKNOWLEDGE ]', style: AppTheme.monoStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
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
                  // High-Tech Header & Telemetry Strip
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Terminal Status Header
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
                                        'SYS_TRACKER // v2.6',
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
                                    'ACADEMICS',
                                    style: AppTheme.displayStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              // Tech Connection Status Pill
                              PressableScale(
                                onTap: _showConfigInfo,
                                pressedScale: 0.94,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceElevated,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        SupabaseConfig.isConfigured ? '[DB: SYNC]' : '[LOCAL: RUN]',
                                        style: AppTheme.monoStyle(
                                          color: SupabaseConfig.isConfigured ? AppTheme.emerald : AppTheme.warningOrange,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Technical Telemetry HUD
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
                                    tag: 'MODULES',
                                    value: courses.length.toString().padLeft(2, '0'),
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildTelemetryBlock(
                                    tag: 'AVG_PROGRESS',
                                    value: '${avgProgress.toStringAsFixed(0)}%',
                                    valueColor: AppTheme.emerald,
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildTelemetryBlock(
                                    tag: 'URGENT_TASKS',
                                    value: totalUrgent.toString().padLeft(2, '0'),
                                    valueColor: totalUrgent > 0 ? AppTheme.emerald : AppTheme.alabaster,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Section Command Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '// ENROLLED COURSES [${courses.length}]',
                                style: AppTheme.monoStyle(
                                  color: AppTheme.subtleText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              PressableScale(
                                onTap: _showAddCourseDialog,
                                pressedScale: 0.94,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.emeraldSurface,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppTheme.emeraldBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.add, size: 12, color: AppTheme.emerald),
                                      const SizedBox(width: 4),
                                      Text(
                                        'ADD COURSE',
                                        style: AppTheme.monoStyle(
                                          color: AppTheme.emerald,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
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
                    ),
                  ),

                  // Module Feed or Empty HUD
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
                              const Icon(Icons.memory, size: 36, color: AppTheme.subtleText),
                              const SizedBox(height: 12),
                              Text(
                                '// NO_MODULES_INITIALIZED',
                                style: AppTheme.monoStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Initialize your first academic subject module to begin tracking.',
                                textAlign: TextAlign.center,
                                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 12),
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: _showAddCourseDialog,
                                child: Text('[ + INITIALIZE MODULE ]', style: AppTheme.monoStyle(fontSize: 11)),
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
              tooltip: 'INITIALIZE MODULE',
              child: const Icon(Icons.add, size: 20),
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
