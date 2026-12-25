import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password, String name);
  /// Null when the user cancels the Google account picker.
  Future<UserModel?> signInWithGoogle();
  Future<void> resetPassword(String email);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
  Future<void> sendEmailVerification();
  Future<bool> reloadEmailVerified();
}