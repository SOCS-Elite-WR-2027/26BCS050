import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/alert_record.dart';
import '../models/app_settings.dart';
import '../models/sound_type.dart';
import '../services/alert_feedback_service.dart';
import '../services/audio_monitor.dart';
import '../services/classifier_factory.dart';
import '../services/detection_engine.dart';
import '../services/sms_service.dart';
import '../services/sound_classifier.dart';
import '../services/storage_service.dart';

/// Central application state: settings, alert history, live monitoring and
/// the active full-screen alert. Kept intentionally small and dependency-free.
class AppController extends ChangeNotifier {
  AppController({
    StorageService? storage,
    SoundClassifier? classifier,
    AlertFeedbackService? feedback,
    SmsService? sms,
  })  : _storage = storage ?? StorageService(),
        _classifier = classifier ?? createSoundClassifier(),
        _feedback = feedback ?? AlertFeedbackService(),
        _sms = sms ?? SmsService() {
    _monitor = AudioMonitor(
      classifier: _classifier,
      engine: DetectionEngine.fromSensitivity(_settings.sensitivity),
      onDetection: _onDetection,
      onLevel: _onLevel,
      onError: _onMonitorError,
    );
  }

  static const int historyLimit = 100;

  final StorageService _storage;
  final SoundClassifier _classifier;
  final AlertFeedbackService _feedback;
  final SmsService _sms;
  late final AudioMonitor _monitor;

  /// Microphone level for the Home meter, kept separate to avoid rebuilding
  /// the whole app for every audio chunk.
  final ValueNotifier<double> soundLevel = ValueNotifier<double>(0);

  AppSettings _settings = const AppSettings();
  List<AlertRecord> _history = <AlertRecord>[];
  AlertRecord? _latestAlert;
  AlertRecord? _activeAlert;
  bool _initialized = false;
  bool _listening = false;
  bool _starting = false;
  String? _monitorError;
  int _idCounter = 0;

  AppSettings get settings => _settings;
  List<AlertRecord> get history => List.unmodifiable(_history);
  AlertRecord? get latestAlert => _latestAlert;
  AlertRecord? get activeAlert => _activeAlert;
  bool get initialized => _initialized;
  bool get listening => _listening;
  bool get starting => _starting;
  String? get monitorError => _monitorError;
  bool get liveSupported => _classifier.isSupported;
  SmsService get smsService => _sms;

  Future<void> initialize() async {
    if (_initialized) return;
    _settings = await _storage.loadSettings();
    _history = await _storage.loadHistory();
    if (_history.length > historyLimit) {
      _history = _history.sublist(0, historyLimit);
    }
    _latestAlert = _history.isNotEmpty ? _history.first : null;
    _monitor.engine = DetectionEngine.fromSensitivity(_settings.sensitivity);
    _initialized = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    final sensitivityChanged = next.sensitivity != _settings.sensitivity;
    final vibrationTurnedOff =
        _settings.vibrationEnabled && !next.vibrationEnabled;
    _settings = next;
    if (sensitivityChanged) {
      _monitor.engine = DetectionEngine.fromSensitivity(next.sensitivity);
    }
    if (vibrationTurnedOff) {
      unawaited(_feedback.stop());
    }
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> toggleListening() async {
    if (_starting) return;
    if (_listening) {
      _starting = true;
      notifyListeners();
      try {
        await _monitor.stop();
      } finally {
        _listening = false;
        _starting = false;
        notifyListeners();
      }
      return;
    }

    _starting = true;
    _monitorError = null;
    notifyListeners();
    try {
      await _monitor.start();
      _listening = true;
    } on AudioMonitorException catch (error) {
      _listening = false;
      _monitorError = error.message;
    } catch (error) {
      _listening = false;
      _monitorError = 'Could not start listening: $error';
    } finally {
      _starting = false;
      notifyListeners();
    }
  }

  /// Clearly labelled simulation used by Test Mode. Never treated as a real
  /// microphone detection.
  Future<void> simulateAlert(SoundType sound) async {
    _recordAlert(
      sound: sound,
      confidence: 1.0,
      source: AlertSource.test,
    );
  }

  Future<void> dismissAlert() async {
    if (_activeAlert == null) return;
    _activeAlert = null;
    notifyListeners();
    await _feedback.stop();
  }

  Future<void> deleteAlert(String id) async {
    _history = _history.where((record) => record.id != id).toList();
    if (_latestAlert?.id == id) {
      _latestAlert = _history.isNotEmpty ? _history.first : null;
    }
    if (_activeAlert?.id == id) {
      _activeAlert = null;
      unawaited(_feedback.stop());
    }
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history = <AlertRecord>[];
    _latestAlert = null;
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  /// Opens the SMS app with the pre-filled SOS message. Returns false when
  /// no valid contact is saved or no SMS app could be opened.
  Future<bool> sendSos() async {
    final current = _settings;
    if (!current.hasContact) return false;
    return _sms.openSms(
      phone: current.contactPhone,
      message: current.effectiveSosMessage,
    );
  }

  /// Test-only hook that exercises the same live-alert path as the audio
  /// monitor without needing microphone hardware.
  @visibleForTesting
  void debugRecordLiveDetection(SoundType sound, double confidence) {
    _recordAlert(
      sound: sound,
      confidence: confidence,
      source: AlertSource.live,
    );
  }

  void _onDetection(DetectionResult result) {
    _recordAlert(
      sound: result.sound,
      confidence: result.confidence,
      source: AlertSource.live,
    );
  }

  void _onLevel(double level) {
    soundLevel.value = level.clamp(0.0, 1.0).toDouble();
  }

  void _onMonitorError(String message) {
    _listening = false;
    _monitorError = message;
    soundLevel.value = 0;
    notifyListeners();
  }

  void _recordAlert({
    required SoundType sound,
    required double confidence,
    required AlertSource source,
  }) {
    final now = DateTime.now();
    final record = AlertRecord(
      id: '${now.microsecondsSinceEpoch}_${_idCounter++}',
      sound: sound,
      timestamp: now,
      confidence: confidence,
      source: source,
    );
    _history = <AlertRecord>[record, ..._history];
    if (_history.length > historyLimit) {
      _history = _history.sublist(0, historyLimit);
    }
    _latestAlert = record;
    _activeAlert = _settings.visualAlertsEnabled ? record : null;
    notifyListeners();
    unawaited(_storage.saveHistory(_history));
    unawaited(_feedback.start(settings: _settings, sound: sound));
  }

  @override
  void dispose() {
    unawaited(_monitor.dispose());
    unawaited(_feedback.stop());
    _classifier.dispose();
    soundLevel.dispose();
    super.dispose();
  }
}
