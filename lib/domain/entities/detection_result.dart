import 'disease_info.dart';
import 'bounding_box.dart';

enum DetectionStatus {
  detected,
  invalidImage,
  healthy,
  error,
}

/// Satu item hasil deteksi dari model AI.
class DetectionItem {
  final String label;
  final double confidence;
  final DiseaseInfo? diseaseInfo;
  final BoundingBox? boundingBox;

  const DetectionItem({
    required this.label,
    required this.confidence,
    this.diseaseInfo,
    this.boundingBox,
  });

  double get confidencePercent => confidence * 100;
  bool get isConfident => confidence >= DetectionResult.confidenceThreshold;
  String get displayName => diseaseInfo?.nameId ?? label;

  @override
  String toString() =>
      'DetectionItem(label: $label, confidence: ${(confidence * 100).toStringAsFixed(1)}%)';
}

/// Hasil lengkap satu sesi deteksi.
/// Menyimpan [imagePath] sebagai String (path atau blob URL di web).
/// Juga menyimpan [imageBytes] opsional untuk rendering di web.
class DetectionResult {
  static const double confidenceThreshold = 0.50;
  static const double objectValidationThreshold = 0.40;

  final DetectionStatus status;
  final List<DetectionItem> items;
  final AnimalType detectedAnimalType;
  final DateTime detectedAt;
  final String? errorMessage;

  /// Path gambar — filesystem path di mobile, blob URL di web.
  final String imagePath;

  /// Bytes gambar opsional — diisi untuk menampilkan gambar tanpa dart:io File.
  /// Di web, bytes didapat dari XFile.readAsBytes().
  final List<int>? imageBytes;

  /// Alasan penolakan dari backend (diisi jika status = invalidImage).
  /// Contoh: "Gambar tampak mengandung manusia"
  final String? rejectionReason;

  const DetectionResult({
    required this.status,
    required this.items,
    required this.detectedAnimalType,
    required this.detectedAt,
    required this.imagePath,
    this.errorMessage,
    this.imageBytes,
    this.rejectionReason,
  });

  factory DetectionResult.invalidImage({
    required String imagePath,
    List<int>? imageBytes,
    String? rejectionReason,
  }) {
    return DetectionResult(
      status: DetectionStatus.invalidImage,
      items: [],
      detectedAnimalType: AnimalType.unknown,
      detectedAt: DateTime.now(),
      imagePath: imagePath,
      imageBytes: imageBytes,
      rejectionReason: rejectionReason,
    );
  }

  factory DetectionResult.error({
    required String imagePath,
    required String message,
    List<int>? imageBytes,
  }) {
    return DetectionResult(
      status: DetectionStatus.error,
      items: [],
      detectedAnimalType: AnimalType.unknown,
      detectedAt: DateTime.now(),
      imagePath: imagePath,
      errorMessage: message,
      imageBytes: imageBytes,
    );
  }

  factory DetectionResult.healthy({
    required String imagePath,
    required AnimalType animalType,
    List<int>? imageBytes,
  }) {
    return DetectionResult(
      status: DetectionStatus.healthy,
      items: [],
      detectedAnimalType: animalType,
      detectedAt: DateTime.now(),
      imagePath: imagePath,
      imageBytes: imageBytes,
    );
  }

  bool get isValid =>
      status != DetectionStatus.error && status != DetectionStatus.invalidImage;

  DetectionItem? get primaryDetection => items.isNotEmpty ? items.first : null;

  List<DetectionItem> get confidentItems =>
      items.where((item) => item.isConfident).toList();

  @override
  String toString() =>
      'DetectionResult(status: $status, items: ${items.length}, '
      'animal: ${detectedAnimalType.displayName})';
}
