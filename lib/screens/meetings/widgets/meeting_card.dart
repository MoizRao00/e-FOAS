import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/meeting_model.dart';
import '../../../providers/meeting_provider.dart';

class MeetingCard extends ConsumerWidget {
  final MeetingModel meeting;
  final bool         isSelected;
  final VoidCallback onTap;

  const MeetingCard({super.key, required this.meeting,
    required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusMeta = _statusMeta(meeting.status);

    final cardColor = isSelected 
        ? (isDark ? const Color(0xFF1F3D4D) : const Color(0xFFEBF5FB))
        : (isDark ? const Color(0xFF333333) : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: statusMeta.color, width: 4),
                top:    BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
                right:  BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
                bottom: BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Date block
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: statusMeta.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat('dd').format(meeting.dateTime),
                            style: TextStyle(fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: statusMeta.color)),
                        Text(DateFormat('MMM').format(meeting.dateTime),
                            style: TextStyle(fontSize: 11,
                                color: statusMeta.color)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                          Expanded(
                            child: Text(meeting.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusMeta.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(statusMeta.label,
                                style: TextStyle(color: statusMeta.color,
                                    fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: Icon(FluentIcons.delete, size: 14,
                                color: const Color(0xFFE74C3C).withValues(alpha: 0.8)),
                            onPressed: () async {
                              await ref.read(meetingServiceProvider)
                                  .deleteMeeting(meeting.id);
                              ref.read(selectedMeetingProvider.notifier)
                                  .state = null;
                            },
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(FluentIcons.clock, size: 12,
                              color: Color(0xFF95A5A6)),
                          const SizedBox(width: 4),
                          Text(DateFormat('HH:mm').format(meeting.dateTime),
                              style: const TextStyle(fontSize: 12,
                                  color: Color(0xFF7F8C8D))),
                          const SizedBox(width: 12),
                          const Icon(FluentIcons.location, size: 12,
                              color: Color(0xFF95A5A6)),
                          const SizedBox(width: 4),
                          Text(meeting.venue,
                              style: const TextStyle(fontSize: 12,
                                  color: Color(0xFF7F8C8D))),
                          const SizedBox(width: 12),
                          const Icon(FluentIcons.people, size: 12,
                              color: Color(0xFF95A5A6)),
                          const SizedBox(width: 4),
                          Text('${meeting.participants.length} participants',
                              style: const TextStyle(fontSize: 12,
                                  color: Color(0xFF7F8C8D))),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static _Meta _statusMeta(String s) => switch (s) {
    'scheduled' => _Meta('Scheduled', const Color(0xFF2E86AB)),
    'completed' => _Meta('Completed', const Color(0xFF27AE60)),
    'cancelled' => _Meta('Cancelled', const Color(0xFFE74C3C)),
    _           => _Meta('Scheduled', const Color(0xFF2E86AB)),
  };
}

class _Meta {
  final String label;
  final Color  color;
  const _Meta(this.label, this.color);
}
