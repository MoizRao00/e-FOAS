
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/meeting_model.dart';
import '../../../providers/meeting_provider.dart';

class MeetingDetailPanel extends ConsumerStatefulWidget {
  final MeetingModel meeting;
  const MeetingDetailPanel({super.key, required this.meeting});

  @override
  ConsumerState<MeetingDetailPanel> createState() =>
      _MeetingDetailPanelState();
}

class _MeetingDetailPanelState extends ConsumerState<MeetingDetailPanel> {
  late final TextEditingController _minutesCtrl;
  bool _savingMinutes = false;

  @override
  void initState() {
    super.initState();
    _minutesCtrl =
        TextEditingController(text: widget.meeting.minutes);
  }

  @override
  void dispose() {
    _minutesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveMinutes() async {
    setState(() => _savingMinutes = true);
    try {
      await ref.read(meetingServiceProvider)
          .addMinutes(widget.meeting.id, _minutesCtrl.text.trim());
    } finally {
      if (mounted) setState(() => _savingMinutes = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      margin: const EdgeInsets.fromLTRB(0, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 10)],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF1B4F72),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(children: [
              const Icon(FluentIcons.calendar,
                  color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(widget.meeting.title,
                    style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                icon: const Icon(FluentIcons.chrome_close,
                    color: Colors.white, size: 12),
                onPressed: () =>
                ref.read(selectedMeetingProvider.notifier).state = null,
              ),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow('Date',
                      DateFormat('dd MMM yyyy').format(widget.meeting.dateTime)),
                  _InfoRow('Time',
                      DateFormat('HH:mm').format(widget.meeting.dateTime)),
                  _InfoRow('Venue',    widget.meeting.venue),
                  _InfoRow('Organized by', widget.meeting.createdByName),
                  const SizedBox(height: 12),

                  // Participants
                  const Text('Participants',
                      style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7F8C8D))),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6,
                    children: widget.meeting.participants.map((p) =>
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF5FB),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD6EAF8)),
                          ),
                          child: Text(p,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF1B4F72))),
                        )
                    ).toList(),
                  ),

                  if (widget.meeting.agenda.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text('Agenda',
                        style: TextStyle(fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7F8C8D))),
                    const SizedBox(height: 4),
                    Text(widget.meeting.agenda,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF2C3E50))),
                  ],

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Minutes
                  const Text('Meeting Minutes',
                      style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7F8C8D))),
                  const SizedBox(height: 6),
                  TextBox(
                    controller: _minutesCtrl,
                    placeholder: 'Record meeting minutes here...',
                    maxLines: 5,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: ButtonStyle(backgroundColor:
                      WidgetStateProperty.all(const Color(0xFF27AE60))),
                      onPressed: _savingMinutes ? null : _saveMinutes,
                      child: _savingMinutes
                          ? const SizedBox(width: 14, height: 14,
                          child: ProgressRing(strokeWidth: 2))
                          : const Text('Save Minutes & Mark Complete',
                          style: TextStyle(color: Colors.white,
                              fontSize: 12)),
                    ),
                  ),

                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Button(
                      style: ButtonStyle(backgroundColor:
                      WidgetStateProperty.all(
                          const Color(0xFFE74C3C).withOpacity(0.1))),
                      onPressed: () => ref.read(meetingServiceProvider)
                          .updateStatus(widget.meeting.id, 'cancelled'),
                      child: const Text('Cancel Meeting',
                          style: TextStyle(color: Color(0xFFE74C3C),
                              fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      SizedBox(width: 90,
          child: Text(label,
              style: const TextStyle(fontSize: 11,
                  color: Color(0xFF95A5A6), fontWeight: FontWeight.w600))),
      Expanded(child: Text(value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF2C3E50)))),
    ]),
  );
}