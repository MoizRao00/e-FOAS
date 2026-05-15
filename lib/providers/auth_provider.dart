import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_services.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) =>
ref.watch(authServiceProvider).authStateChanges);

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) async {
      if (user == null) return null;
      return ref.read(authServiceProvider).getUserData(user.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ── Auth Notifier ──────────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _svc;
  AuthNotifier(this._svc) : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _svc.signIn(email, password));
  }

  Future<void> signOut() async {
    await _svc.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) =>
    AuthNotifier(ref.read(authServiceProvider)));

final allUsersProvider = FutureProvider<List<UserModel>>((ref) {
  return ref.watch(authServiceProvider).getAllUsers();
});