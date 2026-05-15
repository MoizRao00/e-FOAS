
import 'package:diary_despatch_system/providers/task_provider.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/task_model.dart';

class TaskCard extends ConsumerWidget {
  final TaskModel    task;
  final bool         isSelected;
  final VoidCallback onTap;

  const TaskCard({super.key, required this.task,
    required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priority = _priorityMeta(task.priority);
    final status   = _statusMeta(task.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEBF5FB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(color: priority.color, width: 4),
            top:    BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
            right:  BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
            bottom: BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
          ),
          boxShadow: const [BoxShadow(color: Color(0x0A000000),
              blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                // Priority badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: priority.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(priority.label.toUpperCase(),
                      style: TextStyle(color: priority.color,
                          fontSize: 10, fontWeight: FontWeight.bold,
                          letterSpacing: 0.5)),
                ),
                const SizedBox(width: 8),
                if (task.isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('OVERDUE',
                        style: TextStyle(color: Color(0xFFE74C3C),
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status.label,
                      style: TextStyle(color: status.color,
                          fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(FluentIcons.delete, size: 14,
                      color: Color(0xFFE74C3C)),
                  onPressed: () async {
                    await ref.read(taskServiceProvider).deleteTask(task.id);
                    ref.read(selectedTaskProvider.notifier).state = null;
                  },
                ),
              ]),
              const SizedBox(height: 8),
              Text(task.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(FluentIcons.contact, size: 12,
                    color: Color(0xFF95A5A6)),
                const SizedBox(width: 4),
                Text('Assigned to: ${task.assignedToName}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF7F8C8D))),
                const Spacer(),
                Icon(FluentIcons.calendar, size: 12,
                    color: task.isOverdue
                        ? const Color(0xFFE74C3C)
                        : const Color(0xFF95A5A6)),
                const SizedBox(width: 4),
                Text(
                  'Due: ${DateFormat('dd MMM yyyy').format(task.dueDate)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: task.isOverdue
                        ? const Color(0xFFE74C3C)
                        : const Color(0xFF7F8C8D),
                    fontWeight: task.isOverdue
                        ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  static _Meta _priorityMeta(String p) => switch (p) {
    'low'    => _Meta('Low',    const Color(0xFF27AE60)),
    'medium' => _Meta('Medium', const Color(0xFFE67E22)),
    'high'   => _Meta('High',   const Color(0xFFE74C3C)),
    'urgent' => _Meta('Urgent', const Color(0xFF8E44AD)),
    _        => _Meta('Medium', const Color(0xFFE67E22)),
  };

  static _Meta _statusMeta(String s) => switch (s) {
    'pending'     => _Meta('Pending',     const Color(0xFFE67E22)),
    'in_progress' => _Meta('In Progress', const Color(0xFF2E86AB)),
    'completed'   => _Meta('Completed',   const Color(0xFF27AE60)),
    _             => _Meta('Pending',     const Color(0xFFE67E22)),
  };
}

class _Meta {
  final String label;
  final Color  color;
  const _Meta(this.label, this.color);
}