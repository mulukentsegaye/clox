import 'package:flutter/material.dart';
import '../core/utils/date_formatter.dart';

enum DeliverableType {
  assignment('assignment', 'Assignment', Icons.assignment_outlined),
  quiz('quiz', 'Quiz', Icons.help_outline_rounded),
  midExam('mid_exam', 'Midterm Exam', Icons.school_outlined),
  finalExam('final_exam', 'Final Exam', Icons.workspace_premium_outlined),
  other('other', 'Deliverable', Icons.task_alt_rounded);

  final String dbValue;
  final String label;
  final IconData icon;

  const DeliverableType(this.dbValue, this.label, this.icon);

  static DeliverableType fromString(String? value) {
    switch (value) {
      case 'assignment':
        return DeliverableType.assignment;
      case 'quiz':
        return DeliverableType.quiz;
      case 'mid_exam':
        return DeliverableType.midExam;
      case 'final_exam':
        return DeliverableType.finalExam;
      default:
        return DeliverableType.other;
    }
  }
}

class TaskModel {
  final String id;
  final String courseId;
  final String title;
  final DeliverableType type;
  final DateTime dueDate;
  final bool isCompleted;
  final DateTime? createdAt;

  const TaskModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.type,
    required this.dueDate,
    this.isCompleted = false,
    this.createdAt,
  });

  /// Countdown helpers
  int get daysLeft => DateFormatter.getDaysDifference(dueDate);
  String get countdownLabel => DateFormatter.getCountdownLabel(dueDate, isCompleted: isCompleted);
  bool get isUrgent => DateFormatter.isUrgent(dueDate, isCompleted: isCompleted);
  bool get isOverdue => DateFormatter.isOverdue(dueDate, isCompleted: isCompleted);
  String get formattedDate => DateFormatter.formatReadable(dueDate);

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Untitled Task',
      type: DeliverableType.fromString(json['type'] as String?),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'].toString()).toLocal()
          : DateTime.now().add(const Duration(days: 7)),
      isCompleted: json['is_completed'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final data = <String, dynamic>{
      'course_id': courseId,
      'title': title,
      'type': type.dbValue,
      'due_date': dueDate.toUtc().toIso8601String(),
      'is_completed': isCompleted,
    };
    if (includeId) {
      data['id'] = id;
    }
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    return data;
  }

  TaskModel copyWith({
    String? id,
    String? courseId,
    String? title,
    DeliverableType? type,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
