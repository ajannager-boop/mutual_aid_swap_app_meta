import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  @override
  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _ensureUserDoc(cred.user!);
  }

  @override
  Future<UserModel> signUp(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(name);
    try {
      await cred.user!.sendEmailVerification();
    } catch (_) {}
    final user = UserModel(
      uid: cred.user!.uid,
      name: name,
      email: email.trim(),
    );
    try {
      await _writeUserDoc(user);
    } catch (_) {}
    return user;
  }

  @override
  @override
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  @override
  Future<bool> reloadEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    if (verified) {
      try {
        await _db
            .collection('users')
            .doc(user.uid)
            .set({'emailVerified': true}, SetOptions(merge: true));
      } catch (_) {}
    }
    return verified;
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _ensureUserDoc(user);
  }

  Future<UserModel> _ensureUserDoc(User user) async {
    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final model = UserModel.fromJson(doc.data() ?? {}, uid: user.uid);
        if (model.emailVerified != user.emailVerified) {
          try {
            await _db.collection('users').doc(user.uid).set(
                {'emailVerified': user.emailVerified},
                SetOptions(merge: true));
          } catch (_) {}
          return model.copyWith(emailVerified: user.emailVerified);
        }
        return model;
      }
    } catch (_) {}
    final model = UserModel(
      uid: user.uid,
      name: user.displayName ?? user.email?.split('@').first ?? 'Kullanıcı',
      email: user.email ?? '',
      emailVerified: user.emailVerified,
    );
    try {
      await _writeUserDoc(model);
    } catch (_) {}
    return model;
  }

  /// Public profile doc never contains email; contact data goes to the
  /// owner-only private subdoc (see firestore.rules).
  Future<void> _writeUserDoc(UserModel user) async {
    final publicData = user.toJson()
      ..remove('uid')
      ..remove('email')
      ..['emailVerified'] = _auth.currentUser?.emailVerified ?? false;
    await _db.collection('users').doc(user.uid).set(publicData);
    if (user.email.isNotEmpty) {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('private')
          .doc('contact')
          .set({'email': user.email});
    }
  }
}