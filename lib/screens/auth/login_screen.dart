
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import 'dialogs/forgot_password_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool   _obscure     = true;
  bool   _loading     = false;
  String? _error;

  void _openForgotPassword() {
    showDialog(
      context: context,
      builder: (ctx) => const ForgotPasswordDialog(),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authNotifierProvider.notifier)
          .signIn(_emailCtrl.text, _passwordCtrl.text);
      
      final authResult = ref.read(authNotifierProvider);
      if (authResult.hasError) {
        setState(() => _error = _parseError(authResult.error.toString()));
      }
    } catch (e) {
      setState(() => _error = _parseError(e.toString()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _parseError(String e) {
    final msg = e.toLowerCase();
    if (msg.contains('user-not-found'))   return 'Email wrong';
    if (msg.contains('wrong-password'))   return 'Wrong password';
    if (msg.contains('invalid-credential')) return 'Email or password wrong';
    if (msg.contains('invalid-email'))    return 'Email format wrong';
    if (msg.contains('too-many-requests'))return 'Too many attempts. Try again later.';
    return 'Credentials wrong';
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _BrandPanel(),
      Expanded(flex: 2, child: _FormPanel(
        emailCtrl:    _emailCtrl,
        passwordCtrl: _passwordCtrl,
        obscure:      _obscure,
        loading:      _loading,
        error:        _error,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        onLogin:      _login,
        onForgotPassword: _openForgotPassword,
      )),
    ]);
  }
}

// ── Branding Panel ─────────────────────────────────────────────────────────────
class _BrandPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF0D2B3E), Color(0xFF1B4F72), Color(0xFF2E86AB)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo container
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x4DFFFFFF), width: 2),
            ),
            child: const Icon(FluentIcons.document_set, size: 48, color: Color(0xFFFFFFFF)),
          ),
          const SizedBox(height: 10),
          const Text(AppConstants.appName,
              style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 44,
                  fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(AppConstants.appFullName,
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 13, letterSpacing: 0.5)),
          ),
          const SizedBox(height: 12),
          Container(width: 48, height: 2, color: const Color(0x66FFFFFF)),
          const SizedBox(height: 10),
          const Text(AppConstants.organization,
              style: TextStyle(color: Color(0x99FFFFFF), fontSize: 11)),
          const SizedBox(height: 52),
          ..._features.map((f) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(f.$1, color: const Color(0xB3FFFFFF), size: 15),
              const SizedBox(width: 10),
              Text(f.$2, style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 13)),
            ]),
          )),
        ],
      ),
    );
  }

  static final _features = [
    (FluentIcons.folder,   'Secure Cloud Storage'),
    (FluentIcons.lock,     'Digital Signatures'),
    (FluentIcons.search,   'Real-time Tracking'),
    (FluentIcons.people,   'Role-Based Access'),
  ];
}

// ── Login Form Panel ───────────────────────────────────────────────────────────
class _FormPanel extends StatelessWidget {
  final TextEditingController emailCtrl, passwordCtrl;
  final bool obscure, loading;
  final String? error;
  final VoidCallback onToggleObscure, onLogin, onForgotPassword;

  const _FormPanel({
    required this.emailCtrl, required this.passwordCtrl,
    required this.obscure, required this.loading,
    required this.error, required this.onToggleObscure, 
    required this.onLogin, required this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F7FA);
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final titleColor = isDark ? const Color(0xFF5DADE2) : const Color(0xFF1B4F72);
    final labelColor = isDark ? const Color(0xFFBDC3C7) : const Color(0xFF2C3E50);
    final subTitleColor = isDark ? const Color(0xFFAAB7B8) : const Color(0xFF7F8C8D);

    return Container(
      color: bgColor,
      child: Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 52),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.3) : const Color(0x14000000),
                blurRadius: 24,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome Back', style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: titleColor,
              )),
              const SizedBox(height: 4),
              Text('Sign in to your e-FAS account',
                  style: TextStyle(fontSize: 13, color: subTitleColor)),
              const SizedBox(height: 36),

              // Email
              _label('Email Address', labelColor),
              const SizedBox(height: 6),
              TextBox(
                controller: emailCtrl,
                placeholder: 'you@office.com.pk',
                style: const TextStyle(fontSize: 12),
                keyboardType: TextInputType.emailAddress,
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(FluentIcons.mail, size: 15),
                ),
              ),
              const SizedBox(height: 18),

              // Password
              _label('Password', labelColor),
              const SizedBox(height: 6),
              TextBox(
                controller: passwordCtrl,
                placeholder: 'Enter your password',
                style: const TextStyle(fontSize: 12),
                obscureText: obscure,
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(FluentIcons.lock, size: 15),
                ),
                suffix: IconButton(
                  icon: Icon(obscure ? FluentIcons.hide3 : FluentIcons.red_eye, size: 15),
                  onPressed: onToggleObscure,
                ),
                onSubmitted: (_) => onLogin(),
              ),

              // Error
              if (error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0x1AE74C3C),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0x4DE74C3C)),
                  ),
                  child: Row(children: [
                    const Icon(FluentIcons.error_badge, color: Color(0xFFE74C3C), size: 15),
                    const SizedBox(width: 8),
                    Expanded(child: Text(error!,
                        style: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12))),
                  ]),
                ),
              ],

              const SizedBox(height: 28),

              // Sign In button
              SizedBox(
                width: double.infinity, height: 44,
                child: FilledButton(
                  onPressed: loading ? null : onLogin,
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(const Color(0xFF1B4F72)),
                  ),
                  child: loading
                      ? const SizedBox(width: 20, height: 20, child: ProgressRing(strokeWidth: 2))
                      : const Text('Sign In',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,letterSpacing: 1,
                          color: Color(0xFFFFFFFF))),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: HyperlinkButton(
                  onPressed: onForgotPassword,
                  child: const Text('Forgot Password?', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(height: 36),
              const Divider(),
              const SizedBox(height: 14),
              Center(
                child: Text('© 2025 E-filing Automation System',
                    style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF7F8C8D) : const Color(0xFF95A5A6))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _label(String text, Color color) => Text(text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color));
}
