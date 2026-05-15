import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';

class AppShell extends ConsumerWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  static const _routes = [
    (path: '/dashboard', icon: FluentIcons.home,      label: 'Dashboard'),
    (path: '/files',     icon: FluentIcons.folder,     label: 'Files'),
    (path: '/letters',   icon: FluentIcons.mail,       label: 'Letters'),
    (path: '/tasks',     icon: FluentIcons.task_list,  label: 'Tasks'),
    (path: '/meetings',  icon: FluentIcons.calendar,   label: 'Meetings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user     = ref.watch(currentUserProvider).valueOrNull;
    final location = GoRouterState.of(context).uri.path;
    int selected   = _routes.indexWhere((r) => location.startsWith(r.path));
    if (selected == -1) selected = 0;

    return Column(
      children: [
        // ── Top Bar ──────────────────────────────────────────────────────────
        Container(
          height: 48,
          color: const Color(0xFF1B4F72),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(FluentIcons.document_set, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              const Text(
                'e-FOAS  |  Punjab Information Technology Board',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(FluentIcons.contact, color: Colors.white, size: 15),
              const SizedBox(width: 6),
              Text(user?.name ?? '...',
                  style: const TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(width: 4),
              Text('(${user?.role ?? ''})',
                  style: const TextStyle(color: Color(0xAAFFFFFF), fontSize: 11)),
              const SizedBox(width: 16),
              Button(
                onPressed: () =>
                    ref.read(authNotifierProvider.notifier).signOut(),
                child: const Row(children: [
                  Icon(FluentIcons.sign_out, size: 13),
                  SizedBox(width: 4),
                  Text('Sign Out', style: TextStyle(fontSize: 12)),
                ]),
              ),
            ],
          ),
        ),

        // ── Sidebar + Content ─────────────────────────────────────────────────
        Expanded(
          child: Row(
            children: [
              // Sidebar
              Container(
                width: 200,
                color: const Color(0xFF1A3A4A),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Nav items
                    ..._routes.asMap().entries.map((entry) {
                      final i    = entry.key;
                      final r    = entry.value;
                      final active = i == selected;
                      return _NavItem(
                        icon:     r.icon,
                        label:    r.label,
                        active:   active,
                        onTap:    () => context.go(r.path),
                      );
                    }),
                    const Spacer(),
                    const Divider(style: DividerThemeData(
                        horizontalMargin: EdgeInsets.symmetric(horizontal: 16))),
                    _NavItem(
                      icon:   FluentIcons.settings,
                      label:  'Settings',
                      active: false,
                      onTap:  () {},
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: Container(
                  color: const Color(0xFFF5F7FA),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Nav Item Widget ────────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF2E86AB)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 18,
                color: active
                    ? Colors.white
                    : const Color(0xAAFFFFFF)),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xAAFFFFFF),
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}