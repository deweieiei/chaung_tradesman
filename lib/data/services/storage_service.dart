import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// จัดการ token (SecureStorage) + settings (SharedPreferences)
class StorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ---- Keys -----------------------------------------------------------
  static const _keyAccess   = 'ct_access';
  static const _keyRefresh  = 'ct_refresh';
  static const _keyLang     = 'ct_lang';

  // ---- Access Token ---------------------------------------------------
  static Future<void>    saveAccessToken(String t) => _storage.write(key: _keyAccess, value: t);
  static Future<String?> getAccessToken()           => _storage.read(key: _keyAccess);
  static Future<void>    deleteAccessToken()        => _storage.delete(key: _keyAccess);

  // ---- Refresh Token --------------------------------------------------
  static Future<void>    saveRefreshToken(String t) => _storage.write(key: _keyRefresh, value: t);
  static Future<String?> getRefreshToken()           => _storage.read(key: _keyRefresh);
  static Future<void>    deleteRefreshToken()        => _storage.delete(key: _keyRefresh);

  // ---- Save/Delete Both -----------------------------------------------
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    await saveRefreshToken(refreshToken);
  }

  static Future<void> clearTokens() async {
    await deleteAccessToken();
    await deleteRefreshToken();
  }

  // ---- Language -------------------------------------------------------
  static Future<void> saveLang(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLang, lang);
  }

  static Future<String> getLang() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLang) ?? 'th';
  }

  // ---- Clear all (logout) --------------------------------------------
  static Future<void> clearAll() async {
    await clearTokens();
    // ไม่ลบ lang — เพื่อให้ user เปิดแอพครั้งหน้ายังได้ภาษาเดิม
  }
}
