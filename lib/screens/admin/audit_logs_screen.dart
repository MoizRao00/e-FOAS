import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../dashboard/dashboard_screen.dart';

class AuditLogsScreen extends ConsumerWidget {
  const AuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(recentLogsProvider);

    return ScaffoldPage(
      header: const PageHeader(
        title: Text('System Activity Trail'),
      ),
      content: logsAsync.when(
        data: (logs) {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFECF0F1)),
                ),
                child: Row(
                  children: [
                    const Icon(FluentIcons.history, size: 16, color: Color(0xFF1B4F72)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${log['userName']} ${log['action']} ${log['targetName']}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          Text(
                            'User ID: ${log['userId']}',
                            style: const TextStyle(fontSize: 10, color: Color(0xFF95A5A6)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      log['timestamp'] != null 
                          ? DateFormat('dd MMM yyyy, HH:mm').format((log['timestamp'] as Timestamp).toDate())
                          : '...',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF7F8C8D)),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: ProgressRing()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
