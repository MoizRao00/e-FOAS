import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/meeting_provider.dart';

class CreateMeetingDialog extends ConsumerStatefulWidget {
  const CreateMeetingDialog({super.key});

  @override
  ConsumerState<CreateMeetingDialog> createState() => _CreateMeetingDialogState();
}

class _CreateMeetingDialogState extends ConsumerState<CreateMeetingDialog> {
  final _titleCtrl  = TextEditingController();
  final _venueCtrl  = TextEditingController();
  final _agendaCtrl = TextEditingController();
  
  DateTime _dateTime = DateTime.now().add(const Duration(hours: 1));
  final List<UserModel> _selectedParticipants = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _venueCtrl.dispose();
    _agendaCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    if (_titleCtrl.text.isEmpty || _selectedParticipants.isEmpty) {
      setState(() => _error = 'Title and at least one participant are required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(meetingServiceProvider).createMeeting(
        title:        _titleCtrl.text.trim(),
        dateTime:     _dateTime,
        venue:        _venueCtrl.text.trim(),
        agenda:       _agendaCtrl.text.trim(),
        participants: _selectedParticipants.map((p) => p.name).toList(),
        createdBy:    user.uid,
        createdByName: user.name,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return ContentDialog(
      title: const Text('Schedule New Meeting'),
      constraints: const BoxConstraints(maxWidth: 500),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Meeting Title *'),
            TextBox(controller: _titleCtrl, placeholder: 'Agenda summary'),
            const SizedBox(height: 12),

            _label('Venue'),
            TextBox(controller: _venueCtrl, placeholder: 'Conference Room / Online'),
            const SizedBox(height: 12),

            _label('Date & Time'),
            DatePicker(
              selected: _dateTime,
              onChanged: (v) => setState(() => _dateTime = DateTime(v.year, v.month, v.day, _dateTime.hour, _dateTime.minute)),
            ),
            const SizedBox(height: 8),
            TimePicker(
              selected: _dateTime,
              onChanged: (v) => setState(() => _dateTime = DateTime(_dateTime.year, _dateTime.month, _dateTime.day, v.hour, v.minute)),
            ),
            const SizedBox(height: 12),

            _label('Participants *'),
            usersAsync.when(
              data: (users) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...users.map((u) {
                    final isSelected = _selectedParticipants.any((p) => p.uid == u.uid);
                    return ToggleButton(
                      checked: isSelected,
                      onChanged: (v) {
                        setState(() {
                          if (v!) {
                            _selectedParticipants.add(u);
                          } else {
                            _selectedParticipants.removeWhere((p) => p.uid == u.uid);
                          }
                        });
                      },
                      child: Text(u.name),
                    );
                  }),
                ],
              ),
              loading: () => const ProgressBar(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 12),

            _label('Agenda details'),
            TextBox(
              controller: _agendaCtrl,
              placeholder: 'Add meeting points...',
              maxLines: 3,
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        Button(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading ? const ProgressRing(strokeWidth: 2) : const Text('Schedule Meeting'),
        ),
      ],
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
  );
}
