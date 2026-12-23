import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/detection_result.dart';
import '../../domain/entities/detection_history.dart';
import '../../domain/entities/bounding_box.dart';
import '../../domain/entities/disease_info.dart';
import '../../domain/repositories/detection_repository.dart';
import '../../core/constants/disease_data.dart';
import '../services/ai_detection_service.dart';

class DetectionRepositoryImpl implements DetectionRepository {
  final AIDetectionService _aiService;
  final SharedPreferences _prefs;

  static const String _historyKey = 'detection_history';

  const DetectionRepositoryImpl({
    required AIDetectionService aiService,
    required SharedPreferences prefs,
  })  : _aiService = aiService,
        _prefs = prefs;

  @override
  Future<DetectionResult> detectDisease(XFile imageFile) async {
    return _aiService.detect(imageFile);
  }

  @override
  Future<void> saveDetectionHistory(DetectionHistory history) async {
    final existing = await getDetectionHistory();
    existing.insert(0, history);
    final limited = existing.take(50).toList();
    final jsonList = limited.map(_historyToJson).toList();
    await _prefs.setString(_historyKey, jsonEncode(jsonList));
  }

  @override
  Future<List<DetectionHistory>> getDetectionHistory() async {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final jsonList = jsonDecode(raw) as List<dynamic>;
      return jsonList
          .map((e) => _historyFromJson(e as Map<String, dynamic>))
          .whereType<DetectionHistory>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> deleteDetectionHistory(String id) async {
    final existing = await getDetectionHistory();
    final updated = existing.where((h) => h.id != id).toList();
    await _prefs.setString(
        _historyKey, jsonEncode(updated.map(_historyToJson).toList()));
  }

  @override
  Future<void> clearAllHistory() async {
    await _prefs.remove(_historyKey);
  }

  // ===========================================================================
  // SERIALISASI
  // ===========================================================================

  Map<String, dynamic> _historyToJson(DetectionHistory h) => {
        'id': h.id,
        'savedAt': h.savedAt.toIso8601String(),
        'notes': h.notes,
        'result': _resultToJson(h.result),
      };

  Map<String, dynamic> _resultToJson(DetectionResult r) => {
        'status': r.status.name,
        'imagePath': r.imagePath,
        'detectedAnimalType': r.detectedAnimalType.name,
        'detectedAt': r.detectedAt.toIso8601String(),
        'errorMessage': r.errorMessage,
        'items': r.items.map(_itemToJson).toList(),
        // imageBytes tidak disimpan ke storage (terlalu besar)
      };

  Map<String, dynamic> _itemToJson(DetectionItem item) => {
        'label': item.label,
        'confidence': item.confidence,
        'bbox': item.boundingBox?.toJson(),
      };

  DetectionHistory? _historyFromJson(Map<String, dynamic> json) {
    try {
      final resultJson = json['result'] as Map<String, dynamic>;
      final result = _resultFromJson(resultJson);
      return DetectionHistory(
        id: json['id'] as String,
        result: result,
        savedAt: DateTime.parse(json['savedAt'] as String),
        notes: json['notes'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  DetectionResult _resultFromJson(Map<String, dynamic> json) {
    final status = DetectionStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => DetectionStatus.error,
    );
    final animalType = AnimalType.values.firstWhere(
      (a) => a.name == json['detectedAnimalType'],
      orElse: () => AnimalType.unknown,
    );
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems.map((e) {
      final itemJson = e as Map<String, dynamic>;
      final label = itemJson['label'] as String;
      BoundingBox? box;
      if (itemJson['bbox'] != null) {
        box = BoundingBox.fromJson(itemJson['bbox'] as Map<String, dynamic>);
      }
      return DetectionItem(
        label: label,
        confidence: (itemJson['confidence'] as num).toDouble(),
        diseaseInfo: DiseaseData.getByLabel(label),
        boundingBox: box,
      );
    }).toList();

    return DetectionResult(
      status: status,
      items: items,
      detectedAnimalType: animalType,
      detectedAt: DateTime.parse(json['detectedAt'] as String),
      imagePath: json['imagePath'] as String,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}
