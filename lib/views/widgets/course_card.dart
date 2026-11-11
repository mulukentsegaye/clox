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
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Meta Row: Code badge & menu
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (course.code != null && course.code!.trim().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppTheme.borderSubtle),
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
                      )
                    else
                      const SizedBox.shrink(),
                    if (onDelete != null)
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_horiz,
                            color: AppTheme.subtleText,
                            size: 18,
                          ),
                          color: AppTheme.surfaceElevated,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: AppTheme.border),
                          ),
                          onSelected: (val) {
                            if (val == 'delete') onDelete!();
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                              value: 'delete',
                              height: 36,
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline, size: 16, color: AppTheme.errorRed),
                                  SizedBox(width: 8),
                                  Text(
                                    'Delete',
                                    style: TextStyle(color: AppTheme.errorRed, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Course Name (Warm Alabaster)
                Text(
                  course.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.alabaster,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 14),

                // Chapter Progress stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${course.completedChapters} / ${course.totalChapters} chapters',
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Clean flat progress indicator (no glow)
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: course.progressRatio,
                    minHeight: 4,
                    backgroundColor: AppTheme.surfaceElevated,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                  ),
                ),
                const SizedBox(height: 12),

                // Immediate Next Deliverable (prevent all overflow)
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: const Row(
          children: [
            Icon(Icons.check, size: 14, color: AppTheme.subtleText),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'No pending deliverables',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.subtleText,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isUrgent = task.isUrgent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isUrgent ? AppTheme.emeraldSurface : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUrgent ? AppTheme.emeraldBorder : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Icon(
            task.type.icon,
            size: 13,
            color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
          ),
          const SizedBox(width: 6),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isUrgent ? AppTheme.surface : AppTheme.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isUrgent ? AppTheme.emeraldBorder : AppTheme.borderSubtle,
              ),
            ),
            child: Text(
              task.countdownLabel,
              style: TextStyle(
                color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
