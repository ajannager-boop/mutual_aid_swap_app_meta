import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../demo/demo_store.dart';
import '../lru_cache.dart';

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

/// Bounded in-memory photo cache shared by both repositories
/// (keys are mode-prefixed so demo and real ids never collide).
/// At most 24 photos / ~8 MB of decoded bytes; null entries cache
/// "this listing has no photo" so cards don't refetch every build.
final _cache = LruCache<String, Uint8List?>(
  maxEntries: 24,
  maxBytes: 8 * 1024 * 1024,
  sizeOf: (bytes) => bytes?.length ?? 0,
);

class FirestorePhotoRepository implements PhotoRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // Concurrent first loads of the same photo share one fetch.
  static final _inFlight = <String, Future<Uint8List?>>{};

  String _key(String requestId) => 'fs:$requestId';

  @override
  Future<Uint8List?> getPhoto(String requestId) {
    final key = _key(requestId);
    if (_cache.containsKey(key)) return Future.value(_cache.get(key));
    return _inFlight.putIfAbsent(key, () async {
      try {
        final snap = await _db.collection('listingPhotos').doc(requestId).get();
        final data = snap.data()?['data'] as String?;
        final bytes = data == null ? null : base64Decode(data);
        _cache.put(key, bytes);
        return bytes;
      } catch (_) {
        return null;
      } finally {
        _inFlight.remove(key);
      }
    });
  }

  @override
  Future<void> setPhoto(
      String requestId, String ownerId, Uint8List bytes) async {
    await _db.collection('listingPhotos').doc(requestId).set({
      'ownerId': ownerId,
      'data': base64Encode(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _cache.put(_key(requestId), bytes);
  }

  @override
  Future<void> deletePhoto(String requestId) async {
    await _db.collection('listingPhotos').doc(requestId).delete();
    _cache.put(_key(requestId), null);
  }
}

class DemoPhotoRepository implements PhotoRepository {
  String _key(String requestId) => 'demo:$requestId';

  @override
  Future<Uint8List?> getPhoto(String requestId) async {
    final key = _key(requestId);
    if (_cache.containsKey(key)) return _cache.get(key);
    final raw = DemoStore.instance.listingPhotos[requestId];
    final bytes = raw == null ? null : base64Decode(raw);
    _cache.put(key, bytes);
    return bytes;
  }

  @override
  Future<void> setPhoto(
      String requestId, String ownerId, Uint8List bytes) async {
    DemoStore.instance.setListingPhoto(requestId, base64Encode(bytes));
    _cache.put(_key(requestId), bytes);
  }

  @override
  Future<void> deletePhoto(String requestId) async {
    DemoStore.instance.setListingPhoto(requestId, null);
    _cache.put(_key(requestId), null);
  }
}
