// Small, dependency-free date and number formatters used across the app.

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// e.g. `10:42:18 PM`
String formatTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '$hour:${_twoDigits(local.minute)}:${_twoDigits(local.second)} $period';
}

/// e.g. `17 Dec 2026`
String formatDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}';
}

/// e.g. `17 Dec 2026, 10:42:18 PM`
String formatDateTime(DateTime dateTime) =>
    '${formatDate(dateTime)}, ${formatTime(dateTime)}';

/// e.g. `86%`
String formatConfidence(double confidence) =>
    '${(confidence.clamp(0.0, 1.0) * 100).round()}%';
