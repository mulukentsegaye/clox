import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/course_model.dart';
import '../../models/task_model.dart';
import 'pressable_scale.dart';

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
              // Top Technical Meta Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (course.code != null && course.code!.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.borderSubtle),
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
                          size: 16,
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
                            height: 34,
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline, size: 14, color: AppTheme.errorRed),
                                const SizedBox(width: 8),
                                Text(
                                  '// PURGE_MODULE',
                                  style: AppTheme.monoStyle(color: AppTheme.errorRed, fontSize: 11, fontWeight: FontWeight.w700),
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

              // Module Title
              Text(
                course.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.displayStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 14),

              // Progress Telemetry Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'PROGRESS // ${course.completedChapters} OF ${course.totalChapters} CH',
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
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Precision Technical Progress Line
              ClipRRect(
                borderRadius: BorderRadius.circular(1),
                child: LinearProgressIndicator(
                  value: course.progressRatio,
                  minHeight: 3,
                  backgroundColor: AppTheme.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emerald),
                ),
              ),
              const SizedBox(height: 12),

              // Next Target Section
              _buildTargetSection(nextTask),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetSection(TaskModel? task) {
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
            const Icon(Icons.check_circle_outline, size: 12, color: AppTheme.subtleText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '> ALL DELIVERABLES RESOLVED',
                overflow: TextOverflow.ellipsis,
                style: AppTheme.monoStyle(
                  color: AppTheme.subtleText,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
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
            size: 14,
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
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: isUrgent ? AppTheme.emeraldBorder : AppTheme.borderSubtle,
              ),
            ),
            child: Text(
              task.countdownLabel,
              style: AppTheme.monoStyle(
                color: isUrgent ? AppTheme.emerald : AppTheme.mutedText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
