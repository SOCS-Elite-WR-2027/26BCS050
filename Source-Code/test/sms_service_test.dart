import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/services/sms_service.dart';

void main() {
  group('SmsService', () {
    final service = SmsService();

    test('builds a pre-filled sms URI and cleans the phone number', () {
      final uri = service.buildSmsUri(
        phone: '+91 (98765) 43210',
        message: 'SOS! I need help & please come now.',
      );
      expect(uri.scheme, 'sms');
      expect(uri.path, '+919876543210');
      expect(uri.queryParameters['body'], 'SOS! I need help & please come now.');
      // Spaces must be percent-encoded rather than '+' for SMS app compatibility.
      expect(uri.toString(), contains('%20'));
      expect(uri.query, isNot(contains('+')));
      expect(uri.queryParameters['body'], isNot(contains('+')));
    });

    test('openSms returns false without a valid phone', () async {
      expect(await service.openSms(phone: '', message: 'help'), isFalse);
      expect(await service.openSms(phone: '---', message: 'help'), isFalse);
    });
  });
}
