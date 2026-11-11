import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/chapter_model.dart';

class ChapterTile extends StatelessWidget {
  final ChapterModel chapter;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const ChapterTile({
    super.key,
    required this.chapter,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = chapter.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDone ? AppTheme.surface.withValues(alpha: 0.6) : AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone ? AppTheme.borderSubtle : AppTheme.border,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onToggle(!isDone),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Minimalist Custom Checkbox
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDone ? AppTheme.emerald : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDone ? AppTheme.emerald : AppTheme.subtleText,
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: AppTheme.alabaster,
                        )
                      : null,
                ),
                const SizedBox(width: 14),

                // Chapter Number Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'CH ${chapter.chapterNumber}',
                    style: const TextStyle(
                      color: AppTheme.subtleText,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Chapter Title
                Expanded(
                  child: Text(
                    chapter.title,
                    style: TextStyle(
                      color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                      fontSize: 14,
                      fontWeight: isDone ? FontWeight.w400 : FontWeight.w500,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: AppTheme.mutedText,
                    ),
                  ),
                ),

                // Delete Button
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
}
