import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:plain_text_online/core/security/encryption_service.dart';

void main() {
  group('EncryptionService Tests', () {
    late EncryptionService encryptionService;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      encryptionService = EncryptionService();
    });

    test('Encryption and Decryption should work correctly', () async {
      await encryptionService.init();
      
      const originalText = 'This is a secret note.';
      final encryptedText = encryptionService.encryptText(originalText);
      
      expect(encryptedText, isNot(equals(originalText)));
      expect(encryptedText.contains(':'), isTrue); // Should have IV:Data format
      
      final decryptedText = encryptionService.decryptText(encryptedText);
      expect(decryptedText, equals(originalText));
    });

    test('Decrypting with different IV should still work if IV is stored with data', () async {
      await encryptionService.init();
      
      const originalText = 'Another secret.';
      final encryptedText1 = encryptionService.encryptText(originalText);
      final encryptedText2 = encryptionService.encryptText(originalText);
      
      // Since IV is random, encrypted strings should be different
      expect(encryptedText1, isNot(equals(encryptedText2)));
      
      // But both should decrypt to the same text
      expect(encryptionService.decryptText(encryptedText1), equals(originalText));
      expect(encryptionService.decryptText(encryptedText2), equals(originalText));
    });
  });
}
