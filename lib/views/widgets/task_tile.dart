import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/task_model.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = task.isCompleted;
    final isUrgent = task.isUrgent;
    final isOverdue = task.isOverdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDone ? AppTheme.surface.withValues(alpha: 0.5) : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent && !isDone
              ? AppTheme.emerald.withValues(alpha: 0.4)
              : isDone
                  ? AppTheme.borderSubtle
                  : AppTheme.border,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onToggle(!isDone),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Minimalist Checkbox
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onToggle(!isDone),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isDone ? AppTheme.emerald : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: isDone ? AppTheme.emerald : AppTheme.subtleText,
                          width: 1.5,
                        ),
                      ),
                      child: isDone
                          ? const Icon(
                              Icons.check,
                              size: 15,
                              color: AppTheme.alabaster,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Deliverable Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type Chip & Due Date Row
                      Row(
                        children: [
                          Icon(
                            task.type.icon,
                            size: 14,
                            color: isDone
                                ? AppTheme.subtleText
                                : isUrgent
                                    ? AppTheme.emerald
                                    : AppTheme.mutedText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.type.label.toUpperCase(),
                            style: TextStyle(
                              color: isDone
                                  ? AppTheme.subtleText
                                  : isUrgent
                                      ? AppTheme.emeraldLight
                                      : AppTheme.mutedText,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '•  ${task.formattedDate}',
                            style: const TextStyle(
                              color: AppTheme.subtleText,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Task Title
                      Text(
                        task.title,
                        style: TextStyle(
                          color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                          decorationColor: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Countdown Badge
                      _buildCountdownBadge(isDone, isUrgent, isOverdue),
                    ],
                  ),
                ),

                // Delete Action
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 16,
                    color: AppTheme.subtleText,
                  ),
                  splashRadius: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountdownBadge(bool isDone, bool isUrgent, bool isOverdue) {
    Color bgColor;
    Color textColor;
    IconData? badgeIcon;

    if (isDone) {
      bgColor = AppTheme.surfaceElevated;
      textColor = AppTheme.subtleText;
      badgeIcon = Icons.check_circle_outline;
    } else if (isOverdue) {
      bgColor = AppTheme.errorRed.withValues(alpha: 0.15);
      textColor = AppTheme.errorRed;
      badgeIcon = Icons.error_outline;
    } else if (isUrgent) {
      // Emerald emphasis for urgent countdowns
      bgColor = AppTheme.emerald.withValues(alpha: 0.2);
      textColor = AppTheme.emeraldLight;
      badgeIcon = Icons.timer_outlined;
    } else {
      bgColor = AppTheme.surfaceElevated;
      textColor = AppTheme.mutedText;
      badgeIcon = Icons.calendar_today_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badgeIcon, size: 12, color: textColor),
          const SizedBox(width: 5),
          Text(
            task.countdownLabel,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: isUrgent && !isDone ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
