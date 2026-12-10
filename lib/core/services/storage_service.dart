import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

/// Shared interface for key-value local persistence across SD Travelers.
abstract interface class LocalStorageService {
  Future<String?> getString(String key);
  Future<bool> saveString(String key, String value);
  Future<bool?> getBool(String key);
  Future<bool> saveBool(String key, bool value);
  Future<List<String>?> getStringList(String key);
  Future<bool> saveStringList(String key, List<String> value);
  Future<void> remove(String key);
}

/// Simple `GetStorage`-backed local key-value storage service with safe
/// in-memory fallback for unit/widget tests where native `path_provider`
/// channels are unavailable.
class GetStorageService implements LocalStorageService {
  GetStorageService({GetStorage? box, bool useMemoryOnly = false})
    : _box = box,
      _useMemoryOnly = useMemoryOnly;

  static const String defaultContainer = 'sd_travelers_box';
  static final Map<String, Object?> _fallbackMemory = <String, Object?>{};
  static bool _storageInitialized = false;

  final GetStorage? _box;
  final bool _useMemoryOnly;

  /// Must be called once during app startup (`main.dart`).
  static Future<void> init() async {
    if (_storageInitialized) return;
    try {
      await GetStorage.init(defaultContainer);
      _storageInitialized = true;
    } catch (_) {
      // Widget/headless environments fall back cleanly to memory storage.
      _storageInitialized = false;
    }
  }

  /// Clears in-memory fallback state between tests.
  @visibleForTesting
  static void resetTestMemory() {
    _fallbackMemory.clear();
  }

  GetStorage? get _activeBox {
    if (_useMemoryOnly) return null;
    if (_box != null) return _box;
    if (!_storageInitialized) return null;
    return GetStorage(defaultContainer);
  }

  T? readSync<T>(String key) {
    final box = _activeBox;
    final value = box != null ? box.read<Object?>(key) : _fallbackMemory[key];
    return value is T ? value : null;
  }

  Future<bool> writeSync(String key, Object? value) async {
    final box = _activeBox;
    if (box != null) {
      await box.write(key, value);
    } else {
      _fallbackMemory[key] = value;
    }
    return true;
  }

  @override
  Future<String?> getString(String key) async => readSync<String>(key);

  @override
  Future<bool> saveString(String key, String value) => writeSync(key, value);

  @override
  Future<bool?> getBool(String key) async => readSync<bool>(key);

  @override
  Future<bool> saveBool(String key, bool value) => writeSync(key, value);

  @override
  Future<List<String>?> getStringList(String key) async {
    final box = _activeBox;
    final raw = box != null ? box.read<Object?>(key) : _fallbackMemory[key];
    if (raw is List) {
      return raw.map((item) => item.toString()).toList();
    }
    return null;
  }

  @override
  Future<bool> saveStringList(String key, List<String> value) =>
      writeSync(key, value);

  @override
  Future<void> remove(String key) async {
    final box = _activeBox;
    if (box != null) {
      await box.remove(key);
    } else {
      _fallbackMemory.remove(key);
    }
  }
}
