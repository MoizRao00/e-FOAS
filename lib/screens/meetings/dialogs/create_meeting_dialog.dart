
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' hide Colors, ButtonStyle, FilledButton;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/meeting_provider.dart';

class CreateMeetingDialog extends ConsumerStatefulWidget {
  const CreateMeetingDialog({super.key});
  @override
  ConsumerState<CreateMeetingDialog> createState() =>
      _CreateMeetingDialogState();
}

class _CreateMeetingDialogState extends ConsumerState<CreateMeetingDialog> {
  final _titleCtrl       = TextEditingController();
  final _venueCtrl       = TextEditingController();
  final _agendaCtrl      = TextEditingController();
  final _participantCtrl = TextEditingController();

  DateTime     _date         = DateTime.now().add(const Duration(days: 1));
  TimeOfDay    _time         = const TimeOfDay(hour: 10, minute: 0);
  List<String> _participants = [];
  bool         _loading      = false;
  String?      _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _venueCtrl.dispose();
    _agendaCtrl.dispose();
    _participantCtrl.dispose();
    super.dispose();
  }

  void _addParticipant() {
    final name = _participantCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _participants.add(name);
      _participantCtrl.clear();
    });
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Title is required.');
      return;
    }

    final meetingDateTime = DateTime(
      _date.year, _date.month, _date.day, _time.hour, _time.minute,
    );

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(meetingServiceProvider).createMeeting(
        title:         _titleCtrl.text.trim(),
        dateTime:      meetingDateTime,
        venue:         _venueCtrl.text.trim().isEmpty
            ? 'Conference Room' : _venueCtrl.text.trim(),
        agenda:        _agendaCtrl.text.trim(),
        participants:  _participants.isEmpty ? [user.name] : _participants,
        createdBy:     user.uid,
        createdByName: user.name,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'Failed to schedule meeting: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('Schedule Meeting'),
      constraints: const BoxConstraints(maxWidth: 500),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Meeting Title *'),
            const SizedBox(height: 6),
            TextBox(controller: _titleCtrl,
                placeholder: 'Enter meeting title'),
            const SizedBox(height: 14),

            _label('Venue'),
            const SizedBox(height: 6),
            TextBox(controller: _venueCtrl,
                placeholder: 'e.g. Conference Room A'),
            const SizedBox(height: 14),

            // Date & Time
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Date'),
                    const SizedBox(height: 6),
                    DatePicker(
                      selected: _date,
                      onChanged: (d) => setState(() => _date = d),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Time'),
                    const SizedBox(height: 6),
                    TimePicker(
                      selected: DateTime(2000, 1, 1, _time.hour, _time.minute),
                      onChanged: (t) => setState(() =>
                      _time = TimeOfDay(hour: t.hour, minute: t.minute)),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 14),

            _label('Agenda'),
            const SizedBox(height: 6),
            TextBox(controller: _agendaCtrl,
                placeholder: 'Meeting agenda...', maxLines: 3),
            const SizedBox(height: 14),

            // Participants
            _label('Participants'),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: TextBox(
                  controller: _participantCtrl,
                  placeholder: 'Add participant name',
                  onSubmitted: (_) => _addParticipant(),
                ),
              ),
              const SizedBox(width: 8),
              Button(
                onPressed: _addParticipant,
                child: const Icon(FluentIcons.add, size: 14),
              ),
            ]),
            if (_participants.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6,
                children: _participants.map((p) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5FB),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD6EAF8)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(p, style: const TextStyle(
                        fontSize: 12, color: Color(0xFF1B4F72))),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _participants.remove(p)),
                      child: const Icon(FluentIcons.chrome_close,
                          size: 10, color: Color(0xFF1B4F72)),
                    ),
                  ]),
                )).toList(),
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: const TextStyle(
                      color: Color(0xFFE74C3C), fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        Button(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          style: ButtonStyle(backgroundColor:
          WidgetStateProperty.all(const Color(0xFF1B4F72))),
          child: _loading
              ? const SizedBox(width: 16, height: 16,
              child: ProgressRing(strokeWidth: 2))
              : Text('Schedule',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  static Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50)));
}