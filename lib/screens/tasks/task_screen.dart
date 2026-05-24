import 'package:diary_despatch_system/screens/tasks/widgets/task_card.dart';
import 'package:diary_despatch_system/screens/tasks/widgets/task_detail_panal.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/task_provider.dart';
import 'dialogs/create_task_dialog.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});
  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  void _openCreate() => showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 200),
    transitionBuilder: (_, a, __, c) =>
        FadeTransition(opacity: a, child: c),
    pageBuilder: (_, __, ___) => const CreateTaskDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final tasksAsync   = ref.watch(tasksProvider);
    final filter       = ref.watch(taskFilterProvider);
    final selectedTask = ref.watch(selectedTaskProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Task Management'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('New Task'),
              onPressed: _openCreate,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // Toolbar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(children: [
              SizedBox(
                width: 260,
                child: TextBox(
                  controller: _searchCtrl,
                  placeholder: 'Search tasks...',
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(FluentIcons.search, size: 14),
                  ),
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.toLowerCase()),
                ),
              ),
              const SizedBox(width: 12),
              ..._filters.map((f) {
                final active = filter.status == f.value;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Button(
                    style: active
                        ? ButtonStyle(backgroundColor:
                    WidgetStateProperty.all(const Color(0xFF1B4F72)))
                        : null,
                    onPressed: () =>
                    ref.read(taskFilterProvider.notifier).state =
                        TaskFilter(status: active ? null : f.value),
                    child: Text(f.label,
                        style: TextStyle(
                            color: active ? Colors.white : null,
                            fontSize: 12)),
                  ),
                );
              }),
            ]),
          ),

          // Body
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 1000;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: tasksAsync.when(
                        loading: () => const Center(child: ProgressRing()),
                        error: (e, _) => Center(child: Text('Error: $e')),
                        data: (tasks) {
                          final filtered = tasks
                              .where((t) =>
                          _searchQuery.isEmpty ||
                              t.title.toLowerCase().contains(_searchQuery) ||
                              t.assignedToName.toLowerCase().contains(_searchQuery))
                              .toList();

                          if (filtered.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(FluentIcons.task_list, size: 56,
                                      color: Color(0xFFBDC3C7)),
                                  SizedBox(height: 12),
                                  Text('No tasks found',
                                      style: TextStyle(
                                          color: Color(0xFF95A5A6), fontSize: 15)),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => TaskCard(
                              task: filtered[i],
                              isSelected: !isNarrow && selectedTask?.id == filtered[i].id,
                              onTap: () {
                                ref.read(selectedTaskProvider.notifier).state = filtered[i];
                                if (isNarrow) {
                                  showDialog(
                                    context: context,
                                    builder: (_) => ContentDialog(
                                      constraints: const BoxConstraints(maxWidth: 400),
                                      content: TaskDetailPanel(task: filtered[i]),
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
                    if (!isNarrow && selectedTask != null)
                      TaskDetailPanel(task: selectedTask),
                  ],
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  static const _filters = [
    (label: 'All',         value: null),
    (label: 'Pending',     value: 'pending'),
    (label: 'In Progress', value: 'in_progress'),
    (label: 'Completed',   value: 'completed'),
  ];
}