import 'sound_category.dart';
import 'sound_detection.dart';

/// A detection stored in the local alert history.
class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.timestamp,
    required this.confidence,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final DateTime timestamp;
  final double confidence;

  factory AlertEvent.fromDetection(SoundDetection detection) {
    return AlertEvent(
      id: detection.timestamp.microsecondsSinceEpoch.toString(),
      categoryId: detection.category.id,
      categoryName: detection.category.name,
      timestamp: detection.timestamp,
      confidence: detection.confidence,
    );
  }

  SoundCategory? get category => SoundCategory.byId(categoryId);

  int get confidencePercent => (confidence.clamp(0.0, 1.0) * 100).round();

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'timestamp': timestamp.toIso8601String(),
    'confidence': confidence,
  };

  factory AlertEvent.fromJson(Map<String, dynamic> json) {
    return AlertEvent(
      id: json['id'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      categoryName: json['categoryName'] as String? ?? 'Unknown sound',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
    );
  }
}
