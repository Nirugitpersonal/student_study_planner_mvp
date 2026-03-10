import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/id_generator.dart';
import '../../../models/exam.dart';
import '../../../shared/providers.dart';

class ExamFormPage extends ConsumerStatefulWidget {
  const ExamFormPage({super.key});

  @override
  ConsumerState<ExamFormPage> createState() => _ExamFormPageState();
}

class _ExamFormPageState extends ConsumerState<ExamFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _syllabusController = TextEditingController(text: '5');
  final _preparedController = TextEditingController(text: '0');
  DateTime _examDate = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _syllabusController.dispose();
    _preparedController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final exam = Exam(
      id: newId(),
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      examDate: _examDate,
      syllabusUnits: int.tryParse(_syllabusController.text.trim()) ?? 5,
      preparedUnits: int.tryParse(_preparedController.text.trim()) ?? 0,
      createdAt: DateTime.now(),
    );

    try {
      await ref
          .read(examRepositoryProvider)
          .saveExam(userId, exam)
          .timeout(const Duration(seconds: 4));

      if (mounted) {
        context.go('/exams?saved=1');
      }
    } on TimeoutException {
      if (mounted) {
        context.go('/exams?saved=1');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving exam: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New exam')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Exam title'),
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
                  controller: _syllabusController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total syllabus units'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _preparedController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Prepared units'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exam date'),
                  subtitle: Text(_examDate.toLocal().toString().split(' ').first),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: _examDate,
                    );
                    if (picked != null) setState(() => _examDate = picked);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _save, child: const Text('Save exam')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
