import 'package:diary_despatch_system/screens/meetings/widgets/meeting_card.dart';
import 'package:diary_despatch_system/screens/meetings/widgets/meeting_detail_panel.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/meeting_provider.dart';
import 'dialogs/create_meeting_dialog.dart';

class MeetingsScreen extends ConsumerWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meetingsAsync    = ref.watch(meetingsProvider);
    final selectedMeeting  = ref.watch(selectedMeetingProvider);

    void openCreate() => showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (_, a, __, c) =>
          FadeTransition(opacity: a, child: c),
      pageBuilder: (_, __, ___) => const CreateMeetingDialog(),
    );

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Meeting Scheduler'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('Schedule Meeting'),
              onPressed: openCreate,
            ),
          ],
        ),
      ),
      content: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 1000;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: meetingsAsync.when(
                  loading: () => const Center(child: ProgressRing()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (meetings) {
                    if (meetings.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(FluentIcons.calendar, size: 56,
                                color: Color(0xFFBDC3C7)),
                            SizedBox(height: 12),
                            Text('No meetings scheduled',
                                style: TextStyle(
                                    color: Color(0xFF95A5A6), fontSize: 15)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: meetings.length,
                      itemBuilder: (_, i) => MeetingCard(
                        meeting: meetings[i],
                        isSelected: !isNarrow && selectedMeeting?.id == meetings[i].id,
                        onTap: () {
                          ref.read(selectedMeetingProvider.notifier).state = meetings[i];
                          if (isNarrow) {
                            showDialog(
                              context: context,
                              builder: (_) => ContentDialog(
                                constraints: const BoxConstraints(maxWidth: 400),
                                content: MeetingDetailPanel(meeting: meetings[i]),
                                actions: [
                                  Button(
                                    child: const Text('Close'),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              if (!isNarrow && selectedMeeting != null)
                MeetingDetailPanel(meeting: selectedMeeting),
            ],
          );
        }
      ),
    );
  }
}