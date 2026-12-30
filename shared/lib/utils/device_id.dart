import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceIdHelper {
  static const _storageKey = 'keyroom_device_user_id';
  static const _storage = FlutterSecureStorage();

  static Future<String> getOrCreateUserId() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.length == 16) {
      return existing;
    }

    String rawSeed = 'fallback-keyroom-seed';
    try {
      final info = DeviceInfoPlugin();
      final android = await info.androidInfo;
      rawSeed = '${android.id}|${android.fingerprint}|${android.model}';
    } catch (_) {
      rawSeed = 'non-android-${DateTime.now().millisecondsSinceEpoch}';
    }

    final digest = sha256.convert(utf8.encode(rawSeed)).toString();
    final userId = digest.substring(0, 16);
    await _storage.write(key: _storageKey, value: userId);
    return userId;
  }

  static String shortId(String userId, {int length = 8}) {
    if (userId.length <= length) return userId;
    return userId.substring(0, length);
  }
}
