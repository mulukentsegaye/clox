import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../models/task_model.dart';
import 'pressable_scale.dart';

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isCompact;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.onDelete,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompactCard(context);
    }

    final nextTask = course.nextTaskDue;
    final percentage = course.progressPercentage;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: PressableScale(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        pressedScale: 0.985,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Meta Row (Code & Menu)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (course.code != null && course.code!.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.borderSubtle),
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
                    )
                  else
                    const SizedBox.shrink(),
                  if (onDelete != null)
                    SizedBox(
                      height: 22,
                      width: 22,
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
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(color: AppTheme.border),
                        ),
                        onSelected: (val) {
                          if (val == 'delete') onDelete!();
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'delete',
                            height: 36,
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline, size: 16, color: AppTheme.errorRed),
                                const SizedBox(width: 8),
                                Text(
                                  'Delete Course',
                                  style: AppTheme.bodyStyle(color: AppTheme.errorRed, fontSize: 13, fontWeight: FontWeight.w600),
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

              // Course Name
              Text(
                course.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.displayStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 14),

              // Progress Text Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '${course.completedChapters} of ${course.totalChapters} chapters',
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
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Progress Bar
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

              // Next Task Section
              _buildNextTaskSection(nextTask),
            ],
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
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, size: 14, color: AppTheme.subtleText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'No upcoming tasks',
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyStyle(
                  color: AppTheme.subtleText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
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
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isUrgent ? AppTheme.emeraldBorder : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.chevron_right,
            size: 16,
            color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              task.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodyStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: isUrgent ? AppTheme.emeraldBorder : AppTheme.borderSubtle,
              ),
            ),
            child: Text(
              task.countdownLabel,
              style: AppTheme.bodyStyle(
                color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context) {
    final nextTask = course.nextTaskDue;
    final percentage = course.progressPercentage;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: PressableScale(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        pressedScale: 0.985,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (course.code != null && course.code!.trim().isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Text(
                        course.code!.toUpperCase(),
                        style: AppTheme.monoStyle(
                          color: AppTheme.emerald,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      course.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.displayStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: AppTheme.monoStyle(
                      color: AppTheme.emerald,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: course.progressRatio,
                  minHeight: 3,
                  backgroundColor: AppTheme.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                ),
              ),
              if (nextTask != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.chevron_right,
                      size: 14,
                      color: nextTask.isUrgent ? AppTheme.emerald : AppTheme.mutedText,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        nextTask.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodyStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.alabaster,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      nextTask.countdownLabel,
                      style: AppTheme.monoStyle(
                        fontSize: 10,
                        color: nextTask.isUrgent ? AppTheme.emerald : AppTheme.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
