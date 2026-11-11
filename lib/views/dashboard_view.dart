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
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: const Text(
          'Delete Course',
          style: TextStyle(color: AppTheme.alabaster, fontSize: 18),
        ),
        content: Text(
          'Are you sure you want to delete "${course.name}"? All chapters and deliverables will be permanently removed.',
          style: const TextStyle(color: AppTheme.mutedText, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.mutedText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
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

  void _showConfigInfo() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  SupabaseConfig.isConfigured ? Icons.cloud_done : Icons.dns_outlined,
                  color: AppTheme.emerald,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  SupabaseConfig.isConfigured ? 'Connected to Supabase' : 'Offline / Demo Mode',
                  style: const TextStyle(
                    color: AppTheme.alabaster,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              SupabaseConfig.isConfigured
                  ? 'Your data synchronizes directly with your Supabase backend: ${SupabaseConfig.supabaseUrl}'
                  : 'Currently running in Local Demo Mode. To connect to live Supabase, run the schema in "supabase/schema.sql" and supply SUPABASE_URL & SUPABASE_ANON_KEY in "lib/core/supabase_config.dart".',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Got it'),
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
                  // Minimalist App Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top bar: Branding & Backend status pill
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'S-TRACKER',
                                    style: TextStyle(
                                      color: AppTheme.subtleText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Academics',
                                    style: TextStyle(
                                      color: AppTheme.alabaster,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              // Supabase Status Pill
                              InkWell(
                                onTap: _showConfigInfo,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceElevated,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: SupabaseConfig.isConfigured
                                              ? AppTheme.emerald
                                              : AppTheme.warningOrange,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        SupabaseConfig.isConfigured ? 'Supabase' : 'Local Demo',
                                        style: const TextStyle(
                                          color: AppTheme.mutedText,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Clean Low-Density Metric Strip
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'ENROLLED',
                                    value: '${courses.length}',
                                    suffix: 'courses',
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'AVG PROGRESS',
                                    value: '${avgProgress.toStringAsFixed(0)}%',
                                    valueColor: AppTheme.emerald,
                                  ),
                                ),
                                Container(width: 1, height: 32, color: AppTheme.border),
                                Expanded(
                                  child: _buildMetricItem(
                                    label: 'DUE SOON',
                                    value: '$totalUrgent',
                                    valueColor: totalUrgent > 0 ? AppTheme.emeraldLight : AppTheme.alabaster,
                                    suffix: 'tasks',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Section Title & Add Action
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'COURSES',
                                style: TextStyle(
                                  color: AppTheme.subtleText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _showAddCourseDialog,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.emerald,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                ),
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('Add Course', style: TextStyle(fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Course List
                  if (isLoading && courses.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(color: AppTheme.emerald),
                      ),
                    )
                  else if (courses.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_stories_outlined, size: 48, color: AppTheme.subtleText),
                              const SizedBox(height: 16),
                              const Text(
                                'No courses tracked yet',
                                style: TextStyle(
                                  color: AppTheme.alabaster,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Add your subjects to monitor chapter checklists and deadline countdowns.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _showAddCourseDialog,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Your First Course'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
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
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    String? suffix,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.subtleText,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppTheme.alabaster,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(width: 4),
              Text(
                suffix,
                style: const TextStyle(
                  color: AppTheme.subtleText,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
