import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../state/tracker_controller.dart';
import 'widgets/add_chapter_dialog.dart';
import 'widgets/add_task_dialog.dart';
import 'widgets/chapter_tile.dart';
import 'widgets/task_tile.dart';

class CourseDetailView extends StatefulWidget {
  final String courseId;
  final TrackerController controller;

  const CourseDetailView({
    super.key,
    required this.courseId,
    required this.controller,
  });

  @override
  State<CourseDetailView> createState() => _CourseDetailViewState();
}

class _CourseDetailViewState extends State<CourseDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showAddChapterDialog(CourseModel course) async {
    final nextNum = course.chapters.length + 1;
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AddChapterDialog(nextChapterNumber: nextNum),
    );

    if (result != null) {
      if (result['isBatch'] == true) {
        final count = result['count'] as int;
        await widget.controller.addChaptersBatch(
          courseId: course.id,
          count: count,
        );
      } else {
        await widget.controller.addChapter(
          courseId: course.id,
          title: result['title'] as String,
          chapterNumber: result['number'] as int,
        );
      }
    }
  }

  Future<void> _showAddTaskDialog(CourseModel course) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const AddTaskDialog(),
    );

    if (result != null) {
      await widget.controller.addTask(
        courseId: course.id,
        title: result['title'] as String,
        type: result['type'],
        dueDate: result['dueDate'] as DateTime,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final course = widget.controller.getCourse(widget.courseId);

        if (course == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text(
                'Course not found.',
                style: TextStyle(color: AppTheme.mutedText),
              ),
            ),
          );
        }

        final percentage = course.progressPercentage;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              course.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              if (course.code != null && course.code!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        course.code!.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              // Flat Header Overview Strip (No overflow, cleanly bounded)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  border: Border(
                    bottom: BorderSide(color: AppTheme.border, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${course.completedChapters} of ${course.totalChapters} chapters completed',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${percentage.toStringAsFixed(percentage.truncateToDouble() == percentage ? 0 : 1)}%',
                          style: const TextStyle(
                            color: AppTheme.emerald,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: course.progressRatio,
                        minHeight: 4,
                        backgroundColor: AppTheme.surfaceElevated,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                      ),
                    ),
                  ],
                ),
              ),

              // Minimalist Tab Bar (Zero shadow, crisp tabs that never overflow)
              Container(
                height: 44,
                decoration: const BoxDecoration(
                  color: AppTheme.darkBg,
                  border: Border(
                    bottom: BorderSide(color: AppTheme.border, width: 1),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: 'Chapters (${course.totalChapters})'),
                    Tab(text: 'Deliverables (${course.tasks.length})'),
                  ],
                ),
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildChaptersTab(course),
                    _buildDeliverablesTab(course),
                  ],
                ),
              ),
            ],
          ),
          // Clean circular FAB (no text overflow on small screens)
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              if (_tabController.index == 0) {
                _showAddChapterDialog(course);
              } else {
                _showAddTaskDialog(course);
              }
            },
            tooltip: _tabController.index == 0 ? 'Add Chapter' : 'Add Deliverable',
            child: const Icon(Icons.add, size: 22),
          ),
        );
      },
    );
  }

  Widget _buildChaptersTab(CourseModel course) {
    final sortedChapters = course.sortedChapters;

    if (sortedChapters.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.checklist_outlined, size: 40, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              const Text(
                'No chapters added',
                style: TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add chapters to calculate course progress.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _showAddChapterDialog(course),
                child: const Text('Add Chapter'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
      itemCount: sortedChapters.length,
      itemBuilder: (context, index) {
        final chapter = sortedChapters[index];
        return ChapterTile(
          chapter: chapter,
          onToggle: (completed) {
            widget.controller.toggleChapter(
              courseId: course.id,
              chapterId: chapter.id,
              isCompleted: completed,
            );
          },
          onDelete: () {
            widget.controller.deleteChapter(course.id, chapter.id);
          },
        );
      },
    );
  }

  Widget _buildDeliverablesTab(CourseModel course) {
    final sortedTasks = course.sortedTasks;

    if (sortedTasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_today_outlined, size: 40, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              const Text(
                'No deliverables scheduled',
                style: TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Track assignments, quizzes, and exams with countdowns.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _showAddTaskDialog(course),
                child: const Text('Add Deliverable'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
      itemCount: sortedTasks.length,
      itemBuilder: (context, index) {
        final task = sortedTasks[index];
        return TaskTile(
          task: task,
          onToggle: (completed) {
            widget.controller.toggleTask(
              courseId: course.id,
              taskId: task.id,
              isCompleted: completed,
            );
          },
          onDelete: () {
            widget.controller.deleteTask(course.id, task.id);
          },
        );
      },
    );
  }
}
