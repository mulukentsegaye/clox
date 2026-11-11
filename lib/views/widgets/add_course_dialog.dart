import 'package:flutter/material.dart';
import '../../core/theme.dart';

class AddCourseDialog extends StatefulWidget {
  const AddCourseDialog({super.key});

  @override
  State<AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _chaptersCountController = TextEditingController(text: '6');

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _chaptersCountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final code = _codeController.text.trim().isEmpty ? null : _codeController.text.trim();
      final chapters = int.tryParse(_chaptersCountController.text.trim()) ?? 0;

      Navigator.of(context).pop({
        'name': name,
        'code': code,
        'chapters': chapters,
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
      child: Form(
        key: _formKey,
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

            const Text(
              'New Course',
              style: TextStyle(
                color: AppTheme.alabaster,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add a course and target chapters to monitor syllabus progress.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Course Name
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Course Name',
                hintText: 'e.g. Operating Systems',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Course name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Code & Total Chapters row
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Code',
                      hintText: 'CS 350',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _chaptersCountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Chapters',
                      hintText: '6',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Submit Button (0 shadow, clean flat style)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Add Course'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
