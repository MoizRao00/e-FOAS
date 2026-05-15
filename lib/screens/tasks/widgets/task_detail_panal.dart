
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/task_model.dart';
import '../../../providers/task_provider.dart';

class TaskDetailPanel extends ConsumerWidget {
  final TaskModel task;
  const TaskDetailPanel({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priority = _priorityColor(task.priority);

    return Container(
      width: 300,
      margin: const EdgeInsets.fromLTRB(0, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 10)],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: priority,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(children: [
              const Icon(FluentIcons.task_list, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Task Details',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: const Icon(FluentIcons.chrome_close,
                    color: Colors.white, size: 12),
                onPressed: () =>
                ref.read(selectedTaskProvider.notifier).state = null,
              ),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow('Title',       task.title),
                  _InfoRow('Priority',    task.priority.toUpperCase()),
                  _InfoRow('Assigned To', task.assignedToName),
                  _InfoRow('Created By',  task.createdByName),
                  _InfoRow('Department',  task.department),
                  _InfoRow('Due Date',
                      DateFormat('dd MMM yyyy').format(task.dueDate)),
                  _InfoRow('Created',
                      DateFormat('dd MMM yyyy').format(task.createdAt)),
                  if (task.isOverdue)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE74C3C).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: const Color(0xFFE74C3C).withOpacity(0.3)),
                      ),
                      child: const Row(children: [
                        Icon(FluentIcons.error_badge,
                            color: Color(0xFFE74C3C), size: 14),
                        SizedBox(width: 6),
                        Text('This task is overdue!',
                            style: TextStyle(color: Color(0xFFE74C3C),
                                fontSize: 12, fontWeight: FontWeight.w600)),
                      ]),
                    ),

                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text('Description',
                        style: TextStyle(fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7F8C8D))),
                    const SizedBox(height: 4),
                    Text(task.description,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF2C3E50))),
                  ],

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text('Update Status',
                      style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7F8C8D))),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _StatusBtn('In Progress', const Color(0xFF2E86AB),
                            () => ref.read(taskServiceProvider)
                            .updateStatus(task.id, 'in_progress')),
                    _StatusBtn('Complete', const Color(0xFF27AE60),
                            () => ref.read(taskServiceProvider)
                            .updateStatus(task.id, 'completed')),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _priorityColor(String p) => switch (p) {
    'low'    => const Color(0xFF27AE60),
    'medium' => const Color(0xFFE67E22),
    'high'   => const Color(0xFFE74C3C),
    'urgent' => const Color(0xFF8E44AD),
    _        => const Color(0xFFE67E22),
  };

  static Widget _StatusBtn(String label, Color color, VoidCallback onPressed) =>
      Button(
        style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(color.withOpacity(0.1))),
        onPressed: onPressed,
        child: Text(label,
            style: TextStyle(color: color,
                fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 90,
          child: Text(label,
              style: const TextStyle(fontSize: 11,
                  color: Color(0xFF95A5A6), fontWeight: FontWeight.w600))),
      Expanded(child: Text(value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF2C3E50)))),
    ]),
  );
}