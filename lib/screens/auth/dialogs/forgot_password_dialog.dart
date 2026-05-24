import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';

class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  ConsumerState<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _success = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_emailCtrl.text.isEmpty) {
      setState(() => _error = 'Please enter your email.');
      return;
    }

    setState(() { _loading = true; _error = null; _success = false; });

    try {
      await ref.read(authServiceProvider).sendPasswordReset(_emailCtrl.text.trim());
      setState(() => _success = true);
    } catch (e) {
      setState(() => _error = 'Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('Reset Password'),
      constraints: const BoxConstraints(maxWidth: 400),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_success) ...[
            const Text('Enter your email address to receive a password reset link.',
                style: TextStyle(fontSize: 13, color: Color(0xFF7F8C8D))),
            const SizedBox(height: 16),
            TextBox(
              controller: _emailCtrl,
              placeholder: 'you@office.com.pk',
              keyboardType: TextInputType.emailAddress,
            ),
          ] else ...[
            const InfoBar(
              title: Text('Email Sent!'),
              content: Text('Please check your inbox (and spam) for the reset link.'),
              severity: InfoBarSeverity.success,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12)),
          ],
        ],
      ),
      actions: [
        Button(
          onPressed: () => Navigator.pop(context),
          child: Text(_success ? 'Close' : 'Cancel'),
        ),
        if (!_success)
          FilledButton(
            onPressed: _loading ? null : _submit,
            child: _loading ? const ProgressRing(strokeWidth: 2) : const Text('Send Link'),
          ),
      ],
    );
  }
}
