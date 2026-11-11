class ChapterModel {
  final String id;
  final String courseId;
  final String title;
  final int chapterNumber;
  final bool isCompleted;
  final DateTime? createdAt;

  const ChapterModel({
    required this.id,
    required this.courseId,
    required this.title,
    this.chapterNumber = 1,
    this.isCompleted = false,
    this.createdAt,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      id: json['id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Untitled Chapter',
      chapterNumber: (json['chapter_number'] as num?)?.toInt() ?? 1,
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
      'chapter_number': chapterNumber,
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

  ChapterModel copyWith({
    String? id,
    String? courseId,
    String? title,
    int? chapterNumber,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return ChapterModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
