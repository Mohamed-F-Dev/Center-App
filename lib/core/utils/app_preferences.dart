import 'package:get_storage/get_storage.dart';

import '../constants/storage_keys.dart';

/// Fast key-value flags backed by GetStorage.
class AppPreferences {
  const AppPreferences(this._storage);

  final GetStorage _storage;

  bool get hasSeenIntro =>
      _storage.read<bool>(StorageKeys.hasSeenIntro) ?? false;

  Future<void> setHasSeenIntro(bool value) async {
    await _storage.write(StorageKeys.hasSeenIntro, value);
  }

  bool get lastKnownOnline =>
      _storage.read<bool>(StorageKeys.lastKnownOnline) ?? true;

  Future<void> setLastKnownOnline(bool value) async {
    await _storage.write(StorageKeys.lastKnownOnline, value);
  }

  String get savedLoginEmail =>
      _storage.read<String>(StorageKeys.savedLoginEmail) ?? '';

  Future<void> setSavedLoginEmail(String value) async {
    await _storage.write(StorageKeys.savedLoginEmail, value);
  }

  String get savedLoginRole =>
      _storage.read<String>(StorageKeys.savedLoginRole) ?? '';

  Future<void> setSavedLoginRole(String value) async {
    await _storage.write(StorageKeys.savedLoginRole, value);
  }
}
