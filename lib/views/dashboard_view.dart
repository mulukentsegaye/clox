import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../state/tracker_controller.dart';
import 'course_detail_view.dart';
import 'widgets/add_course_dialog.dart';
import 'widgets/course_card.dart';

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
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: const Text(
          'Delete Course',
          style: TextStyle(color: AppTheme.alabaster, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Delete "${course.name}"? Chapters and deliverables will be removed.',
          style: const TextStyle(color: AppTheme.mutedText, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.controller.deleteCourse(course.id);
            },
            child: const Text('Delete', style: TextStyle(fontSize: 13)),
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
                height: 3,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  SupabaseConfig.isConfigured ? Icons.cloud_outlined : Icons.storage_outlined,
                  color: AppTheme.emerald,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  SupabaseConfig.isConfigured ? 'Supabase Connected' : 'Local Storage Mode',
                  style: const TextStyle(
                    color: AppTheme.alabaster,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              SupabaseConfig.isConfigured
                  ? 'Active backend: ${SupabaseConfig.supabaseUrl}'
                  : 'Currently operating locally with instant in-memory storage. To connect live Supabase, configure "lib/core/supabase_config.dart".',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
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
                  // App Header & Metrics
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ACADEMICS',
                                    style: TextStyle(
                                      color: AppTheme.subtleText,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'S-Tracker',
                                    style: TextStyle(
                                      color: AppTheme.alabaster,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                ],
                              ),
                              // Backend Status Pill (flat, zero shadow, neat)
                              InkWell(
                                onTap: _showConfigInfo,
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceElevated,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: SupabaseConfig.isConfigured
                                              ? AppTheme.emerald
                                              : AppTheme.warningOrange,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        SupabaseConfig.isConfigured ? 'Supabase' : 'Local',
                                        style: const TextStyle(
                                          color: AppTheme.mutedText,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Clean Flat Metric Strip (No overflow guaranteed)
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.border),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'COURSES',
                                    value: '${courses.length}',
                                  ),
                                ),
                                Container(width: 1, height: 28, color: AppTheme.border),
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'PROGRESS',
                                    value: '${avgProgress.toStringAsFixed(0)}%',
                                    valueColor: AppTheme.emerald,
                                  ),
                                ),
                                Container(width: 1, height: 28, color: AppTheme.border),
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'DUE SOON',
                                    value: '$totalUrgent',
                                    valueColor: totalUrgent > 0 ? AppTheme.emerald : AppTheme.alabaster,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Courses Section Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ENROLLED COURSES (${courses.length})',
                                style: const TextStyle(
                                  color: AppTheme.subtleText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              GestureDetector(
                                onTap: _showAddCourseDialog,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                  child: Text(
                                    '+ Add Course',
                                    style: TextStyle(
                                      color: AppTheme.emerald,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
                              const Text(
                                'No courses enrolled',
                                style: TextStyle(
                                  color: AppTheme.alabaster,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Add a subject to track chapter progress and assignments.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
                              ),
                              const SizedBox(height: 16),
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
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddCourseDialog,
            tooltip: 'Add Course',
            child: const Icon(Icons.add, size: 22),
          ),
        );
      },
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.subtleText,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppTheme.alabaster,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
