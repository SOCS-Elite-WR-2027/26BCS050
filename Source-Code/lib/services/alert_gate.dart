/// Per-category cooldown so one alarm does not produce a burst of alerts.
///
/// Pure Dart with an injectable clock, so it is fully unit tested.
class AlertGate {
  AlertGate({
    this.cooldown = const Duration(seconds: 20),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  Duration cooldown;
  final DateTime Function() _clock;
  final Map<String, DateTime> _lastAlert = <String, DateTime>{};

  bool canAlert(String categoryId) {
    final last = _lastAlert[categoryId];
    if (last == null) return true;
    return _clock().difference(last) >= cooldown;
  }

  /// Records an alert and returns true when it is allowed.
  bool tryAlert(String categoryId) {
    if (!canAlert(categoryId)) return false;
    _lastAlert[categoryId] = _clock();
    return true;
  }

  DateTime? lastAlertAt(String categoryId) => _lastAlert[categoryId];

  void reset() => _lastAlert.clear();
}
