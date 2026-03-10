import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/id_generator.dart';
import '../../../services/firestore_paths.dart';
import '../../../shared/providers.dart';

class PomodoroPage extends ConsumerStatefulWidget {
  const PomodoroPage({
    super.key,
    this.sourceType,
    this.sourceId,
    this.sourceTitle,
    this.sourceSubject,
    this.assignmentId,
  });

  final String? sourceType;
  final String? sourceId;
  final String? sourceTitle;
  final String? sourceSubject;
  final String? assignmentId;

  @override
  ConsumerState<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends ConsumerState<PomodoroPage> {
  Timer? _timer;
  bool _isRunning = false;
  bool _isBreak = false;
  int _secondsLeft = AppConstants.pomodoroFocusMinutes * 60;
  int _completedCycles = 0;
  bool _isSavingProgress = false;
  DateTime? _currentFocusStartedAt;
  int _recordedFocusSecondsInCycle = 0;

  Future<void> _recordUnrecordedFocusMinutes() async {
    if (_isBreak) return;

    final elapsedFocusSeconds = (AppConstants.pomodoroFocusMinutes * 60) - _secondsLeft;
    final unrecordedSeconds = elapsedFocusSeconds - _recordedFocusSecondsInCycle;
    final minutesToRecord = unrecordedSeconds ~/ 60;

    if (minutesToRecord <= 0) return;

    await _recordFocusCompletion(minutesToRecord);
    _recordedFocusSecondsInCycle += minutesToRecord * 60;
  }

  void _toggle() {
    if (_isRunning) {
      _timer?.cancel();
      unawaited(_recordUnrecordedFocusMinutes());
      setState(() {
        _isRunning = false;
        _currentFocusStartedAt = null;
      });
      return;
    }

    if (!_isBreak && _currentFocusStartedAt == null) {
      _currentFocusStartedAt = DateTime.now();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft == 0) {
        if (_isBreak) {
          setState(() {
            _isBreak = false;
            _secondsLeft = AppConstants.pomodoroFocusMinutes * 60;
            _recordedFocusSecondsInCycle = 0;
          });
          _currentFocusStartedAt = DateTime.now();
        } else {
          unawaited(_recordUnrecordedFocusMinutes());
          setState(() {
            _completedCycles += 1;
            _isBreak = true;
            _secondsLeft = AppConstants.pomodoroBreakMinutes * 60;
            _recordedFocusSecondsInCycle = 0;
          });
          _currentFocusStartedAt = null;
        }
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });

    setState(() => _isRunning = true);
  }

  void _reset() {
    _timer?.cancel();
    unawaited(_recordUnrecordedFocusMinutes());
    setState(() {
      _isRunning = false;
      _isBreak = false;
      _secondsLeft = AppConstants.pomodoroFocusMinutes * 60;
      _currentFocusStartedAt = null;
      _recordedFocusSecondsInCycle = 0;
    });
  }

  Future<void> _recordFocusCompletion(int minutes) async {
    if (_isSavingProgress) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    setState(() => _isSavingProgress = true);

    final firestore = ref.read(firestoreProvider);
    final batch = firestore.batch();
    final now = DateTime.now();
    final startedAt = _currentFocusStartedAt ?? now.subtract(Duration(minutes: minutes));

    final pomodoroRef = firestore
      .collection(FirestorePaths.pomodoroSessions(userId))
        .doc(newId());

    batch.set(pomodoroRef, {
      'type': 'focus',
      'sourceType': widget.sourceType ?? 'general',
      'sourceId': widget.sourceId ?? '',
      'title': widget.sourceTitle ?? 'General focus',
      'subject': widget.sourceSubject ?? '',
      'focusMinutes': minutes,
      'startedAt': Timestamp.fromDate(startedAt),
      'completedAt': Timestamp.fromDate(now),
      'createdAt': FieldValue.serverTimestamp(),
      'progressRecorded': true,
    });

    if ((widget.sourceType ?? '') == 'study_session' && (widget.sourceId ?? '').isNotEmpty) {
      final sessionRef = firestore.doc('${FirestorePaths.studySessions(userId)}/${widget.sourceId!}');
      batch.set(sessionRef, {
        'actualFocusMinutes': FieldValue.increment(minutes),
        'lastProgressAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    if (widget.assignmentId != null && widget.assignmentId!.isNotEmpty) {
      final assignmentRef = firestore.doc(FirestorePaths.assignment(userId, widget.assignmentId!));
      batch.set(assignmentRef, {
        'actualFocusMinutes': FieldValue.increment(minutes),
        'lastProgressAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final linkedSessions = await firestore
          .collection(FirestorePaths.studySessions(userId))
          .where('sourceId', isEqualTo: widget.assignmentId)
          .get();

      for (final doc in linkedSessions.docs) {
        batch.set(doc.reference, {
          'actualFocusMinutes': FieldValue.increment(minutes),
          'lastProgressAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }

    try {
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Focus session saved (+$minutes min)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to save focus progress: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingProgress = false);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Pomodoro Timer')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if ((widget.sourceId ?? '').isNotEmpty) ...[
                Text('Linked item', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(widget.sourceTitle ?? 'Focus item', style: Theme.of(context).textTheme.titleMedium),
                if ((widget.sourceSubject ?? '').isNotEmpty)
                  Text(widget.sourceSubject!, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 20),
              ],
              Text(_isBreak ? 'Break time' : 'Focus time', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 24),
              Text('$minutes:$seconds', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 16),
              Text('Completed cycles: $_completedCycles'),
              if (_isSavingProgress) ...[
                const SizedBox(height: 10),
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: _toggle,
                    icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(_isRunning ? 'Pause' : 'Start'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
