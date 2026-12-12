import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../offline/hive_boxes.dart';

/// Stores the Sanctum API token in the platform keystore (Android Keystore /
/// iOS Keychain) instead of plain Hive, and keeps an in-memory copy so request
/// interceptors can read it synchronously.
class TokenStorage {
  TokenStorage._();

  static const _tokenKey = 'api_token';
  static const _deviceIdKey = 'device_id';
  static const _legacyHiveTokenKey = 'token';

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  static String? _token;
  static String? _deviceId;

  static String? get token => _token;

  /// Load the token into memory. Must run once before `runApp`.
  /// Migrates a token left in plain Hive by older app versions.
  static Future<void> init() async {
    try {
      _token = await _secure.read(key: _tokenKey);
      _deviceId = await _secure.read(key: _deviceIdKey);
    } catch (e) {
      // Corrupted keystore (e.g. restored backup): start clean, user logs in again.
      debugPrint('Secure storage read failed: $e');
      await _secure.deleteAll();
      _token = null;
    }

    final authBox = Hive.box(HiveBoxes.auth);
    final legacy = authBox.get(_legacyHiveTokenKey);
    if (legacy is String && legacy.isNotEmpty) {
      if (_token == null) await save(legacy);
      await authBox.delete(_legacyHiveTokenKey);
    }

    if (_deviceId == null) {
      final rnd = Random.secure();
      _deviceId = List.generate(8, (_) => rnd.nextInt(36).toRadixString(36)).join();
      await _secure.write(key: _deviceIdKey, value: _deviceId);
    }
  }

  static Future<void> save(String token) async {
    _token = token;
    await _secure.write(key: _tokenKey, value: token);
  }

  static Future<void> clear() async {
    _token = null;
    await _secure.delete(key: _tokenKey);
  }

  /// Stable per-install name sent on login, e.g. "android-k3j9x0ab".
  /// The server names the token after it so admins can revoke a lost phone.
  static String get deviceName {
    final os = kIsWeb ? 'web' : Platform.operatingSystem;
    return '$os-${_deviceId ?? 'unknown'}';
  }
}
