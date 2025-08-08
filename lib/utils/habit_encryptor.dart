import 'package:encrypt/encrypt.dart';

class HabitEncryptor {
  // ✅ Fixed 32-character key (required for AES-256)
  static const String _fixedKey = 'my32lengthsupersecretnooneknows1';

  /// Returns a constant AES key
  static Future<Key> getEncryptionKey() async {
    return Key.fromUtf8(_fixedKey);
  }

  /// Encrypts plain text using AES-256 with a random IV
  static Future<Map<String, String>> encryptText(String plainText) async {
    final key = await getEncryptionKey();
    final iv = IV.fromSecureRandom(16); // Random IV ensures better security
    final encrypter = Encrypter(AES(key));

    final encrypted = encrypter.encrypt(plainText, iv: iv);

    return {
      'text': encrypted.base64,
      'iv': iv.base64,
    };
  }

  /// Decrypts encrypted map containing 'text' and 'iv'
  static Future<String> decryptText(Map<String, dynamic> encryptedMap) async {
    final text = encryptedMap['text'];
    final ivRaw = encryptedMap['iv'];

    if (text is! String || ivRaw is! String) {
      throw ArgumentError('Encrypted data must contain string "text" and "iv".');
    }

    final key = await getEncryptionKey();
    final encryptedText = Encrypted.fromBase64(text);
    final iv = IV.fromBase64(ivRaw);
    final encrypter = Encrypter(AES(key));

    return encrypter.decrypt(encryptedText, iv: iv);
  }
}
