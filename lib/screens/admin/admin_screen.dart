import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import 'dialogs/create_user_dialog.dart';
import 'dialogs/edit_user_dialog.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _currentIndex = 0;

  void _openCreateUserDialog() {
    showDialog(
      context: context,
      builder: (context) => const CreateUserDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Admin Control Panel'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add_friend),
              label: const Text('Add New User'),
              onPressed: _openCreateUserDialog,
            ),
          ],
        ),
      ),
      content: TabView(
        currentIndex: _currentIndex,
        onChanged: (index) => setState(() => _currentIndex = index),
        tabs: [
          Tab(
            text: const Text('User Management'),
            body: _UserList(usersAsync: usersAsync),
          ),
          Tab(
            text: const Text('System Oversight'),
            body: const _SystemOversight(),
          ),
        ],
      ),
    );
  }
}

class _UserList extends ConsumerWidget {
  final AsyncValue<List<UserModel>> usersAsync;
  const _UserList({required this.usersAsync});

  void _openEditUserDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (context) => EditUserDialog(user: user),
    );
  }

  void _confirmDeleteUser(BuildContext context, WidgetRef ref, UserModel user) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to remove ${user.name} from the system?\n\nThis will delete their profile data permanently.'),
        actions: [
          Button(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(authServiceProvider).deleteUser(user.uid);
              ref.invalidate(allUsersProvider);
              if (context.mounted) Navigator.pop(context);
            },
            style: ButtonStyle(backgroundColor: WidgetStateProperty.all(const Color(0xFFE74C3C))),
            child: const Text('Delete User', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return usersAsync.when(
      data: (users) => GridView.builder(
        padding: const EdgeInsets.all(24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400,
          mainAxisExtent: 140,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return _UserCard(
            user: user,
            onEdit: () => _openEditUserDialog(context, user),
            onDelete: user.uid == ref.watch(authStateProvider).valueOrNull?.uid 
                ? null 
                : () => _confirmDeleteUser(context, ref, user),
          );
        },
      ),
      loading: () => const Center(child: ProgressRing()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  const _UserCard({required this.user, required this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF333333) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 8,
          )
        ],
        border: Border.all(color: isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B4F72).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(FluentIcons.contact, size: 20, color: Color(0xFF1B4F72)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(user.email, style: const TextStyle(fontSize: 11, color: Color(0xFF95A5A6))),
                  ],
                ),
              ),
              _RoleBadge(role: user.role),
            ],
          ),
          const Spacer(),
          const Divider(),
          Row(
            children: [
              Text(user.department, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const Spacer(),
              Button(
                onPressed: onEdit,
                child: const Text('Edit', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(FluentIcons.delete, size: 14, color: Color(0xFFE74C3C)),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: (isAdmin ? const Color(0xFFE74C3C) : const Color(0xFF2E86AB)).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: isAdmin ? const Color(0xFFE74C3C) : const Color(0xFF2E86AB),
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SystemOversight extends ConsumerWidget {
  const _SystemOversight();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Organization Oversight', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          _OversightItem(label: 'Organization', value: 'Private Digital Office'),
          _OversightItem(label: 'System Status', value: 'Online', color: Color(0xFF27AE60)),
          _OversightItem(label: 'Environment', value: 'Production - Windows Desktop'),
          SizedBox(height: 24),
          InfoBar(
            title: Text('Data Privacy Notice'),
            content: Text('All actions performed in the admin panel are logged in the global audit trail.'),
            severity: InfoBarSeverity.warning,
          ),
        ],
      ),
    );
  }
}

class _OversightItem extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _OversightItem({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: Color(0xFF7F8C8D)))),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
