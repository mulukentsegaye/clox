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
                height: 2,
                color: AppTheme.border,
              ),
            ),
            const SizedBox(height: 16),

            Text(
              '// INITIALIZE_MODULE',
              style: AppTheme.monoStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.emerald,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Configure academic subject telemetry and syllabus targets.',
              style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Course Name
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: AppTheme.monoStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'MODULE_NAME',
                hintText: 'e.g. Operating Systems',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'MODULE_NAME required';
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
                    style: AppTheme.monoStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      labelText: 'MODULE_CODE',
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
                    style: AppTheme.monoStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      labelText: 'TOTAL_CH',
                      hintText: '6',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text('[ INITIALIZE MODULE ]', style: AppTheme.monoStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
