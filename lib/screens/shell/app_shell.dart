import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_model.dart';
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
    (path: '/admin',     icon: FluentIcons.admin,      label: 'Admin Panel'),
    (path: '/audit',     icon: FluentIcons.history,    label: 'Audit Trail'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user     = ref.watch(currentUserProvider).valueOrNull;
    final location = GoRouterState.of(context).uri.path;
    int selected   = _routes.indexWhere((r) => location.startsWith(r.path));
    if (selected == -1) selected = 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 1000;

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
                  if (!isMobile) ...[
                    const SizedBox(width: 10),
                    const Text(
                      'E-Filing Automation System',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const Spacer(),
                  const Icon(FluentIcons.contact, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  if (!isMobile) ...[
                    Text(user?.name ?? '...',
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                    const SizedBox(width: 4),
                    Text('(${user?.role ?? ''})',
                        style: const TextStyle(color: Color(0xAAFFFFFF), fontSize: 11)),
                  ],
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(FluentIcons.sign_out, color: Colors.white, size: 16),
                    onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
                  ),
                ],
              ),
            ),

            // ── Sidebar + Content ─────────────────────────────────────────────────
            Expanded(
              child: Row(
                children: [
                  // Sidebar (Hides on mobile, collapses on tablet)
                  if (!isMobile)
                    Container(
                      width: isTablet ? 64 : 200,
                      color: const Color(0xFF1A3A4A),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          ..._routes.asMap().entries.where((entry) {
                            final r = entry.value;
                            if ((r.path == '/admin' || r.path == '/audit') && user?.role != 'admin') {
                              return false;
                            }
                            return true;
                          }).map((entry) {
                            final i    = entry.key;
                            final r    = entry.value;
                            final active = i == selected;
                            return _NavItem(
                              icon:     r.icon,
                              label:    r.label,
                              active:   active,
                              showLabel: !isTablet,
                              onTap:    () => context.go(r.path),
                            );
                          }),
                                const Spacer(),
                          const Divider(style: DividerThemeData(
                              horizontalMargin: EdgeInsets.symmetric(horizontal: 16))),
                          _NavItem(
                            icon:   FluentIcons.settings,
                            label:  'Settings',
                            active: location.startsWith('/settings'),
                            showLabel: !isTablet,
                            onTap:  () => context.go('/settings'),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                  // Main Content
                  Expanded(
                    child: Container(
                      color: FluentTheme.of(context).scaffoldBackgroundColor,
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
            
            // Bottom Nav for Mobile
            if (isMobile)
              Container(
                height: 60,
                color: const Color(0xFF1A3A4A),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _routes.take(5).map((r) {
                    final active = location.startsWith(r.path);
                    return IconButton(
                      icon: Icon(r.icon, color: active ? const Color(0xFF2E86AB) : Colors.white.withValues(alpha: 0.7)),
                      onPressed: () => context.go(r.path),
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      }
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     active;
  final bool     showLabel;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.showLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: showLabel ? '' : label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF2E86AB) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: showLabel ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: active ? Colors.white : const Color(0xAAFFFFFF)),
              if (showLabel) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: active ? Colors.white : const Color(0xAAFFFFFF),
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
