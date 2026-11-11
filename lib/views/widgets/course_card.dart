import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../models/task_model.dart';

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final nextTask = course.nextTaskDue;
    final percentage = course.progressPercentage;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Code chip & menu/delete
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (course.code != null && course.code!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Text(
                          course.code!.toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (onDelete != null)
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_horiz,
                          color: AppTheme.subtleText,
                          size: 20,
                        ),
                        color: AppTheme.surfaceElevated,
                        padding: EdgeInsets.zero,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppTheme.border),
                        ),
                        onSelected: (val) {
                          if (val == 'delete') onDelete!();
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'delete',
                            height: 38,
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, size: 18, color: AppTheme.errorRed),
                                SizedBox(width: 8),
                                Text(
                                  'Delete Course',
                                  style: TextStyle(color: AppTheme.errorRed, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Course Subject Name (Warm Alabaster)
                Text(
                  course.name,
                  style: const TextStyle(
                    color: AppTheme.alabaster,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 16),

                // Chapter Progress Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${course.completedChapters} of ${course.totalChapters} chapters',
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    // Dynamic Percentage in Emerald Green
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

                // Sleek Emerald Progress Indicator
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: course.progressRatio,
                    minHeight: 6,
                    backgroundColor: AppTheme.surfaceElevated,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                  ),
                ),
                const SizedBox(height: 16),

                // Immediate Next Task Due Badge / Section
                _buildNextTaskSection(nextTask),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextTaskSection(TaskModel? task) {
    if (task == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_outline, size: 15, color: AppTheme.subtleText),
            SizedBox(width: 8),
            Text(
              'No upcoming deliverables',
              style: TextStyle(
                color: AppTheme.subtleText,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    final isUrgent = task.isUrgent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isUrgent
            ? AppTheme.emerald.withValues(alpha: 0.1)
            : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUrgent
              ? AppTheme.emerald.withValues(alpha: 0.3)
              : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Icon(
            task.type.icon,
            size: 15,
            color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              task.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.alabaster,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Urgent Countdown in Emerald Green
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isUrgent
                  ? AppTheme.emerald.withValues(alpha: 0.2)
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              task.countdownLabel,
              style: TextStyle(
                color: isUrgent ? AppTheme.emeraldLight : AppTheme.mutedText,
                fontSize: 11,
                fontWeight: isUrgent ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
