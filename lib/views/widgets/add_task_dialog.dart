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
              onPrimary: AppTheme.alabaster,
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
                height: 3,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'New Deliverable',
              style: TextStyle(
                color: AppTheme.alabaster,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add assignments, quizzes, or exams with deadline tracking.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Title
            TextFormField(
              controller: _titleController,
              autofocus: true,
              style: const TextStyle(color: AppTheme.alabaster, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Deliverable Title',
                hintText: 'e.g. Midterm 1: Sorting',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Type Selector
            const Text(
              'DELIVERABLE TYPE',
              style: TextStyle(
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
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            type.icon,
                            size: 13,
                            color: isSelected ? AppTheme.alabaster : AppTheme.mutedText,
                          ),
                          const SizedBox(width: 5),
                          Text(type.label),
                        ],
                      ),
                      labelStyle: TextStyle(
                        color: isSelected ? AppTheme.alabaster : AppTheme.mutedText,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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
            const Text(
              'DEADLINE',
              style: TextStyle(
                color: AppTheme.subtleText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.emerald),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormatter.formatReadable(_selectedDate),
                            style: const TextStyle(
                              color: AppTheme.alabaster,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            countdown,
                            style: const TextStyle(
                              color: AppTheme.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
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

            // Submit Button (0 shadow, clean flat style)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Add Deliverable'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
