import 'sound_type.dart';

/// Where an alert came from. Test simulations are always labelled and never
/// presented as real microphone detections.
enum AlertSource { live, test }

/// A single entry in the local alert history.
class AlertRecord {
  const AlertRecord({
    required this.id,
    required this.sound,
    required this.timestamp,
    required this.confidence,
    required this.source,
  });

  final String id;
  final SoundType sound;
  final DateTime timestamp;
  final double confidence;
  final AlertSource source;

  bool get isTest => source == AlertSource.test;

  String get sourceLabel =>
      source == AlertSource.live ? 'Live detection' : 'Test simulation';

  Map<String, dynamic> toJson() => {
        'id': id,
        'soundId': sound.id,
        'timestamp': timestamp.toIso8601String(),
        'confidence': confidence,
        'source': source.name,
      };

  factory AlertRecord.fromJson(Map<String, dynamic> json) {
    final sourceName = json['source'] as String?;
    final source = AlertSource.values.firstWhere(
      (value) => value.name == sourceName,
      orElse: () => AlertSource.live,
    );
    final rawConfidence = json['confidence'];
    final confidence = rawConfidence is num
        ? rawConfidence.toDouble().clamp(0.0, 1.0)
        : 0.0;
    return AlertRecord(
      id: (json['id'] as String?) ?? '',
      sound: SoundType.fromId(json['soundId'] as String?),
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      confidence: confidence.toDouble(),
      source: source,
    );
  }
}
