import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/task_model.dart';

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DeliverableType _selectedType = DeliverableType.assignment;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            shadowColor: Colors.transparent,
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.emerald,
              onPrimary: AppTheme.darkBg,
              surface: AppTheme.surface,
              onSurface: AppTheme.alabaster,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop({
        'title': _titleController.text.trim(),
        'type': _selectedType,
        'dueDate': _selectedDate,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final countdown = DateFormatter.getCountdownLabel(_selectedDate);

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
              '// SCHEDULE_DELIVERABLE',
              style: AppTheme.monoStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.emerald,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bind deadline telemetry to active academic syllabus module.',
              style: AppTheme.bodyStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Title
            TextFormField(
              controller: _titleController,
              autofocus: true,
              style: AppTheme.monoStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'TARGET_TITLE',
                hintText: 'e.g. Midterm 1: Sorting',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'TARGET_TITLE required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Type Selector
            Text(
              '// TARGET_TYPE',
              style: AppTheme.monoStyle(
                color: AppTheme.subtleText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: DeliverableType.values.map((type) {
                  final isSelected = type == _selectedType;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: isSelected,
                      label: Text('[ ${type.label.toUpperCase()} ]'),
                      labelStyle: AppTheme.monoStyle(
                        color: isSelected ? AppTheme.darkBg : AppTheme.mutedText,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                      selectedColor: AppTheme.emerald,
                      backgroundColor: AppTheme.surfaceElevated,
                      side: BorderSide(
                        color: isSelected ? AppTheme.emerald : AppTheme.border,
                      ),
                      onSelected: (_) => setState(() => _selectedType = type),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Due Date & Countdown Preview
            Text(
              '// DEADLINE_TELEMETRY',
              style: AppTheme.monoStyle(
                color: AppTheme.subtleText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.radar, size: 16, color: AppTheme.emerald),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormatter.formatReadable(_selectedDate),
                            style: AppTheme.monoStyle(
                              color: AppTheme.alabaster,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            countdown,
                            style: AppTheme.monoStyle(
                              color: AppTheme.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: AppTheme.subtleText),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text('[ SCHEDULE TARGET ]', style: AppTheme.monoStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
