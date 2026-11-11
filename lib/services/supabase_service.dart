import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/supabase_config.dart';
import '../models/chapter_model.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import 'tracker_repository.dart';

class SupabaseTrackerService implements TrackerRepository {
  // In-memory fallback cache when Supabase is not configured or in offline demo mode
  final List<CourseModel> _localCourses = [];

  SupabaseTrackerService() {
    _initLocalSeedData();
  }

  void _initLocalSeedData() {
    final now = DateTime.now();

    final c1Id = 'course-cs301';
    final c2Id = 'course-math220';
    final c3Id = 'course-ai410';

    _localCourses.addAll([
      CourseModel(
        id: c1Id,
        name: 'Data Structures & Algorithms',
        code: 'CS 301',
        colorHex: '#059669',
        createdAt: now.subtract(const Duration(days: 30)),
        chapters: [
          ChapterModel(id: 'ch1', courseId: c1Id, title: 'Complexity & Big-O Notation', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch2', courseId: c1Id, title: 'Arrays, Stacks, and Queues', chapterNumber: 2, isCompleted: true),
          ChapterModel(id: 'ch3', courseId: c1Id, title: 'Trees & Binary Search Trees', chapterNumber: 3, isCompleted: true),
          ChapterModel(id: 'ch4', courseId: c1Id, title: 'Graph Traversals (BFS & DFS)', chapterNumber: 4, isCompleted: false),
          ChapterModel(id: 'ch5', courseId: c1Id, title: 'Dynamic Programming Fundamentals', chapterNumber: 5, isCompleted: false),
          ChapterModel(id: 'ch6', courseId: c1Id, title: 'Greedy Algorithms & Shortest Path', chapterNumber: 6, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't1',
            courseId: c1Id,
            title: 'Problem Set 4: Graph Search',
            type: DeliverableType.assignment,
            dueDate: now.add(const Duration(days: 2)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't2',
            courseId: c1Id,
            title: 'Midterm Examination',
            type: DeliverableType.midExam,
            dueDate: now.add(const Duration(days: 6)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't3',
            courseId: c1Id,
            title: 'Final Capstone Project',
            type: DeliverableType.finalExam,
            dueDate: now.add(const Duration(days: 24)),
            isCompleted: false,
          ),
        ],
      ),
      CourseModel(
        id: c2Id,
        name: 'Probability & Linear Algebra',
        code: 'MATH 220',
        colorHex: '#10B981',
        createdAt: now.subtract(const Duration(days: 25)),
        chapters: [
          ChapterModel(id: 'ch7', courseId: c2Id, title: 'Vector Spaces & Subspaces', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch8', courseId: c2Id, title: 'Matrix Factorization & SVD', chapterNumber: 2, isCompleted: true),
          ChapterModel(id: 'ch9', courseId: c2Id, title: 'Conditional Probability & Bayes', chapterNumber: 3, isCompleted: false),
          ChapterModel(id: 'ch10', courseId: c2Id, title: 'Random Variables & Distributions', chapterNumber: 4, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't4',
            courseId: c2Id,
            title: 'Weekly Quiz: Matrix Inversion',
            type: DeliverableType.quiz,
            dueDate: now.add(const Duration(days: 1)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't5',
            courseId: c2Id,
            title: 'Midterm 2 (Vectors & SVD)',
            type: DeliverableType.midExam,
            dueDate: now.add(const Duration(days: 11)),
            isCompleted: false,
          ),
        ],
      ),
      CourseModel(
        id: c3Id,
        name: 'Applied Machine Learning',
        code: 'AI 410',
        colorHex: '#047857',
        createdAt: now.subtract(const Duration(days: 15)),
        chapters: [
          ChapterModel(id: 'ch11', courseId: c3Id, title: 'Linear & Logistic Regression', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch12', courseId: c3Id, title: 'Neural Networks & Backprop', chapterNumber: 2, isCompleted: false),
          ChapterModel(id: 'ch13', courseId: c3Id, title: 'Convolutional Networks for Vision', chapterNumber: 3, isCompleted: false),
          ChapterModel(id: 'ch14', courseId: c3Id, title: 'Transformer Architectures & Attention', chapterNumber: 4, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't6',
            courseId: c3Id,
            title: 'Lab 2: PyTorch Model Training',
            type: DeliverableType.assignment,
            dueDate: now.add(const Duration(days: 4)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't7',
            courseId: c3Id,
            title: 'Final Comprehensive Exam',
            type: DeliverableType.finalExam,
            dueDate: now.add(const Duration(days: 30)),
            isCompleted: false,
          ),
        ],
      ),
    ]);
  }

  String _generateId() {
    final rand = Random();
    return 'local-${DateTime.now().millisecondsSinceEpoch}-${rand.nextInt(99999)}';
  }

  @override
  Future<List<CourseModel>> getCoursesWithDetails() async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final response = await client
            .from('courses')
            .select('*, chapters(*), tasks(*)')
            .order('created_at', ascending: true);

        final list = (response as List)
            .map((item) => CourseModel.fromJson(item as Map<String, dynamic>))
            .toList();

        return list;
      } catch (e) {
        debugPrint('⚠️ Supabase getCoursesWithDetails failed: $e. Falling back to local data.');
      }
    }

    // Fallback local memory
    return List.unmodifiable(_localCourses);
  }

  @override
  Future<CourseModel> createCourse({
    required String name,
    String? code,
    String? colorHex,
    int initialChapters = 0,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final courseData = {
          'name': name,
          'code': code,
          'color_hex': colorHex ?? '#059669',
        };

        final response = await client
            .from('courses')
            .insert(courseData)
            .select()
            .single();

        final courseId = response['id'] as String;
        List<ChapterModel> createdChapters = [];

        if (initialChapters > 0) {
          final chaptersData = List.generate(initialChapters, (index) {
            return {
              'course_id': courseId,
              'title': 'Chapter ${index + 1}',
              'chapter_number': index + 1,
              'is_completed': false,
            };
          });

          final chResponse = await client
              .from('chapters')
              .insert(chaptersData)
              .select();

          createdChapters = (chResponse as List)
              .map((item) => ChapterModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }

        return CourseModel.fromJson(response).copyWith(
          chapters: createdChapters,
          tasks: [],
        );
      } catch (e) {
        debugPrint('⚠️ Supabase createCourse failed: $e. Using local store.');
      }
    }

    // Local fallback
    final newId = _generateId();
    final chapters = List.generate(
      initialChapters,
      (index) => ChapterModel(
        id: _generateId(),
        courseId: newId,
        title: 'Chapter ${index + 1}',
        chapterNumber: index + 1,
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    );

    final newCourse = CourseModel(
      id: newId,
      name: name,
      code: code,
      colorHex: colorHex ?? '#059669',
      createdAt: DateTime.now(),
      chapters: chapters,
      tasks: [],
    );

    _localCourses.add(newCourse);
    return newCourse;
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('courses').delete().eq('id', courseId);
        return;
      } catch (e) {
        debugPrint('⚠️ Supabase deleteCourse failed: $e. Falling back to local.');
      }
    }

    _localCourses.removeWhere((c) => c.id == courseId);
  }

  @override
  Future<ChapterModel> addChapter({
    required String courseId,
    required String title,
    required int chapterNumber,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final res = await client
            .from('chapters')
            .insert({
              'course_id': courseId,
              'title': title,
              'chapter_number': chapterNumber,
              'is_completed': false,
            })
            .select()
            .single();

        return ChapterModel.fromJson(res);
      } catch (e) {
        debugPrint('⚠️ Supabase addChapter failed: $e. Falling back to local.');
      }
    }

    final newChapter = ChapterModel(
      id: _generateId(),
      courseId: courseId,
      title: title,
      chapterNumber: chapterNumber,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final courseIndex = _localCourses.indexWhere((c) => c.id == courseId);
    if (courseIndex != -1) {
      final updatedChapters = List<ChapterModel>.from(_localCourses[courseIndex].chapters)..add(newChapter);
      _localCourses[courseIndex] = _localCourses[courseIndex].copyWith(chapters: updatedChapters);
    }

    return newChapter;
  }

  @override
  Future<List<ChapterModel>> addChaptersBatch({
    required String courseId,
    required int count,
    int startingNumber = 1,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final payload = List.generate(count, (i) {
          final num = startingNumber + i;
          return {
            'course_id': courseId,
            'title': 'Chapter $num',
            'chapter_number': num,
            'is_completed': false,
          };
        });

        final res = await client.from('chapters').insert(payload).select();
        return (res as List).map((json) => ChapterModel.fromJson(json)).toList();
      } catch (e) {
        debugPrint('⚠️ Supabase addChaptersBatch failed: $e. Falling back to local.');
      }
    }

    final newChapters = List.generate(count, (i) {
      final num = startingNumber + i;
      return ChapterModel(
        id: _generateId(),
        courseId: courseId,
        title: 'Chapter $num',
        chapterNumber: num,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
    });

    final courseIndex = _localCourses.indexWhere((c) => c.id == courseId);
    if (courseIndex != -1) {
      final updated = List<ChapterModel>.from(_localCourses[courseIndex].chapters)..addAll(newChapters);
      _localCourses[courseIndex] = _localCourses[courseIndex].copyWith(chapters: updated);
    }

    return newChapters;
  }

  @override
  Future<void> toggleChapterCompletion({
    required String chapterId,
    required bool isCompleted,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        await client
            .from('chapters')
            .update({'is_completed': isCompleted})
            .eq('id', chapterId);
        return;
      } catch (e) {
        debugPrint('⚠️ Supabase toggleChapterCompletion failed: $e. Falling back to local.');
      }
    }

    for (int i = 0; i < _localCourses.length; i++) {
      final course = _localCourses[i];
      final chIndex = course.chapters.indexWhere((ch) => ch.id == chapterId);
      if (chIndex != -1) {
        final updatedChapters = List<ChapterModel>.from(course.chapters);
        updatedChapters[chIndex] = updatedChapters[chIndex].copyWith(isCompleted: isCompleted);
        _localCourses[i] = course.copyWith(chapters: updatedChapters);
        break;
      }
    }
  }

  @override
  Future<void> deleteChapter(String chapterId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('chapters').delete().eq('id', chapterId);
        return;
      } catch (e) {
        debugPrint('⚠️ Supabase deleteChapter failed: $e. Falling back to local.');
      }
    }

    for (int i = 0; i < _localCourses.length; i++) {
      final course = _localCourses[i];
      if (course.chapters.any((ch) => ch.id == chapterId)) {
        final updated = course.chapters.where((ch) => ch.id != chapterId).toList();
        _localCourses[i] = course.copyWith(chapters: updated);
        break;
      }
    }
  }

