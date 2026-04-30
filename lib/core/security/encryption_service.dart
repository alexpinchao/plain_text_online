import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const String _keyName = 'encryption_key';
  final FlutterSecureStorage _storage;
  encrypt.Key? _cachedKey;

  EncryptionService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> init() async {
    if (_cachedKey != null) return;

    String? keyStr = await _storage.read(key: _keyName);
    if (keyStr == null) {
      final key = encrypt.Key.fromSecureRandom(32);
      await _storage.write(key: _keyName, value: key.base64);
      _cachedKey = key;
    } else {
      _cachedKey = encrypt.Key.fromBase64(keyStr);
    }
  }

  String encryptText(String text) {
    if (_cachedKey == null) throw Exception('EncryptionService not initialized');

    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(_cachedKey!, mode: encrypt.AESMode.cbc));

    final encrypted = encrypter.encrypt(text, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  String decryptText(String encryptedData) {
    if (_cachedKey == null) throw Exception('EncryptionService not initialized');

    final parts = encryptedData.split(':');
    if (parts.length != 2) return encryptedData; // fallback: return raw data

    try {
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypted = encrypt.Encrypted.fromBase64(parts[1]);

      final encrypter = encrypt.Encrypter(encrypt.AES(_cachedKey!, mode: encrypt.AESMode.cbc));
      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      // If a stored note has corrupted ciphertext (e.g. from a previous
      // duplication bug), return the raw data so the user can see and
      // delete the broken note rather than crashing the app.
      return '[decryption error]';
    }
  }
}
