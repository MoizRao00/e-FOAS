
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/letter_provider.dart';

class CreateLetterDialog extends ConsumerStatefulWidget {
  const CreateLetterDialog({super.key});

  @override
  ConsumerState<CreateLetterDialog> createState() =>
      _CreateLetterDialogState();
}

class _CreateLetterDialogState extends ConsumerState<CreateLetterDialog> {
  final _subjectCtrl = TextEditingController();
  final _bodyCtrl    = TextEditingController();
  
  UserModel? _selectedRecipient;
  DateTime   _dueDate = DateTime.now().add(const Duration(days: 7));

  String  _type    = 'inward';
  bool    _loading = false;
  String? _error;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      setState(() => _error = 'User session not found. Please wait for sync or re-login.');
      return;
    }

    if (_subjectCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Subject is required.');
      return;
    }

    if (_selectedRecipient == null) {
      setState(() => _error = 'Please select a recipient.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(letterServiceProvider).createLetter(
        subject:       _subjectCtrl.text.trim(),
        body:          _bodyCtrl.text.trim(),
        type:          _type,
        fromName:      user.name,
        fromDept:      user.department,
        toUserId:      _selectedRecipient!.uid,
        toName:        _selectedRecipient!.name,
        toDept:        _selectedRecipient!.department,
        createdBy:     user.uid,
        createdByName: user.name,
        dueDate:       _dueDate,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'Failed to create letter: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return ContentDialog(
      title: const Text('Create New Letter'),
      constraints: const BoxConstraints(maxWidth: 520),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type selector
            _label('Letter Type'),
            const SizedBox(height: 8),
            Row(children: [
              _TypeBtn(label: 'Inward',  value: 'inward',
                  selected: _type == 'inward',
                  color: const Color(0xFF1B4F72),
                  onTap: () => setState(() => _type = 'inward')),
              const SizedBox(width: 10),
              _TypeBtn(label: 'Outward', value: 'outward',
                  selected: _type == 'outward',
                  color: const Color(0xFF8E44AD),
                  onTap: () => setState(() => _type = 'outward')),
            ]),
            const SizedBox(height: 16),

            // Subject
            _label('Subject *'),
            const SizedBox(height: 6),
            TextBox(controller: _subjectCtrl, placeholder: 'Letter subject'),
            const SizedBox(height: 14),

            // To fields
            _label('To (Recipient Officer) *'),
            const SizedBox(height: 6),
            usersAsync.when(
              data: (users) => ComboBox<UserModel>(
                placeholder: const Text('Select recipient...'),
                isExpanded: true,
                value: _selectedRecipient,
                items: users.map((u) => ComboBoxItem(
                  value: u,
                  child: Text('${u.name} (${u.department})'),
                )).toList(),
                onChanged: (v) => setState(() => _selectedRecipient = v),
              ),
              loading: () => const ProgressBar(),
              error: (e, _) => Text('Error loading users: $e'),
            ),
            const SizedBox(height: 14),

            _label('Action Due Date'),
            const SizedBox(height: 6),
            DatePicker(
              selected: _dueDate,
              onChanged: (v) => setState(() => _dueDate = v),
            ),
            const SizedBox(height: 14),

            // Body
            _label('Letter Content'),
            const SizedBox(height: 6),
            TextBox(
              controller: _bodyCtrl,
              placeholder: 'Write the letter content here...',
              maxLines: 5,
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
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
              ? const SizedBox(width: 16, height: 16,
              child: ProgressRing(strokeWidth: 2))
              : const Text('Create Letter',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  static Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50)));
}

class _TypeBtn extends StatelessWidget {
  final String label, value;
  final bool   selected;
  final Color  color;
  final VoidCallback onTap;
  const _TypeBtn({required this.label, required this.value,
    required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? color : const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? color : const Color(0xFFDDE1E7)),
      ),
      child: Text(label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF7F8C8D),
            fontWeight: FontWeight.w600, fontSize: 13,
          )),
    ),
  );
}