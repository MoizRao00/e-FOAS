import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';

class CreateUserDialog extends ConsumerStatefulWidget {
  const CreateUserDialog({super.key});

  @override
  ConsumerState<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends ConsumerState<CreateUserDialog> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  final _desigCtrl = TextEditingController();

  String _role = 'Section Officer';
  String _selectedDept = 'School Education';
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
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _deptCtrl.dispose();
    _desigCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Name, Email, and Password are required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(authServiceProvider).createUser(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
        name: _nameCtrl.text.trim(),
        role: _role,
        department: _selectedDept,
        designation: _desigCtrl.text.trim().isEmpty ? 'Officer' : _desigCtrl.text.trim(),
      );
      
      // Refresh the user list
      ref.invalidate(allUsersProvider);
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Failed to create user: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('Create New Staff Account'),
      constraints: const BoxConstraints(maxWidth: 450),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Full Name *'),
            TextBox(controller: _nameCtrl, placeholder: 'e.g. John Doe'),
            const SizedBox(height: 12),

            _label('Email Address *'),
            TextBox(controller: _emailCtrl, placeholder: 'email@organization.com'),
            const SizedBox(height: 12),

            _label('Password *'),
            PasswordBox(controller: _passCtrl, placeholder: 'Min 6 characters'),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Department'),
                  ComboBox<String>(
                    isExpanded: true,
                    value: _selectedDept,
                    items: _departments.map((d) => ComboBoxItem(
                      value: d,
                      child: Text(d),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedDept = v ?? 'School Education'),
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Role'),
                  ComboBox<String>(
                    isExpanded: true,
                    value: _role,
                    items: _roles.map((r) => ComboBoxItem(
                      value: r,
                      child: Text(r),
                    )).toList(),
                    onChanged: (v) => setState(() => _role = v ?? 'Section Officer'),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 12),

            _label('Designation'),
            TextBox(controller: _desigCtrl, placeholder: 'e.g. Assistant Director'),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        Button(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading ? const ProgressRing(strokeWidth: 2) : const Text('Create Account'),
        ),
      ],
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
  );
}
