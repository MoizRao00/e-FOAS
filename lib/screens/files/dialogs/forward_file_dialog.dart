import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/file_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/file_provider.dart';
import '../../../services/file_service.dart';

class ForwardFileDialog extends ConsumerStatefulWidget {
  final FileModel file;
  const ForwardFileDialog({super.key, required this.file});

  @override
  ConsumerState<ForwardFileDialog> createState() => _ForwardFileDialogState();
}

class _ForwardFileDialogState extends ConsumerState<ForwardFileDialog> {
  final _remarksCtrl = TextEditingController();
  UserModel? _selectedUser;
  bool _loading = false;

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedUser == null) return;
    final currentUser = ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    setState(() => _loading = true);
    try {
      await ref.read(fileServiceProvider).forwardFile(
        fileId: widget.file.id,
        fromUser: currentUser.uid,
        fromUserName: currentUser.name,
        fromDept: currentUser.department,
        toUser: _selectedUser!.uid,
        toUserName: _selectedUser!.name,
        toDept: _selectedUser!.department,
        remarks: _remarksCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return ContentDialog(
      title: const Text('Forward File'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Recipient', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          usersAsync.when(
            data: (users) {
              final otherUsers = users.where((u) => u.uid != ref.read(currentUserProvider).valueOrNull?.uid).toList();
              return ComboBox<UserModel>(
                placeholder: const Text('Select an officer...'),
                isExpanded: true,
                value: _selectedUser,
                items: otherUsers.map((u) => ComboBoxItem(
                  value: u,
                  child: Text('${u.name} (${u.department})'),
                )).toList(),
                onChanged: (v) => setState(() => _selectedUser = v),
              );
            },
            loading: () => const ProgressBar(),
            error: (e, _) => Text('Error loading users: $e'),
          ),
          const SizedBox(height: 16),
          const Text('Remarks', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextBox(
            controller: _remarksCtrl,
            placeholder: 'Add remarks for the recipient...',
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        Button(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading || _selectedUser == null ? null : _submit,
          child: const Text('Forward'),
        ),
      ],
    );
  }
}
