import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/chapter_model.dart';
import 'pressable_scale.dart';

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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isDone ? AppTheme.borderSubtle : AppTheme.border,
          width: 1,
        ),
      ),
      child: PressableScale(
        onTap: () => onToggle(!isDone),
        borderRadius: BorderRadius.circular(6),
        pressedScale: 0.985,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              // High-Tech Cyber Checkbox
              AnimatedContainer(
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
              const SizedBox(width: 10),

              // Technical Tag (CH_01)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Text(
                  'CH_$chFormatted',
                  style: AppTheme.monoStyle(
                    color: isDone ? AppTheme.subtleText : AppTheme.emerald,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Chapter Title
              Expanded(
                child: Text(
                  chapter.title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: AppTheme.bodyStyle(
                    color: isDone ? AppTheme.mutedText : AppTheme.alabaster,
                    fontSize: 13,
                    fontWeight: isDone ? FontWeight.w400 : FontWeight.w600,
                  ).copyWith(
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    decorationColor: AppTheme.subtleText,
                  ),
                ),
              ),

              // Delete Button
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
}
