import 'chapter_model.dart';
import 'task_model.dart';

class CourseModel {
  final String id;
  final String name;
  final String? code;
  final String colorHex;
  final DateTime? createdAt;
  final List<ChapterModel> chapters;
  final List<TaskModel> tasks;

  const CourseModel({
    required this.id,
    required this.name,
    this.code,
    this.colorHex = '#059669',
    this.createdAt,
    this.chapters = const [],
    this.tasks = const [],
  });

  /// Total number of chapters registered for this course
  int get totalChapters => chapters.length;

  /// Count of completed chapters
  int get completedChapters => chapters.where((c) => c.isCompleted).length;

  /// Dynamically calculated progress percentage: (completed / total) * 100
  double get progressPercentage {
    if (totalChapters == 0) return 0.0;
    final value = (completedChapters / totalChapters) * 100.0;
    return double.parse(value.toStringAsFixed(1));
  }

  /// Progress ratio clamped between 0.0 and 1.0 for LinearProgressIndicator
  double get progressRatio {
    if (totalChapters == 0) return 0.0;
    return (completedChapters / totalChapters).clamp(0.0, 1.0);
  }

  /// Returns the immediate next pending deliverable sorted chronologically
  TaskModel? get nextTaskDue {
    final pendingTasks = tasks.where((t) => !t.isCompleted).toList();
    if (pendingTasks.isEmpty) return null;
    pendingTasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return pendingTasks.first;
  }

  /// Deliverables sorted by due date for the Deliverables tab
  List<TaskModel> get sortedTasks {
    final list = List<TaskModel>.from(tasks);
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.dueDate.compareTo(b.dueDate);
    });
    return list;
  }

  /// Chapters sorted by chapter number for the Chapters tab
  List<ChapterModel> get sortedChapters {
    final list = List<ChapterModel>.from(chapters);
    list.sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));
    return list;
  }

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    List<ChapterModel> parsedChapters = [];
    if (json['chapters'] is List) {
      parsedChapters = (json['chapters'] as List)
          .map((item) => ChapterModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    List<TaskModel> parsedTasks = [];
    if (json['tasks'] is List) {
      parsedTasks = (json['tasks'] as List)
          .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return CourseModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Untitled Course',
      code: json['code'] as String?,
      colorHex: json['color_hex'] as String? ?? '#059669',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      chapters: parsedChapters,
      tasks: parsedTasks,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final data = <String, dynamic>{
      'name': name,
      'code': code,
      'color_hex': colorHex,
      'chapters': chapters.map((c) => c.toJson()).toList(),
      'tasks': tasks.map((t) => t.toJson()).toList(),
    };
    if (includeId) {
      data['id'] = id;
    }
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    return data;
  }

  CourseModel copyWith({
    String? id,
    String? name,
    String? code,
    String? colorHex,
    DateTime? createdAt,
    List<ChapterModel>? chapters,
    List<TaskModel>? tasks,
  }) {
    return CourseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      colorHex: colorHex ?? this.colorHex,
      createdAt: createdAt ?? this.createdAt,
      chapters: chapters ?? this.chapters,
      tasks: tasks ?? this.tasks,
    );
  }
}
