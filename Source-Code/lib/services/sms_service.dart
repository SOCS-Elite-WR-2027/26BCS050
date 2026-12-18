import 'package:url_launcher/url_launcher.dart';

/// Builds and opens a pre-filled SMS in the device's default messaging app.
/// No SMS is sent automatically and no SMS permission is required.
class SmsService {
  Uri buildSmsUri({required String phone, required String message}) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    return Uri.parse('sms:$cleaned?body=${Uri.encodeComponent(message)}');
  }

  Future<bool> openSms({required String phone, required String message}) async {
    if (phone.replaceAll(RegExp(r'[^0-9]'), '').isEmpty) return false;
    final uri = buildSmsUri(phone: phone, message: message);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {
      // Fall through to the platform default below.
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
