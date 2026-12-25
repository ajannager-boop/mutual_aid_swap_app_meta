import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password, String name);
  Future<void> resetPassword(String email);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
  Future<void> sendEmailVerification();
  Future<bool> reloadEmailVerified();
}