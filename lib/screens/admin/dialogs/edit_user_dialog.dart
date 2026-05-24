import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';

class EditUserDialog extends ConsumerStatefulWidget {
  final UserModel user;
  const EditUserDialog({super.key, required this.user});

  @override
  ConsumerState<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends ConsumerState<EditUserDialog> {
  late final _nameCtrl = TextEditingController(text: widget.user.name);
  late final _desigCtrl = TextEditingController(text: widget.user.designation);

  late String _role = widget.user.role;
  late String _selectedDept = widget.user.department;
  bool _loading = false;
  String? _error;

  static const _roles = [
    'Secretary',
    'Special Secretary',
    'Additional Secretary',
    'Deputy Secretary',
    'Section Officer',
    'CEO (Education)',
    'Director Public Instruction',
    'Director',
    'Deputy Director',
    'Assistant Director',
    'Superintendent',
    'Assistant',
    'Senior Clerk',
    'Junior Clerk',
    'IT Manager',
  ];

  static const _departments = [
    'School Education',
    'Higher Education',
    'Special Education',
    'Literacy & Non-Formal',
    'QA & Curriculum',
    'Finance & Planning',
    'Administration',
    'Legal & Monitoring',
    'IT & Data Center',
    'General'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _desigCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.isEmpty) {
      setState(() => _error = 'Name is required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(authServiceProvider).updateUserProfile(
        uid: widget.user.uid,
        name: _nameCtrl.text.trim(),
        role: _role,
        department: _selectedDept,
        designation: _desigCtrl.text.trim(),
      );
      
      ref.invalidate(allUsersProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Failed to update user: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text('Edit Profile: ${widget.user.email}'),
      constraints: const BoxConstraints(maxWidth: 450),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Full Name'),
          TextBox(controller: _nameCtrl),
          const SizedBox(height: 12),

          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Department'),
                ComboBox<String>(
                  isExpanded: true,
                  value: _departments.contains(_selectedDept) ? _selectedDept : 'General',
                  items: _departments.map((d) => ComboBoxItem(value: d, child: Text(d))).toList(),
                  onChanged: (v) => setState(() => _selectedDept = v ?? 'General'),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Role'),
                ComboBox<String>(
                  isExpanded: true,
                  // Disable dropdown if the Admin is editing their own profile
                  onChanged: widget.user.uid == ref.read(authStateProvider).valueOrNull?.uid 
                    ? null 
                    : (v) => setState(() => _role = v ?? 'Section Officer'),
                  value: _roles.contains(_role) ? _role : 'Section Officer',
                  items: _roles.map((r) => ComboBoxItem(
                    value: r,
                    child: Text(r),
                  )).toList(),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 12),

          _label('Designation'),
          TextBox(controller: _desigCtrl),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
          ],
        ],
      ),
      actions: [
        Button(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading ? const ProgressRing(strokeWidth: 2) : const Text('Save Changes'),
        ),
      ],
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
  );
}
