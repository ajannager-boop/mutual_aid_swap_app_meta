import 'dart:collection';

/// Bounded least-recently-used cache.
///
/// Caps both the entry count and, when [sizeOf] is given, the total
/// size (e.g. decoded photo bytes), evicting least-recently-used
/// entries first. A single value larger than [maxBytes] is not
/// stored at all, so one huge photo cannot flush the whole cache.
class LruCache<K, V> {
  LruCache({required this.maxEntries, this.maxBytes, this.sizeOf})
      : assert(maxEntries > 0);

  final int maxEntries;
  final int? maxBytes;
  final int Function(V value)? sizeOf;

  // LinkedHashMap keeps insertion order; re-inserting on access
  // moves an entry to the most-recently-used end.
  final LinkedHashMap<K, V> _entries = LinkedHashMap<K, V>();
  int _totalBytes = 0;

  int get length => _entries.length;
  int get totalBytes => _totalBytes;
  bool containsKey(K key) => _entries.containsKey(key);

  int _size(V value) => sizeOf?.call(value) ?? 0;

  /// Returns the value for [key] (which may legitimately be null
  /// when V is nullable) and marks it most-recently-used. Use
  /// [containsKey] to tell "cached null" from "not cached".
  V? get(K key) {
    if (!_entries.containsKey(key)) return null;
    final value = _entries.remove(key) as V;
    _entries[key] = value;
    return value;
  }

  void put(K key, V value) {
    final size = _size(value);
    if (maxBytes != null && size > maxBytes!) {
      remove(key);
      return;
    }
    if (_entries.containsKey(key)) {
      _totalBytes -= _size(_entries.remove(key) as V);
    }
    _entries[key] = value;
    _totalBytes += size;
    while (_entries.length > maxEntries ||
        (maxBytes != null && _totalBytes > maxBytes!)) {
      final eldest = _entries.keys.first;
      _totalBytes -= _size(_entries.remove(eldest) as V);
    }
  }

  void remove(K key) {
    if (_entries.containsKey(key)) {
      _totalBytes -= _size(_entries.remove(key) as V);
    }
  }

  void clear() {
    _entries.clear();
    _totalBytes = 0;
  }
}
