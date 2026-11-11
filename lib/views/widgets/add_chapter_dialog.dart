import 'package:flutter/material.dart';
import '../../core/theme.dart';

class AddChapterDialog extends StatefulWidget {
  final int nextChapterNumber;

  const AddChapterDialog({super.key, required this.nextChapterNumber});

  @override
  State<AddChapterDialog> createState() => _AddChapterDialogState();
}

class _AddChapterDialogState extends State<AddChapterDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _numberController;
  final _batchCountController = TextEditingController(text: '3');
  bool _isBatchMode = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Chapter ${widget.nextChapterNumber}');
    _numberController = TextEditingController(text: widget.nextChapterNumber.toString());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _numberController.dispose();
    _batchCountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isBatchMode) {
      final count = int.tryParse(_batchCountController.text.trim()) ?? 1;
      Navigator.of(context).pop({
        'isBatch': true,
        'count': count.clamp(1, 30),
      });
    } else {
      final title = _titleController.text.trim();
      final num = int.tryParse(_numberController.text.trim()) ?? widget.nextChapterNumber;
      if (title.isEmpty) return;

      Navigator.of(context).pop({
        'isBatch': false,
        'title': title,
        'number': num,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 32,
              height: 2,
              color: AppTheme.border,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isBatchMode ? '// BATCH_APPEND' : '// APPEND_CHAPTER',
                style: AppTheme.monoStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.emerald,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isBatchMode = !_isBatchMode),
                child: Text(
                  _isBatchMode ? '[ SINGLE_MODE ]' : '[ BATCH_MODE ]',
                  style: AppTheme.monoStyle(
                    color: AppTheme.emerald,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (!_isBatchMode) ...[
            TextFormField(
              controller: _titleController,
              autofocus: true,
              style: AppTheme.monoStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'CHAPTER_TITLE',
                hintText: 'e.g. Memory Management',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _numberController,
              keyboardType: TextInputType.number,
              style: AppTheme.monoStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'CHAPTER_INDEX',
              ),
            ),
          ] else ...[
            TextFormField(
              controller: _batchCountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: AppTheme.monoStyle(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'TOTAL_CHAPTERS_TO_APPEND',
                helperText: 'Appends CH_${widget.nextChapterNumber} .. CH_${widget.nextChapterNumber + (int.tryParse(_batchCountController.text) ?? 3) - 1}',
                helperStyle: AppTheme.monoStyle(color: AppTheme.subtleText, fontSize: 10),
              ),
            ),
          ],
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: _submit,
              child: Text(
                _isBatchMode ? '[ BATCH APPEND ]' : '[ APPEND CHAPTER ]',
                style: AppTheme.monoStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
