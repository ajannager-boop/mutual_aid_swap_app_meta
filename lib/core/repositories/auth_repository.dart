import '../models/user_model.dart';

/// Per-user subcollections under users/{uid} that account deletion
/// must erase (all owner-only in firestore.rules).
const accountDeletionSubcollections = [
  'private',
  'blocks',
  'notifications',
  'favorites',
  'readState',
];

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
  /// Permanently deletes the account and the user's own data.
  /// Throws FirebaseAuthException 'requires-recent-login' when the
  /// session is too old, before deleting anything.
  Future<void> deleteAccount();
}