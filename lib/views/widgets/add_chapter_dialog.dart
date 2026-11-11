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
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isBatchMode ? 'Batch Add Chapters' : 'Add Chapter',
                style: const TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _isBatchMode = !_isBatchMode),
                child: Text(
                  _isBatchMode ? 'Switch to Single' : 'Batch Add',
                  style: const TextStyle(color: AppTheme.emerald, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!_isBatchMode) ...[
            TextFormField(
              controller: _titleController,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Chapter Title',
                hintText: 'e.g. Memory Management',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _numberController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Chapter Number',
              ),
            ),
          ] else ...[
            TextFormField(
              controller: _batchCountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Number of Chapters to Add',
                helperText: 'Will append numbered chapters starting from CH ${widget.nextChapterNumber}',
                helperStyle: const TextStyle(color: AppTheme.subtleText, fontSize: 12),
              ),
            ),
          ],
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: Text(_isBatchMode ? 'Add Chapters' : 'Add Chapter'),
            ),
          ),
        ],
      ),
    );
  }
}
