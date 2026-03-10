import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_settings.dart';
import '../../../shared/presentation/branding.dart';
import '../../../services/firestore_paths.dart';
import '../../../shared/providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static const List<int> _dailyOptions = [30, 60, 90, 120, 180];
  int? _selectedDailyMinutes;
  bool _isSaving = false;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final doc = await ref
        .read(firestoreProvider)
      .doc(FirestorePaths.setting(userId, 'preferences'))
        .get();

    final settings = doc.data() == null
        ? UserSettings.defaults()
        : UserSettings.fromMap(doc.data()!);

    if (mounted) {
      setState(() => _selectedDailyMinutes = settings.dailyStudyTargetMinutes);
    }
  }

  Future<void> _saveDailyMinutes(int minutes) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    setState(() {
      _selectedDailyMinutes = minutes;
      _isSaving = true;
    });

    try {
      final docRef = ref.read(firestoreProvider).doc(FirestorePaths.setting(userId, 'preferences'));
      final existing = await docRef.get();
      final current = existing.data() == null
          ? UserSettings.defaults()
          : UserSettings.fromMap(existing.data()!);

      final updated = UserSettings(
        dailyStudyTargetMinutes: minutes,
        preferredStudyStartHour: current.preferredStudyStartHour,
        preferredStudyEndHour: current.preferredStudyEndHour,
        notificationsEnabled: current.notificationsEnabled,
      );

      await docRef.set(updated.toMap());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to save settings: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedDailyMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _isSigningOut
                ? null
                : () async {
                    setState(() => _isSigningOut = true);
                    try {
                      await ref.read(authServiceProvider).signOut();
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Logout failed: $e')),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() => _isSigningOut = false);
                      }
                    }
                  },
            icon: _isSigningOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.schedule),
            title: Text('Daily study time'),
            subtitle: Text('Used when generating study sessions'),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _dailyOptions
                .map(
                  (minutes) => ChoiceChip(
                    label: Text('$minutes min'),
                    selected: selected == minutes,
                    onSelected: _isSaving ? null : (_) => _saveDailyMinutes(minutes),
                  ),
                )
                .toList(),
          ),
          if (_isSaving) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Push notifications'),
            subtitle: Text('Connect Firebase Cloud Messaging and local notifications next'),
          ),
          const ListTile(
            leading: Icon(Icons.credit_card_outlined),
            title: Text('Stripe subscriptions'),
            subtitle: Text('Add premium billing once core retention is validated'),
          ),
          const ListTile(
            leading: Icon(Icons.chat_bubble_outline),
            title: Text('Chat'),
            subtitle: Text('Can be added later with Firestore chat or Stream'),
          ),
        ],
      ),
      bottomNavigationBar: const PoweredByFooter(),
    );
  }
}
