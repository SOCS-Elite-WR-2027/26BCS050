/// Small, dependency-free date and time formatting helpers.
class TimeFormat {
  TimeFormat._();

  static const List<String> _months = <String>[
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

  /// e.g. `14:07:32`
  static String clock(DateTime time) {
    final local = time.toLocal();
    return '${_two(local.hour)}:${_two(local.minute)}:${_two(local.second)}';
  }

  /// e.g. `19 Dec 2026, 14:07`
  static String dateTime(DateTime time) {
    final local = time.toLocal();
    return '${local.day} ${_months[local.month - 1]} ${local.year}, '
        '${_two(local.hour)}:${_two(local.minute)}';
  }

  /// e.g. `19 Dec`
  static String date(DateTime time) {
    final local = time.toLocal();
    return '${local.day} ${_months[local.month - 1]}';
  }

  /// e.g. `just now`, `5 min ago`, `2 h ago`, `19 Dec`
  static String relative(DateTime time, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(time);
    if (difference.isNegative || difference.inSeconds < 60) return 'just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours < 24) return '${difference.inHours} h ago';
    return date(time);
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
