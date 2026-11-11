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
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDone ? AppTheme.surface.withValues(alpha: 0.5) : AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUrgent && !isDone
              ? AppTheme.emeraldBorder
              : isDone
                  ? AppTheme.borderSubtle
                  : AppTheme.border,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onToggle(!isDone),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Minimalist Flat Checkbox (zero shadow, clean border)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isDone ? AppTheme.emerald : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: isDone ? AppTheme.emerald : AppTheme.subtleText,
                        width: 1.5,
                      ),
                    ),
                    child: isDone
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: AppTheme.alabaster,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),

                // Deliverable Body (all text wrapped in Expanded/Flexible to prevent overflow)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type & Due Date meta row
                      Row(
                        children: [
                          Icon(
                            task.type.icon,
                            size: 13,
                            color: isDone
                                ? AppTheme.subtleText
                                : isUrgent
                                    ? AppTheme.emerald
                                    : AppTheme.mutedText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            task.type.label.toUpperCase(),
                            style: TextStyle(
                              color: isDone
                                  ? AppTheme.subtleText
                                  : isUrgent
                                      ? AppTheme.emerald
                                      : AppTheme.mutedText,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '• ${task.formattedDate}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.subtleText,
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),

                      // Deliverable Title
                      Text(
                        task.title,
                        style: TextStyle(
                          color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                          decorationColor: AppTheme.subtleText,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Countdown Badge (crisp, flat, no glow)
                      _buildCountdownBadge(isDone, isUrgent, isOverdue),
                    ],
                  ),
                ),

                // Delete Action (compact, no overflow)
                SizedBox(
                  width: 24,
                  height: 24,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 15,
                      color: AppTheme.subtleText,
                    ),
                    padding: EdgeInsets.zero,
                    splashRadius: 14,
                    onPressed: onDelete,
                  ),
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
    Color borderColor;
    Color textColor;

    if (isDone) {
      bgColor = AppTheme.surfaceElevated;
      borderColor = AppTheme.borderSubtle;
      textColor = AppTheme.subtleText;
    } else if (isOverdue) {
      bgColor = AppTheme.errorSurface;
      borderColor = AppTheme.errorRed.withValues(alpha: 0.3);
      textColor = AppTheme.errorRed;
    } else if (isUrgent) {
      bgColor = AppTheme.emeraldSurface;
      borderColor = AppTheme.emeraldBorder;
      textColor = AppTheme.emerald;
    } else {
      bgColor = AppTheme.surfaceElevated;
      borderColor = AppTheme.border;
      textColor = AppTheme.mutedText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        task.countdownLabel,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: isUrgent && !isDone ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
