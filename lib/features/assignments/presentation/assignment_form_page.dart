import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/id_generator.dart';
import '../../../models/assignment.dart';
import '../../../shared/providers.dart';

class AssignmentFormPage extends ConsumerStatefulWidget {
  const AssignmentFormPage({super.key});

  @override
  ConsumerState<AssignmentFormPage> createState() => _AssignmentFormPageState();
}

class _AssignmentFormPageState extends ConsumerState<AssignmentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _minutesController = TextEditingController(text: '60');
  DateTime _dueDate = DateTime.now().add(const Duration(days: 2));
  AssignmentPriority _priority = AssignmentPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final assignment = Assignment(
      id: newId(),
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
      status: AssignmentStatus.pending,
      estimatedMinutes: int.tryParse(_minutesController.text.trim()) ?? 60,
      actualFocusMinutes: 0,
      createdAt: DateTime.now(),
    );

    await ref.read(assignmentRepositoryProvider).saveAssignment(userId, assignment);

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New assignment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _subjectController,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter a subject' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Estimated minutes'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AssignmentPriority>(
                  initialValue: _priority,
                  items: AssignmentPriority.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                  onChanged: (value) => setState(() => _priority = value ?? AssignmentPriority.medium),
                  decoration: const InputDecoration(labelText: 'Priority'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due date'),
                  subtitle: Text(_dueDate.toLocal().toString().split(' ').first),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: _dueDate,
                    );
                    if (picked != null) setState(() => _dueDate = picked);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _save, child: const Text('Save assignment')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
