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
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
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

            const Text(
              'Add New Course',
              style: TextStyle(
                color: AppTheme.alabaster,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a university course with target chapters to track progress.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Course Name
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Course / Subject Name',
                hintText: 'e.g. Operating Systems',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter a course name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Code & Total Chapters row
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
                    decoration: const InputDecoration(
                      labelText: 'Code (Optional)',
                      hintText: 'CS 350',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _chaptersCountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: AppTheme.alabaster, fontSize: 14),
                    decoration: const InputDecoration(
                      labelText: 'Total Chapters',
                      hintText: '6',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Create Course'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
