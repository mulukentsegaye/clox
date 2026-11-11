import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../state/tracker_controller.dart';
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
                '// ERR: MODULE_NOT_FOUND',
                style: AppTheme.monoStyle(color: AppTheme.mutedText),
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
              style: AppTheme.monoStyle(fontSize: 14, fontWeight: FontWeight.w700),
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
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        '[ ${course.code!.toUpperCase()} ]',
                        style: AppTheme.monoStyle(
                          color: AppTheme.emerald,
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
              // Technical Header Telemetry Strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                            'SYLLABUS // ${course.completedChapters} OF ${course.totalChapters} RESOLVED',
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.monoStyle(
                              color: AppTheme.mutedText,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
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
                      borderRadius: BorderRadius.circular(1),
                      child: LinearProgressIndicator(
                        value: course.progressRatio,
                        minHeight: 3,
                        backgroundColor: AppTheme.surfaceElevated,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                      ),
                    ),
                  ],
                ),
              ),

              // Technical Cyber Tab Bar
              Container(
                height: 40,
                decoration: const BoxDecoration(
                  color: AppTheme.darkBg,
                  border: Border(
                    bottom: BorderSide(color: AppTheme.border, width: 1),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: '01_CHAPTERS [${course.totalChapters}]'),
                    Tab(text: '02_DELIVERABLES [${course.tasks.length}]'),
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
              tooltip: isChaptersTab ? 'ADD CHAPTER' : 'ADD DELIVERABLE',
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
              const Icon(Icons.playlist_add_check, size: 36, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              Text(
                '// NO_CHAPTERS_ENROLLED',
                style: AppTheme.monoStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Append syllabus chapters to dynamically track module completion.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _showAddChapterDialog(course),
                child: Text('[ + APPEND CHAPTER ]', style: AppTheme.monoStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        // Action row
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '// SYLLABUS_CHECKLIST',
                style: AppTheme.monoStyle(
                  color: AppTheme.subtleText,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                onTap: () => _showAddChapterDialog(course),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    '[ + ADD CHAPTER ]',
                    style: AppTheme.monoStyle(
                      color: AppTheme.emerald,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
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
              const Icon(Icons.radar, size: 36, color: AppTheme.subtleText),
              const SizedBox(height: 12),
              Text(
                '// NO_DEADLINES_SCHEDULED',
                style: AppTheme.monoStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Schedule assignments, quizzes, and exams with countdown telemetry.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _showAddTaskDialog(course),
                child: Text('[ + SCHEDULE TARGET ]', style: AppTheme.monoStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        // Action row
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '// DEADLINE_TELEMETRY',
                style: AppTheme.monoStyle(
                  color: AppTheme.subtleText,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                onTap: () => _showAddTaskDialog(course),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    '[ + ADD TARGET ]',
                    style: AppTheme.monoStyle(
                      color: AppTheme.emerald,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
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
