
import 'package:file_picker/file_picker.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/file_provider.dart' show fileServiceProvider;

class CreateFileDialog extends ConsumerStatefulWidget {
  const CreateFileDialog({super.key});

  @override
  ConsumerState<CreateFileDialog> createState() => _CreateFileDialogState();
}

class _CreateFileDialogState extends ConsumerState<CreateFileDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  String  _category   = 'Correspondence';
  String  _department = '';
  String? _filePath;
  String? _fileName;
  bool    _loading    = false;
  String? _error;

  static const _categories = [
    'Correspondence', 'Policy', 'Financial',
    'HR', 'Legal', 'Administrative', 'Technical',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      setState(() {
        _filePath = result.files.single.path;
        _fileName = result.files.single.name;
      });
    }
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).valueOrNull; 
    
    if (user == null) {
      print('DEBUG: User is null in _submit');
      setState(() => _error = 'User session not found. Please wait for sync or re-login.');
      return;
    }

    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Title is required.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      print('DEBUG: Creating physical file entry: ${_titleCtrl.text}');
      await ref.read(fileServiceProvider).createFile(
        title:         _titleCtrl.text.trim(),
        category:      _category,
        description:   _descCtrl.text.trim(),
        department:    _department.isEmpty ? user.department : _department,
        createdBy:     user.uid,
        createdByName: user.name,
      );
      print('DEBUG: File entry created successfully');
      if (mounted) Navigator.of(context).pop();
    } catch (e, stack) {
      print('DEBUG: Error creating file: $e');
      print('DEBUG: StackTrace: $stack');
      setState(() => _error = 'Failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return ContentDialog(
      title: const Text('Register New Physical File'),
      constraints: const BoxConstraints(maxWidth: 500),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const InfoBar(
              title: Text('Physical Tracking'),
              content: Text('This will generate a unique File Number. Use this number to label the physical file folder.'),
              severity: InfoBarSeverity.info,
            ),
            const SizedBox(height: 16),
            _label('File Title *'),
            const SizedBox(height: 6),
            TextBox(
              controller: _titleCtrl,
              placeholder: 'Enter file title',
            ),
            const SizedBox(height: 14),

            _label('Category'),
            const SizedBox(height: 6),
            ComboBox<String>(
              value: _category,
              isExpanded: true,
              items: _categories
                  .map((c) => ComboBoxItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 14),

            _label('Originating Department'),
            const SizedBox(height: 6),
            TextBox(
              placeholder: user?.department ?? 'Department name',
              onChanged: (v) => _department = v,
            ),
            const SizedBox(height: 14),

            _label('File Description / Purpose'),
            const SizedBox(height: 6),
            TextBox(
              controller: _descCtrl,
              placeholder: 'Briefly describe the contents of the physical folder...',
              maxLines: 4,
            ),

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
          style: ButtonStyle(
            backgroundColor:
            WidgetStateProperty.all(const Color(0xFF1B4F72)),
          ),
          child: _loading
              ? const SizedBox(
              width: 16, height: 16,
              child: ProgressRing(strokeWidth: 2))
              : const Text('Register File',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  static Widget _label(String text) => Text(text,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50)));
}