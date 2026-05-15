import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/auth_provider.dart';
import '../../providers/file_provider.dart';
import '../../providers/letter_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../services/audit_service.dart';

final auditServiceProvider = Provider((ref) => AuditService());
final recentLogsProvider = StreamProvider((ref) => ref.watch(auditServiceProvider).getRecentLogs());

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    // Watch streams for counts
    final filesAsync   = ref.watch(filesProvider);
    final lettersAsync = ref.watch(lettersProvider);
    final tasksAsync   = ref.watch(tasksProvider);
    final meetingsAsync = ref.watch(meetingsProvider);
    final logsAsync    = ref.watch(recentLogsProvider);

    // Calculate stats
    final pendingFilesCount = filesAsync.value?.where((f) => f.status == 'pending').length ?? 0;
    final activeTasksCount  = tasksAsync.value?.where((t) => t.status != 'completed').length ?? 0;
    final pendingLettersCount = lettersAsync.value?.where((l) => l.status == 'pending').length ?? 0;
    final todayMeetingsCount = meetingsAsync.value?.where((m) {
      final now = DateTime.now();
      return m.dateTime.year == now.year && m.dateTime.month == now.month && m.dateTime.day == now.day;
    }).length ?? 0;

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Dashboard'),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Greeting
          Text('Welcome, ${user?.name ?? '...'}!',
              style: FluentTheme.of(context).typography.title),
          const SizedBox(height: 4),
          Text('${user?.designation} • ${user?.department}',
              style: FluentTheme.of(context).typography.body),
          const SizedBox(height: 28),

          // Stats
          Row(children: [
            _StatCard(title: 'Pending Files',    value: '$pendingFilesCount', icon: FluentIcons.document,   color: const Color(0xFF1B4F72)),
            const SizedBox(width: 16),
            _StatCard(title: 'Active Tasks',     value: '$activeTasksCount', icon: FluentIcons.task_list, color: const Color(0xFF27AE60)),
            const SizedBox(width: 16),
            _StatCard(title: 'Pending Letters',  value: '$pendingLettersCount', icon: FluentIcons.mail,        color: const Color(0xFFE67E22)),
            const SizedBox(width: 16),
            _StatCard(title: "Today's Meetings", value: '$todayMeetingsCount', icon: FluentIcons.calendar,    color: const Color(0xFF8E44AD)),
          ]),
          const SizedBox(height: 28),

          // Recent activity
          const Text('Recent Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10)],
            ),
            child: logsAsync.when(
              data: (logs) {
                if (logs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(children: [
                      Icon(FluentIcons.history, size: 40, color: Color(0xFFBDC3C7)),
                      SizedBox(height: 12),
                      Text('No recent activity', style: TextStyle(color: Color(0xFF95A5A6))),
                    ]),
                  );
                }
                return Column(
                  children: logs.map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(FluentIcons.info, size: 14, color: Color(0xFF1B4F72)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${log['userName']} ${log['action']} ${log['targetName']}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          log['timestamp'] != null 
                              ? DateFormat('dd MMM, HH:mm').format((log['timestamp'] as Timestamp).toDate())
                              : '...',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF95A5A6)),
                        ),
                      ],
                    ),
                  )).toList(),
                );
              },
              loading: () => const Center(child: ProgressRing()),
              error: (e, _) => Text('Error: $e'),
            ),
          ),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value,
    required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(
              color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D))),
          ]),
        ]),
      ),
    );
  }
}