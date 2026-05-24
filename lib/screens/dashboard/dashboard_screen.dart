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
import '../../services/notification_service.dart';
import '../../models/notification_model.dart';

final auditServiceProvider = Provider((ref) => AuditService());
final recentLogsProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  
  // If admin, show all logs. If officer, show only their logs.
  return ref.watch(auditServiceProvider).getRecentLogs(
    userId: user.role == 'admin' ? null : user.uid,
  );
});

final notificationServiceProvider = Provider((ref) => NotificationService());
final notificationsProvider = StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(notificationServiceProvider).getNotifications(user.uid);
});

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
    final notificationsAsync = ref.watch(notificationsProvider);

    // Calculate stats
    final pendingFilesCount = filesAsync.value?.where((f) {
      if (user?.role == 'admin') return f.status == 'pending';
      return f.status == 'pending' && (f.assignedTo == user?.uid || f.department == user?.department);
    }).length ?? 0;

    final activeTasksCount  = tasksAsync.value?.where((t) {
      if (user?.role == 'admin') return t.status != 'completed';
      return t.status != 'completed' && t.assignedTo == user?.uid;
    }).length ?? 0;

    final pendingLettersCount = lettersAsync.value?.where((l) {
      if (user?.role == 'admin') return l.status == 'pending';
      return l.status == 'pending' && (l.toName == user?.name || l.toDept == user?.department);
    }).length ?? 0;

    final todayMeetingsCount = meetingsAsync.value?.where((m) {
      final now = DateTime.now();
      final isToday = m.dateTime.year == now.year && m.dateTime.month == now.month && m.dateTime.day == now.day;
      if (user?.role == 'admin') return isToday;
      return isToday && m.participants.contains(user?.name);
    }).length ?? 0;

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Dashboard'),
        commandBar: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _NotificationButton(notificationsAsync: notificationsAsync),
            const SizedBox(width: 8),
          ],
        ),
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
              color: FluentTheme.of(context).brightness == Brightness.dark ? const Color(0xFF333333) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                )
              ],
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
                                style: const TextStyle(fontSize: 12),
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
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Error loading activity: $e', style: const TextStyle(fontSize: 12)),
                  ),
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
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF333333) : Colors.white;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: TextStyle(fontSize: 12, color: theme.typography.body?.color?.withValues(alpha: 0.6))),
          ]),
        ]),
      ),
    );
  }
}

class _NotificationButton extends ConsumerWidget {
  final AsyncValue<List<NotificationModel>> notificationsAsync;
  const _NotificationButton({required this.notificationsAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = notificationsAsync.value?.where((n) => !n.isRead).length ?? 0;

    return DropDownButton(
      leading: Icon(
        unreadCount > 0 ? FluentIcons.ringer_solid : FluentIcons.ringer,
        color: unreadCount > 0 ? const Color(0xFFE74C3C) : null,
        size: 20,
      ),
      title: Text(unreadCount > 0 ? '$unreadCount New' : 'Notifications'),
      items: notificationsAsync.when(
        data: (list) {
          if (list.isEmpty) return [MenuFlyoutItem(text: const Text('No notifications'), onPressed: null)];
          return list.map((n) => MenuFlyoutItem(
            text: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                Text(n.body, style: const TextStyle(fontSize: 11)),
              ],
            ),
            onPressed: () {
              ref.read(notificationServiceProvider).markAsRead(n.id);
            },
          )).toList();
        },
        loading: () => [MenuFlyoutItem(text: const Text('Loading...'), onPressed: null)],
        error: (e, _) => [MenuFlyoutItem(text: Text('Error: $e'), onPressed: null)],
      ),
    );
  }
}