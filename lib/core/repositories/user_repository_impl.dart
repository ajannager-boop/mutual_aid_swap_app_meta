import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../geo.dart';
import '../models/user_model.dart';
import 'user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = Map<String, dynamic>.from(doc.data() ?? {});
    // Email lives in the owner-only private subdoc; merge it back when
    // readable (own profile). Legacy docs may still carry it inline.
    try {
      final priv = await _db
          .collection('users')
          .doc(uid)
          .collection('private')
          .doc('contact')
          .get();
      final email = priv.data()?['email'];
      if (email is String && email.isNotEmpty) data['email'] = email;
    } catch (_) {}
    return UserModel.fromJson(data, uid: uid);
  }

  @override
  Future<void> saveUser(UserModel user) async {
    final publicData = user.toJson()
      ..remove('uid')
      ..remove('email')
      // Verified state comes from Auth, never from client input;
      // rules also pin it to the ID-token claim.
      ..['emailVerified'] =
          FirebaseAuth.instance.currentUser?.emailVerified ?? false
      ..['latitude'] = approximateCoordinateOrNull(user.latitude)
      ..['longitude'] = approximateCoordinateOrNull(user.longitude);
    await _db
        .collection('users')
        .doc(user.uid)
        .set(publicData, SetOptions(merge: true));
    if (user.email.isNotEmpty) {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('private')
          .doc('contact')
          .set({'email': user.email}, SetOptions(merge: true));
    }
  }
}