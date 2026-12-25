import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../demo/demo_store.dart';

/// One optional photo per listing.
///
/// Firebase Storage needs the Blaze plan, so photos live as a
/// compressed JPEG (base64, max ~300 KB) in their own Firestore
/// document `listingPhotos/{requestId}` — separate from the listing
/// doc so feed streams never download image data. Cards/detail load
/// lazily and cache in memory. The picker recompresses, which also
/// strips EXIF/location metadata.
abstract class PhotoRepository {
  Future<Uint8List?> getPhoto(String requestId);
  Future<void> setPhoto(String requestId, String ownerId, Uint8List bytes);
  Future<void> deletePhoto(String requestId);

  factory PhotoRepository.create() => DemoStore.instance.demoMode
      ? DemoPhotoRepository()
      : FirestorePhotoRepository();
}

final _cache = <String, Uint8List?>{};

class FirestorePhotoRepository implements PhotoRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<Uint8List?> getPhoto(String requestId) async {
    if (_cache.containsKey(requestId)) return _cache[requestId];
    try {
      final snap = await _db.collection('listingPhotos').doc(requestId).get();
      final data = snap.data()?['data'] as String?;
      final bytes = data == null ? null : base64Decode(data);
      _cache[requestId] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> setPhoto(
      String requestId, String ownerId, Uint8List bytes) async {
    await _db.collection('listingPhotos').doc(requestId).set({
      'ownerId': ownerId,
      'data': base64Encode(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _cache[requestId] = bytes;
  }

  @override
  Future<void> deletePhoto(String requestId) async {
    await _db.collection('listingPhotos').doc(requestId).delete();
    _cache[requestId] = null;
  }
}

class DemoPhotoRepository implements PhotoRepository {
  @override
  Future<Uint8List?> getPhoto(String requestId) async {
    final raw = DemoStore.instance.listingPhotos[requestId];
    return raw == null ? null : base64Decode(raw);
  }

  @override
  Future<void> setPhoto(
      String requestId, String ownerId, Uint8List bytes) async {
    DemoStore.instance.setListingPhoto(requestId, base64Encode(bytes));
  }

  @override
  Future<void> deletePhoto(String requestId) async {
    DemoStore.instance.setListingPhoto(requestId, null);
  }
}
