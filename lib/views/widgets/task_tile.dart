import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/task_model.dart';
import 'pressable_scale.dart';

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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isUrgent && !isDone
              ? AppTheme.emeraldBorder
              : isDone
                  ? AppTheme.borderSubtle
                  : AppTheme.border,
          width: 1,
        ),
      ),
      child: PressableScale(
        onTap: () => onToggle(!isDone),
        borderRadius: BorderRadius.circular(6),
        pressedScale: 0.985,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Technical Checkbox
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOutCubic,
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isDone ? AppTheme.emerald : Colors.transparent,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: isDone ? AppTheme.emerald : AppTheme.subtleText,
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check,
                          size: 13,
                          color: AppTheme.darkBg,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Target Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Meta row
                    Row(
                      children: [
                        Text(
                          '[ ${task.type.label.toUpperCase()} ]',
                          style: AppTheme.monoStyle(
                            color: isDone
                                ? AppTheme.subtleText
                                : isUrgent
                                    ? AppTheme.emerald
                                    : AppTheme.mutedText,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '// ${task.formattedDate}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.monoStyle(
                              color: AppTheme.subtleText,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),

                    // Deliverable Title
                    Text(
                      task.title,
                      style: AppTheme.bodyStyle(
                        color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ).copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        decorationColor: AppTheme.subtleText,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Countdown Telemetry Badge
                    _buildCountdownBadge(isDone, isUrgent, isOverdue),
                  ],
                ),
              ),

              // Delete Action
              SizedBox(
                width: 26,
                height: 26,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 14,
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
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        task.countdownLabel,
        style: AppTheme.monoStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: isUrgent && !isDone ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }
}
