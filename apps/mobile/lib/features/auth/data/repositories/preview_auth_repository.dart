import 'dart:async';

import '../../domain/auth_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Repositorio de autenticación en memoria para vista previa visual del flujo
/// de bienvenida, login, registro y recuperación sin requerir Supabase.
class PreviewAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> userChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _currentUser = AuthUser(id: 'preview-user', email: email);
    _controller.add(_currentUser);
  }

  @override
  Future<void> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _currentUser = const AuthUser(
      id: 'preview-google',
      email: 'google.preview@vivensia.app',
    );
    _controller.add(_currentUser);
  }

  @override
  Future<SignUpOutcome> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String locale,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return SignUpOutcome.confirmationRequired;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}
