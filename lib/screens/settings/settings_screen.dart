import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../core/constants/app_constants.dart';
import '../auth/dialogs/forgot_password_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final themeMode = ref.watch(themeModeProvider);

    return ScaffoldPage(
      header: const PageHeader(
        title: Text('Settings & Profile'),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Section ──────────────────────────────────────────────
            _SectionHeader(title: 'User Profile', icon: FluentIcons.contact),
            const SizedBox(height: 16),
            _SettingCard(
              child: Column(
                children: [
                  _ProfileRow(label: 'Full Name', value: user?.name ?? 'Loading...'),
                  const Divider(),
                  _ProfileRow(label: 'Email', value: user?.email ?? 'Loading...'),
                  const Divider(),
                  _ProfileRow(label: 'Role', value: user?.role.toUpperCase() ?? 'Loading...'),
                  const Divider(),
                  _ProfileRow(label: 'Department', value: user?.department ?? 'Loading...'),
                  const Divider(),
                  _ProfileRow(label: 'Designation', value: user?.designation ?? 'Loading...'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Appearance Section ───────────────────────────────────────────
            _SectionHeader(title: 'Appearance', icon: FluentIcons.color),
            const SizedBox(height: 16),
            _SettingCard(
              child: ListTile(
                leading: const Icon(FluentIcons.contrast),
                title: const Text('Dark Mode'),
                subtitle: const Text('Toggle between light and dark system themes.'),
                trailing: ToggleSwitch(
                  checked: themeMode == ThemeMode.dark,
                  onChanged: (v) {
                    ref.read(themeModeProvider.notifier).state = 
                        v ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── Security Section ─────────────────────────────────────────────
            _SectionHeader(title: 'Account Security', icon: FluentIcons.lock),
            const SizedBox(height: 16),
            _SettingCard(
              child: ListTile(
                leading: const Icon(FluentIcons.password_field),
                title: const Text('Change Password',style: TextStyle(

                ),),
                subtitle: const Text('Send a password reset link to your registered email.'),
                trailing: Button(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const ForgotPasswordDialog(),
                    );
                  },
                  child: const Text('Request Reset'),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── About Section ────────────────────────────────────────────────
            _SectionHeader(title: 'System Information', icon: FluentIcons.info),
            const SizedBox(height: 16),
            _SettingCard(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Application Name'),
                    subtitle: const Text(AppConstants.appFullName),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0 (Build 2025.1)'),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Organization'),
                    subtitle: const Text(AppConstants.organization),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            
            Center(
              child: Text(
                '© 2025 ${AppConstants.appFullName}',
                style: const TextStyle(color: Color(0xFF95A5A6), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF1B4F72)),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF333333) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
          )
        ],
      ),
      child: child,
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label, value;
  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: TextStyle(color: theme.typography.body?.color?.withValues(alpha: 0.6)))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