  @override
  Future<TaskModel> addTask({
    required String courseId,
    required String title,
    required DeliverableType type,
    required DateTime dueDate,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final res = await client
            .from('tasks')
            .insert({
              'course_id': courseId,
              'title': title,
              'type': type.dbValue,
              'due_date': dueDate.toUtc().toIso8601String(),
              'is_completed': false,
            })
            .select()
            .single();

        return TaskModel.fromJson(res);
      } catch (e) {
        debugPrint('⚠️ Supabase addTask failed: $e. Falling back to local.');
      }
    }

    final newTask = TaskModel(
      id: _generateId(),
      courseId: courseId,
      title: title,
      type: type,
      dueDate: dueDate,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final courseIndex = _localCourses.indexWhere((c) => c.id == courseId);
    if (courseIndex != -1) {
      final updatedTasks = List<TaskModel>.from(_localCourses[courseIndex].tasks)..add(newTask);
      _localCourses[courseIndex] = _localCourses[courseIndex].copyWith(tasks: updatedTasks);
    }

    return newTask;
  }

  @override
  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        await client
            .from('tasks')
            .update({'is_completed': isCompleted})
            .eq('id', taskId);
        return;
      } catch (e) {
        debugPrint('⚠️ Supabase toggleTaskCompletion failed: $e. Falling back to local.');
      }
    }

    for (int i = 0; i < _localCourses.length; i++) {
      final course = _localCourses[i];
      final tIndex = course.tasks.indexWhere((t) => t.id == taskId);
      if (tIndex != -1) {
        final updatedTasks = List<TaskModel>.from(course.tasks);
        updatedTasks[tIndex] = updatedTasks[tIndex].copyWith(isCompleted: isCompleted);
        _localCourses[i] = course.copyWith(tasks: updatedTasks);
        break;
      }
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('tasks').delete().eq('id', taskId);
        return;
      } catch (e) {
        debugPrint('⚠️ Supabase deleteTask failed: $e. Falling back to local.');
      }
    }

    for (int i = 0; i < _localCourses.length; i++) {
      final course = _localCourses[i];
      if (course.tasks.any((t) => t.id == taskId)) {
        final updated = course.tasks.where((t) => t.id != taskId).toList();
        _localCourses[i] = course.copyWith(tasks: updated);
        break;
      }
    }
  }
}
