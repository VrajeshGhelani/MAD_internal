import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  final _storage = const FlutterSecureStorage();
  final _keyName = 'loyalty_vault_key';
  
  encrypt.Key? _key;
  encrypt.IV? _iv;

  Future<void> init() async {
    String? storedKey = await _storage.read(key: _keyName);
    
    if (storedKey == null) {
      // Generate a new 32-byte key for AES-256
      final newKey = encrypt.Key.fromSecureRandom(32);
      final newIv = encrypt.IV.fromSecureRandom(16);
      
      await _storage.write(key: _keyName, value: newKey.base64);
      await _storage.write(key: '${_keyName}_iv', value: newIv.base64);
      
      _key = newKey;
      _iv = newIv;
    } else {
      String? storedIv = await _storage.read(key: '${_keyName}_iv');
      _key = encrypt.Key.fromBase64(storedKey);
      _iv = encrypt.IV.fromBase64(storedIv ?? encrypt.IV.fromLength(16).base64);
    }
  }

  String encryptValue(String plainText) {
    if (_key == null || _iv == null) return plainText; // Not initialized or fallback
    final encrypter = encrypt.Encrypter(encrypt.AES(_key!));
    final encrypted = encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  String decryptValue(String encryptedText) {
    if (_key == null || _iv == null) return encryptedText;
    try {
      final encrypter = encrypt.Encrypter(encrypt.AES(_key!));
      final decrypted = encrypter.decrypt64(encryptedText, iv: _iv);
      return decrypted;
    } catch (e) {
      return 'Error: Decryption Failed';
    }
  }
}
