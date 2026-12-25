import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../google_sign_in_config.dart';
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
  Future<UserModel?> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');
      final cred = await _auth.signInWithPopup(provider);
      return _ensureUserDoc(cred.user!);
    }
    if (googleWebClientId.isEmpty) {
      throw FirebaseAuthException(code: 'google-not-configured');
    }
    final google = GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: googleWebClientId,
    );
    final account = await google.signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    return _ensureUserDoc(cred.user!);
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final uid = user.uid;
    // Firebase only deletes accounts with a recent sign-in. Check
    // first so we never erase the data and then fail on the account.
    final lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn == null ||
        DateTime.now().difference(lastSignIn) >
            const Duration(minutes: 5)) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }

    Future<void> deleteDocs(
        Iterable<DocumentReference<Map<String, dynamic>>> refs) async {
      var batch = _db.batch();
      var count = 0;
      for (final ref in refs) {
        batch.delete(ref);
        if (++count == 400) {
          await batch.commit();
          batch = _db.batch();
          count = 0;
        }
      }
      if (count > 0) await batch.commit();
    }

    Future<void> deleteQuery(Query<Map<String, dynamic>> query) async {
      final snap = await query.get();
      await deleteDocs(snap.docs.map((d) => d.reference));
    }

    // Own listing photos, then own listings.
    final ownListings = await _db
        .collection('requests')
        .where('ownerId', isEqualTo: uid)
        .get();
    await deleteDocs(ownListings.docs
        .where((d) => d.data()['hasPhoto'] == true)
        .map((d) => _db.collection('listingPhotos').doc(d.id)));
    await deleteDocs(ownListings.docs.map((d) => d.reference));
    // Group messages sent in other people's groups.
    final joined = await _db
        .collection('requests')
        .where('participants', arrayContains: uid)
        .get();
    for (final listing in joined.docs) {
      if (listing.data()['ownerId'] == uid) continue;
      await deleteQuery(listing.reference
          .collection('groupMessages')
          .where('senderId', isEqualTo: uid));
    }
    // Applications on both sides, with own sent messages first.
    for (final field in ['applicantId', 'ownerId']) {
      final apps = await _db
          .collection('applications')
          .where(field, isEqualTo: uid)
          .get();
      for (final app in apps.docs) {
        await deleteQuery(app.reference
            .collection('messages')
            .where('senderId', isEqualTo: uid));
      }
      await deleteDocs(apps.docs.map((d) => d.reference));
    }
    // Ratings given, then profile subcollections and the profile.
    await deleteQuery(
        _db.collection('ratings').where('fromUid', isEqualTo: uid));
    final userDoc = _db.collection('users').doc(uid);
    for (final sub in ['private', 'blocks', 'notifications']) {
      await deleteQuery(userDoc.collection(sub));
    }
    await userDoc.delete();
    if (!kIsWeb) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
    await user.delete();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> logout() async {
    if (!kIsWeb) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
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