import 'package:url_launcher/url_launcher.dart';

/// Builds and opens the SOS text message. No SMS permission is needed because
/// the user's messaging app is opened with a pre-filled draft.
class EmergencyService {
  const EmergencyService();

  String buildSosMessage({String? contactName}) {
    final greeting = contactName == null || contactName.trim().isEmpty
        ? 'SOS'
        : 'SOS from ${contactName.trim()}';
    return '$greeting - I need emergency help. '
        'I am deaf or hard of hearing, so please contact me by text. '
        'This message was prepared with SafeAlert Deaf.';
  }

  /// Returns true when a messaging app was opened.
  Future<bool> sendSos({
    required String phone,
    required String message,
  }) async {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri(
      scheme: 'sms',
      path: trimmed,
      queryParameters: <String, String>{'body': message},
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
