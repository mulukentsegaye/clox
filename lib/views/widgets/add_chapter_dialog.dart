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
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isBatchMode ? 'Batch Chapters' : 'Add Chapter',
                style: const TextStyle(
                  color: AppTheme.alabaster,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isBatchMode = !_isBatchMode),
                child: Text(
                  _isBatchMode ? 'Single Mode' : 'Batch Add',
                  style: const TextStyle(
                    color: AppTheme.emerald,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Chapter Title',
                hintText: 'e.g. Memory Management',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _numberController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Chapter Number',
              ),
            ),
          ] else ...[
            TextFormField(
              controller: _batchCountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Number of Chapters',
                helperText: 'Appends CH.${widget.nextChapterNumber} to CH.${widget.nextChapterNumber + (int.tryParse(_batchCountController.text) ?? 3) - 1}',
                helperStyle: const TextStyle(color: AppTheme.subtleText, fontSize: 11),
              ),
            ),
          ],
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 44,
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
