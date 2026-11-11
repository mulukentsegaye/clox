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
    final chFormatted = chapter.chapterNumber.toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDone ? AppTheme.surface.withValues(alpha: 0.5) : AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDone ? AppTheme.borderSubtle : AppTheme.border,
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
              children: [
                // Minimalist Flat Checkbox
                AnimatedContainer(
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
                const SizedBox(width: 12),

                // Index Tag (JetBrains Mono CH.01)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Text(
                    'CH.$chFormatted',
                    style: AppTheme.monoStyle(
                      color: AppTheme.subtleText,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Title (DM Sans)
                Expanded(
                  child: Text(
                    chapter.title,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: AppTheme.bodyStyle(
                      color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                      fontSize: 13,
                      fontWeight: isDone ? FontWeight.w400 : FontWeight.w500,
                    ).copyWith(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: AppTheme.subtleText,
                    ),
                  ),
                ),

                // Delete Button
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
}
