import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/files/file_screen.dart';
import '../../screens/letters/letter_screen.dart';
import '../../screens/meetings/meeting_screen.dart';
import '../../screens/shell/app_shell.dart';
import '../../screens/tasks/task_screen.dart';
import '../../screens/admin/admin_screen.dart';
import '../../screens/admin/audit_logs_screen.dart';
import '../../screens/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      if (authState.isLoading) return null;
      final loggedIn   = authState.valueOrNull != null;
      final isLoginPage = state.uri.path == '/login';
      if (!loggedIn && !isLoginPage) return '/login';
      if (loggedIn  &&  isLoginPage) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (_, __, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
          // ── future routes added here ──
          GoRoute(path: '/files', builder: (_, __) => const FilesScreen()),
          GoRoute(path: '/letters', builder: (_, __) => const LettersScreen()),
          GoRoute(path: '/tasks',    builder: (_, __) => const TasksScreen()),
          GoRoute(path: '/meetings', builder: (_, __) => const MeetingsScreen()),
          GoRoute(path: '/admin',    builder: (_, __) => const AdminScreen()),
          GoRoute(path: '/audit',    builder: (_, __) => const AuditLogsScreen()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        ],
      ),
    ],
  );
});