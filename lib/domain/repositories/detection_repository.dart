import 'package:image_picker/image_picker.dart';
import '../entities/detection_result.dart';
import '../entities/detection_history.dart';

/// Kontrak repository untuk operasi deteksi penyakit.
/// Menggunakan [XFile] agar kompatibel di semua platform.
abstract class DetectionRepository {
  Future<DetectionResult> detectDisease(XFile imageFile);
  Future<void> saveDetectionHistory(DetectionHistory history);
  Future<List<DetectionHistory>> getDetectionHistory();
  Future<void> deleteDetectionHistory(String id);
  Future<void> clearAllHistory();
}
