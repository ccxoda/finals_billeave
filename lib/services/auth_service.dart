import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _auth = Supabase.instance.client.auth;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _auth.signUp(
      email: email,
      password: password,
      data: {'name': name}, // the trigger copies this into profiles
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Stream<AuthState> get authChanges => _auth.onAuthStateChange;
  bool get isLoggedIn => _auth.currentSession != null;
}