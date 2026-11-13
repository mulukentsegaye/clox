import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/course_model.dart';
import '../state/tracker_controller.dart';
import 'widgets/add_chapter_dialog.dart';
import 'widgets/add_task_dialog.dart';
import 'widgets/chapter_tile.dart';
import 'widgets/pressable_scale.dart';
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
    _tabController.addListener(() {
      if (mounted && !_tabController.indexIsChanging) {
        setState(() {});
      }
    });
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
            body: Center(
              child: Text(
                'Course not found',
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 14),
              ),
            ),
          );
        }

        final percentage = course.progressPercentage;
        final isChaptersTab = _tabController.index == 0;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              course.name,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              if (course.code != null && course.code!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        course.code!.toUpperCase(),
                        style: AppTheme.monoStyle(
                          color: AppTheme.emerald,
                          fontSize: 11,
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
              // Header Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                            style: AppTheme.bodyStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${percentage.toStringAsFixed(percentage.truncateToDouble() == percentage ? 0 : 1)}%',
                          style: AppTheme.monoStyle(
                            color: AppTheme.emerald,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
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

              // Tabs
              Container(
                height: 42,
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
                    Tab(text: 'Tasks (${course.tasks.length})'),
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
          floatingActionButton: PressableScale(
            pressedScale: 0.90,
            child: FloatingActionButton(
              onPressed: () {
                if (_tabController.index == 0) {
                  _showAddChapterDialog(course);
                } else {
                  _showAddTaskDialog(course);
                }
              },
              tooltip: isChaptersTab ? 'Add Chapter' : 'Add Task',
              child: Icon(isChaptersTab ? Icons.add : Icons.add_task, size: 20),
            ),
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
              const Icon(Icons.playlist_add_check_outlined, size: 40, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              Text(
                'No chapters yet',
                style: AppTheme.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add chapters to track your study progress through the course syllabus.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => _showAddChapterDialog(course),
                child: const Text('Add Chapter'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Chapters',
            style: AppTheme.bodyStyle(
              color: AppTheme.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...sortedChapters.map((chapter) {
          return ChapterTile(
            key: ValueKey(chapter.id),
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
        }),
      ],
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
              const Icon(Icons.event_note_outlined, size: 40, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              Text(
                'No tasks yet',
                style: AppTheme.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add upcoming assignments, quizzes, and exams to stay on schedule.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => _showAddTaskDialog(course),
                child: const Text('Add Task'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Tasks & Deadlines',
            style: AppTheme.bodyStyle(
              color: AppTheme.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...sortedTasks.map((task) {
          return TaskTile(
            key: ValueKey(task.id),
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
        }),
      ],
    );
  }
}
