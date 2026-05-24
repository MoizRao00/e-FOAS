import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/task_provider.dart';

class CreateTaskDialog extends ConsumerStatefulWidget {
  const CreateTaskDialog({super.key});

  @override
  ConsumerState<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<CreateTaskDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  
  UserModel? _selectedAssignee;
  String     _priority = 'medium';
  DateTime   _dueDate  = DateTime.now().add(const Duration(days: 7));
  bool       _loading  = false;
  String?    _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      setState(() => _error = 'User session not found.');
      return;
    }

    if (_titleCtrl.text.trim().isEmpty || _selectedAssignee == null) {
      setState(() => _error = 'Title and Assignee are required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(taskServiceProvider).createTask(
        title:          _titleCtrl.text.trim(),
        description:    _descCtrl.text.trim(),
        priority:       _priority,
        department:     _selectedAssignee!.department,
        assignedTo:     _selectedAssignee!.uid,
        assignedToName: _selectedAssignee!.name,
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
    final usersAsync = ref.watch(allUsersProvider);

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
            TextBox(controller: _titleCtrl, placeholder: 'Enter task summary'),
            const SizedBox(height: 14),

            _label('Assign To Officer *'),
            const SizedBox(height: 6),
            usersAsync.when(
              data: (users) => ComboBox<UserModel>(
                placeholder: const Text('Select an officer...'),
                isExpanded: true,
                value: _selectedAssignee,
                items: users.map((u) => ComboBoxItem(
                  value: u,
                  child: Text('${u.name} (${u.department})'),
                )).toList(),
                onChanged: (v) => setState(() => _selectedAssignee = v),
              ),
              loading: () => const ProgressBar(),
              error: (e, _) => Text('Error loading users: $e'),
            ),
            const SizedBox(height: 14),

            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Priority'),
                  const SizedBox(height: 6),
                  ComboBox<String>(
                    isExpanded: true,
                    value: _priority,
                    items: const [
                      ComboBoxItem(value: 'low',    child: Text('Low')),
                      ComboBoxItem(value: 'medium', child: Text('Medium')),
                      ComboBoxItem(value: 'high',   child: Text('High')),
                      ComboBoxItem(value: 'urgent', child: Text('Urgent')),
                    ],
                    onChanged: (v) => setState(() => _priority = v ?? 'medium'),
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Due Date'),
                  const SizedBox(height: 6),
                  DatePicker(
                    selected: _dueDate,
                    onChanged: (v) => setState(() => _dueDate = v),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 14),

            _label('Description'),
            const SizedBox(height: 6),
            TextBox(
              controller: _descCtrl,
              placeholder: 'Add task details...',
              maxLines: 3,
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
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
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(const Color(0xFF1B4F72)),
          ),
          child: _loading 
              ? const SizedBox(width: 16, height: 16, child: ProgressRing(strokeWidth: 2)) 
              : const Text('Create Task', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _label(String t) => Text(t, 
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50)));
}
