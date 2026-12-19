import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/alert_event.dart';
import '../models/app_settings.dart';
import '../models/sound_category.dart';
import '../models/sound_detection.dart';
import '../services/alert_gate.dart';
import '../services/alert_service.dart';
import '../services/background_monitor.dart';
import '../services/emergency_service.dart';
import '../services/sound_matcher.dart';
import '../services/sound_monitor.dart';
import '../services/storage_service.dart';
import '../services/yamnet_classifier.dart';

enum MonitorStatus { idle, starting, listening, interrupted, error }

enum SosOutcome { opened, noContact, failed }

/// Single source of truth for the UI: settings, history, monitoring status and
/// the latest alert. Owns the services but delegates all heavy work to them.
class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    required this.monitor,
    required this.gate,
    required this.background,
    required this.alerts,
    required this.emergency,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _settings = storage.loadSettings();
    _history = storage.loadHistory();
    gate.cooldown = _settings.cooldown;
  }

  /// Builds the real service graph used by the app.
  static Future<AppState> production(StorageService storage) async {
    final labels = await YamNetClassifier.loadLabels();
    final gate = AlertGate();
    return AppState(
      storage: storage,
      monitor: SoundMonitor(
        classifier: YamNetClassifier(),
        matcher: SoundMatcher(labels),
        gate: gate,
      ),
      gate: gate,
      background: BackgroundMonitor(),
      alerts: AlertService(),
      emergency: const EmergencyService(),
    );
  }

  final StorageService storage;
  final SoundMonitor monitor;
  final AlertGate gate;
  final BackgroundMonitor background;
  final AlertNotifier alerts;
  final EmergencyService emergency;
  final DateTime Function() _clock;

  late AppSettings _settings;
  late List<AlertEvent> _history;

  MonitorStatus _status = MonitorStatus.idle;
  String? _statusMessage;
  double _level = 0;
  SoundDetection? _lastDetection;
  bool _lastDetectionWasTest = false;
  bool _backgroundServiceRunning = false;

  DateTime _lastLevelNotify = DateTime.fromMillisecondsSinceEpoch(0);
  String? _lastError;
  DateTime? _lastErrorAt;
  Timer? _serviceCheckTimer;

  AppSettings get settings => _settings;
  List<AlertEvent> get history => List<AlertEvent>.unmodifiable(_history);
  MonitorStatus get status => _status;
  String? get statusMessage => _statusMessage;
  double get level => _level;
  SoundDetection? get lastDetection => _lastDetection;
  bool get lastDetectionWasTest => _lastDetectionWasTest;
  bool get backgroundServiceRunning => _backgroundServiceRunning;

  bool get isMonitoring =>
      _status == MonitorStatus.starting ||
      _status == MonitorStatus.listening ||
      _status == MonitorStatus.interrupted;

  bool get isListening => _status == MonitorStatus.listening;

  /// Loads hardware capabilities and cleans up a service left over from a
  /// previous process (no audio session is attached to it after a cold start).
  Future<void> initialize() async {
    await alerts.initialize();
    try {
      if (await background.isRunning()) {
        await background.stop();
      }
    } catch (_) {
      // The foreground service plugin may be unavailable in tests.
    }
  }

  Future<void> startMonitoring() async {
    if (_status == MonitorStatus.starting || isMonitoring) return;
    _status = MonitorStatus.starting;
    _statusMessage = null;
    notifyListeners();

    // The microphone permission must be granted before an Android 14+
    // microphone foreground service can start, so open the audio stream first.
    try {
      await monitor.start(
        threshold: () => _settings.detectionThreshold,
        onDetection: _handleDetection,
        onLevel: _handleLevel,
        onError: _handleMonitorError,
      );
    } on MonitorPermissionException {
      _status = MonitorStatus.error;
      _statusMessage =
          'Microphone permission denied. Enable it in Android settings to monitor sounds.';
      notifyListeners();
      return;
    } catch (error) {
      _status = MonitorStatus.error;
      _statusMessage = 'Could not start monitoring: $error';
      notifyListeners();
      return;
    }

    var serviceStarted = false;
    if (_settings.backgroundMonitoringEnabled) {
      try {
        serviceStarted = await background.start();
      } catch (_) {
        serviceStarted = false;
      }
    }
    _backgroundServiceRunning = serviceStarted;

    _status = MonitorStatus.listening;
    if (serviceStarted) {
      _statusMessage = 'Monitoring now, including while minimised or locked.';
      _serviceCheckTimer?.cancel();
      _serviceCheckTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) => unawaited(refreshBackgroundState()),
      );
    } else if (_settings.backgroundMonitoringEnabled) {
      _statusMessage =
          'Monitoring while the app is open. Background service could not start.';
    } else {
      _statusMessage =
          'Monitoring while the app is open. Background monitoring is off.';
    }
    notifyListeners();
  }

  Future<void> stopMonitoring() async {
    _serviceCheckTimer?.cancel();
    _serviceCheckTimer = null;
    await monitor.stop();
    try {
      await background.stop();
    } catch (_) {
      // Best effort.
    }
    await alerts.cancel();
    _backgroundServiceRunning = false;
    _status = MonitorStatus.idle;
    _statusMessage = null;
    _level = 0;
    notifyListeners();
  }

  void _handleDetection(SoundDetection detection) {
    _lastDetection = _settings.visualAlertsEnabled ? detection : null;
    _lastDetectionWasTest = false;
    _history.insert(0, AlertEvent.fromDetection(detection));
    if (_history.length > AppConstants.maxHistoryEntries) {
      _history.removeRange(
        AppConstants.maxHistoryEntries,
        _history.length,
      );
    }
    unawaited(storage.saveHistory(_history));
    if (_settings.vibrationEnabled) {
      unawaited(alerts.vibrateFor(detection.category));
    }
    notifyListeners();
  }

  void _handleLevel(double level) {
    _level = level.clamp(0.0, 1.0);
    final now = _clock();
    if (now.difference(_lastLevelNotify) >=
        const Duration(milliseconds: 120)) {
      _lastLevelNotify = now;
      notifyListeners();
    }
  }

  void _handleMonitorError(String message) {
    final now = _clock();
    final isRepeat =
        _lastError == message &&
        _lastErrorAt != null &&
        now.difference(_lastErrorAt!) < const Duration(seconds: 5);
    _lastError = message;
    _lastErrorAt = now;
    if (isRepeat) return;

    _statusMessage = message;
    if (message.startsWith('Microphone stream stopped')) {
      _status = MonitorStatus.interrupted;
    }
    notifyListeners();
  }

  Future<void> refreshBackgroundState() async {
    if (_status != MonitorStatus.listening) return;
    try {
      final running = await background.isRunning();
      _backgroundServiceRunning = running;
      if (!running && _settings.backgroundMonitoringEnabled) {
        _status = MonitorStatus.interrupted;
        _statusMessage =
            'Background monitoring stopped. Sound detection continues while the app is open.';
        notifyListeners();
      }
    } catch (_) {
      // Ignore transient platform errors.
    }
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    gate.cooldown = next.cooldown;
    await storage.saveSettings(next);
    notifyListeners();
  }

  Future<void> saveEmergencyContact({
    required String name,
    required String phone,
  }) {
    return updateSettings(
      _settings.copyWith(
        emergencyContactName: name.trim(),
        emergencyContactPhone: phone.trim(),
      ),
    );
  }

  Future<void> clearHistory() async {
    _history = <AlertEvent>[];
    await storage.saveHistory(_history);
    notifyListeners();
  }

  /// Clearly-labelled test preview: shows the alert and vibrates, but is not
  /// a real detection and is never saved to history.
  void previewTestAlert(SoundCategory category) {
    _lastDetection = SoundDetection(
      category: category,
      confidence: 1,
      timestamp: _clock(),
      matchedLabel: 'Test preview',
      isTest: true,
    );
    _lastDetectionWasTest = true;
    if (_settings.vibrationEnabled) {
      unawaited(alerts.vibrateFor(category));
    }
    notifyListeners();
  }

  void dismissAlert() {
    _lastDetection = null;
    _lastDetectionWasTest = false;
    notifyListeners();
  }

  Future<SosOutcome> sendSos() async {
    if (!_settings.hasEmergencyContact) return SosOutcome.noContact;
    final opened = await emergency.sendSos(
      phone: _settings.emergencyContactPhone,
      message: emergency.buildSosMessage(
        contactName: _settings.emergencyContactName,
      ),
    );
    return opened ? SosOutcome.opened : SosOutcome.failed;
  }

  Future<bool> canIgnoreBatteryOptimizations() =>
      background.canIgnoreBatteryOptimizations();

  Future<void> requestIgnoreBatteryOptimizations() =>
      background.requestIgnoreBatteryOptimizations();

  @override
  void dispose() {
    _serviceCheckTimer?.cancel();
    unawaited(monitor.dispose());
    unawaited(background.dispose());
    unawaited(alerts.cancel());
    super.dispose();
  }
}
