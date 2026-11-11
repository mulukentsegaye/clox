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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            actions: [
              if (course.code != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        course.code!.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(100),
              child: Column(
                children: [
                  // Progress summary strip
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progress: ${course.completedChapters} of ${course.totalChapters} chapters completed',
                              style: const TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(percentage.truncateToDouble() == percentage ? 0 : 1)}%',
                              style: const TextStyle(
                                color: AppTheme.emerald,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: course.progressRatio,
                            minHeight: 6,
                            backgroundColor: AppTheme.surfaceElevated,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Two tabs: Chapters & Deliverables
                  TabBar(
                    controller: _tabController,
                    tabs: [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Chapters'),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${course.totalChapters}',
                                style: const TextStyle(fontSize: 11, color: AppTheme.mutedText),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Deliverables'),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${course.tasks.length}',
                                style: const TextStyle(fontSize: 11, color: AppTheme.mutedText),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Chapters Checklist
              _buildChaptersTab(course),

              // Tab 2: Deliverables (Sorted by deadline)
              _buildDeliverablesTab(course),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              if (_tabController.index == 0) {
                _showAddChapterDialog(course);
              } else {
                _showAddTaskDialog(course);
              }
            },
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              _tabController.index == 0 ? 'Add Chapter' : 'Add Deliverable',
              style: const TextStyle(fontWeight: FontWeight.w600),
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
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.checklist_rounded, size: 48, color: AppTheme.subtleText),
              const SizedBox(height: 16),
              const Text(
                'No chapters added yet',
                style: TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add chapters to track syllabus completion and calculate your progress.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _showAddChapterDialog(course),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add First Chapter'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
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
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.event_note_outlined, size: 48, color: AppTheme.subtleText),
              const SizedBox(height: 16),
              const Text(
                'No deliverables scheduled',
                style: TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add assignments, quizzes, midterms, and final exams with due date countdowns.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _showAddTaskDialog(course),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Deliverable'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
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
