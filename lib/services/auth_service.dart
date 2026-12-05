import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finals_billeave/utils/validators.dart';

class AuthService {
  final _auth = Supabase.instance.client.auth;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final passwordError = validateStrongPassword(password);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }
    await _auth.signUp(email: email, password: password, data: {'name': name});
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> updatePassword(String newPassword) async {
    await _auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Deletes the account and all of its data. The app can't delete an auth
  /// user directly, so this calls the delete_my_account() database function
  /// (see schema.sql), then clears the saved session on this device.
  Future<void> deleteAccount() async {
    await Supabase.instance.client.rpc('delete_my_account');
    await _auth.signOut(scope: SignOutScope.local);
  }

  Stream<AuthState> get authChanges => _auth.onAuthStateChange;
  bool get isLoggedIn => _auth.currentSession != null;
}
