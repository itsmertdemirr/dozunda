import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityService {
  SecurityService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
              aOptions: AndroidOptions(),
            );

  static const _databaseKeyName = 'secure_database_key_v1';

  final FlutterSecureStorage _storage;

  Future<String> databaseKey() async {
    final existing = await _storage.read(key: _databaseKeyName);
    if (existing != null && existing.length >= 32) return existing;

    final key = _randomKey();
    await _storage.write(key: _databaseKeyName, value: key);
    return key;
  }

  Future<void> deleteDatabaseKey() => _storage.delete(key: _databaseKeyName);

  String _randomKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
