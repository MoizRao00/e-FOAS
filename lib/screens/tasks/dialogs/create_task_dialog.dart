
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/task_provider.dart';

class CreateTaskDialog extends ConsumerStatefulWidget {
  const CreateTaskDialog({super.key});
  @override
  ConsumerState<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<CreateTaskDialog> {
  final _titleCtrl      = TextEditingController();
  final _descCtrl       = TextEditingController();
  final _assignedCtrl   = TextEditingController();

  String   _priority = 'medium';
  DateTime _dueDate  = DateTime.now().add(const Duration(days: 7));
  bool     _loading  = false;
  String?  _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _assignedCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Title is required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(taskServiceProvider).createTask(
        title:          _titleCtrl.text.trim(),
        description:    _descCtrl.text.trim(),
        priority:       _priority,
        department:     user.department,
        assignedTo:     user.uid,
        assignedToName: _assignedCtrl.text.trim().isEmpty
            ? user.name : _assignedCtrl.text.trim(),
        createdBy:      user.uid,
        createdByName:  user.name,
        dueDate:        _dueDate,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'Failed to create task: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('Create New Task'),
      constraints: const BoxConstraints(maxWidth: 480),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Task Title *'),
            const SizedBox(height: 6),
            TextBox(controller: _titleCtrl, placeholder: 'Enter task title'),
            const SizedBox(height: 14),

            _label('Assign To (Name)'),
            const SizedBox(height: 6),
            TextBox(controller: _assignedCtrl,
                placeholder: 'Assigned person name'),
            const SizedBox(height: 14),

            _label('Priority'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              'low', 'medium', 'high', 'urgent'
            ].map((p) {
              final color = _priorityColor(p);
              final sel   = _priority == p;
              return GestureDetector(
                onTap: () => setState(() => _priority = p),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? color : color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: sel ? color : color.withOpacity(0.3)),
                  ),
                  child: Text(p.toUpperCase(),
                      style: TextStyle(
                        color: sel ? Colors.white : color,
                        fontSize: 12, fontWeight: FontWeight.bold,
                      )),
                ),
              );
            }).toList()),
            const SizedBox(height: 14),

            _label('Due Date'),
            const SizedBox(height: 6),
            DatePicker(
              selected: _dueDate,
              onChanged: (d) => setState(() => _dueDate = d),
            ),
            const SizedBox(height: 14),

            _label('Description'),
            const SizedBox(height: 6),
            TextBox(controller: _descCtrl,
                placeholder: 'Task description...', maxLines: 3),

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
              : const Text('Create Task',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  static Color _priorityColor(String p) => switch (p) {
    'low'    => const Color(0xFF27AE60),
    'medium' => const Color(0xFFE67E22),
    'high'   => const Color(0xFFE74C3C),
    'urgent' => const Color(0xFF8E44AD),
    _        => const Color(0xFFE67E22),
  };

  static Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50)));
}