import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Keeps the Android process alive (with a persistent notification) while
/// SafeAlert Deaf is listening. Audio capture and inference run in the app's
/// main isolate; this service prevents the OS from suspending or killing it.
class BackgroundMonitor {
  bool _initialized = false;

  static const String _channelId = 'safealert_monitoring';
  static const String _channelName = 'SafeAlert monitoring';
  static const String _channelDescription =
      'Shown while SafeAlert Deaf listens for urgent sounds.';

  Future<void> initialize() async {
    if (_initialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: _channelId,
        channelName: _channelName,
        channelDescription: _channelDescription,
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
        allowAutoRestart: false,
        stopWithTask: true,
      ),
    );
    _initialized = true;
  }

  Future<bool> hasNotificationPermission() async {
    final permission =
        await FlutterForegroundTask.checkNotificationPermission();
    return permission == NotificationPermission.granted;
  }

  Future<void> requestNotificationPermission() async {
    if (!await hasNotificationPermission()) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
  }

  Future<bool> isRunning() => FlutterForegroundTask.isRunningService;

  /// Starts the microphone foreground service. Returns true on success.
  Future<bool> start() async {
    await initialize();
    await requestNotificationPermission();
    if (await isRunning()) return true;

    final result = await FlutterForegroundTask.startService(
      serviceId: 4101,
      serviceTypes: <ForegroundServiceTypes>[
        ForegroundServiceTypes.microphone,
      ],
      notificationTitle: 'SafeAlert Deaf is monitoring',
      notificationText: 'Listening for alarms, sirens, doorbells and baby cries',
      callback: monitoringServiceCallback,
    );
    if (result is ServiceRequestFailure) {
      return false;
    }
    return isRunning();
  }

  Future<void> stop() async {
    if (await isRunning()) {
      await FlutterForegroundTask.stopService();
    }
  }

  Future<bool> canIgnoreBatteryOptimizations() async {
    try {
      return await FlutterForegroundTask.isIgnoringBatteryOptimizations;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    try {
      await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    } catch (_) {
      // Some devices do not expose this settings screen.
    }
  }

  Future<void> dispose() async {
    await stop();
  }
}

/// Entry point for the foreground service isolate.
@pragma('vm:entry-point')
void monitoringServiceCallback() {
  FlutterForegroundTask.setTaskHandler(_MonitoringTaskHandler());
}

class _MonitoringTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp('/');
  }
}
