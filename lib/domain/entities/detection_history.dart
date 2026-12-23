import 'detection_result.dart';

/// Model untuk satu entri riwayat deteksi yang disimpan ke storage lokal.
class DetectionHistory {
  final String id;
  final DetectionResult result;
  final DateTime savedAt;
  final String? notes;

  const DetectionHistory({
    required this.id,
    required this.result,
    required this.savedAt,
    this.notes,
  });

  factory DetectionHistory.fromResult(DetectionResult result) {
    return DetectionHistory(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      result: result,
      savedAt: DateTime.now(),
    );
  }

  @override
  String toString() =>
      'DetectionHistory(id: $id, status: ${result.status}, savedAt: $savedAt)';
}
