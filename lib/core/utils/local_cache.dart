import 'package:hive/hive.dart';

/// Tiny typed wrapper around a Hive box used for structured local caching.
class LocalCache {
  const LocalCache(this._box);

  final Box<dynamic> _box;

  T? read<T>(String key) {
    final Object? value = _box.get(key);
    return value is T ? value : null;
  }

  Future<void> write(String key, Object? value) => _box.put(key, value);

  Future<void> remove(String key) => _box.delete(key);

  Future<void> clear() => _box.clear();
}
