import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/detection_result.dart';
import '../../domain/entities/bounding_box.dart';
import '../../domain/entities/disease_info.dart';
import '../../core/constants/disease_data.dart';

// =============================================================================
// KONFIGURASI AI SERVICE
// =============================================================================

class AIConfig {
  AIConfig._();

  // URL backend Flask yang sedang berjalan:
  // - Dari Chrome/Windows browser → gunakan http://localhost:5000
  // - Dari Android emulator       → gunakan http://10.0.2.2:5000
  // - Dari HP fisik / device lain → gunakan http://192.168.1.10:5000
  static const String baseUrl = 'http://localhost:5000';
  static const String detectEndpoint = '/api/detect';
  static const String healthEndpoint = '/api/health';
  static const int connectTimeoutSec = 30;
  static const int receiveTimeoutSec = 60;

  // Set true  → simulasi lokal (tidak perlu backend)
  // Set false → HTTP API ke Flask backend (AKTIF SEKARANG)
  static const bool useLocalModel = false; // ← BACKEND AKTIF
  static const String tfliteModelPath = 'assets/models/petmed_model.tflite';
  static const String tfliteLabelsPath = 'assets/models/labels.txt';
  static const int tfliteInputSize = 640;

  static const double confidenceThreshold = 0.50;
  static const double objectValidationThreshold = 0.40;
}

// =============================================================================
// RESPONSE MODEL
// =============================================================================

class ApiDetectionItem {
  final String label;
  final double confidence;
  final BoundingBox? box;

  const ApiDetectionItem({
    required this.label,
    required this.confidence,
    this.box,
  });

  factory ApiDetectionItem.fromJson(Map<String, dynamic> json) {
    BoundingBox? box;
    if (json.containsKey('bbox') && json['bbox'] != null) {
      box = BoundingBox.fromJson(json['bbox'] as Map<String, dynamic>);
    }
    return ApiDetectionItem(
      label: (json['label'] as String?) ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      box: box,
    );
  }
}

class ApiResponse {
  final bool success;
  final bool isValidAnimal;
  final String animalType;
  final List<ApiDetectionItem> detections;
  final String message;

  /// Alasan penolakan dari backend (diisi jika is_valid_animal = false)
  final String? rejectionReason;

  const ApiResponse({
    required this.success,
    required this.isValidAnimal,
    required this.animalType,
    required this.detections,
    required this.message,
    this.rejectionReason,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    final rawDetections = json['detections'] as List<dynamic>? ?? [];
    final detections = rawDetections
        .map((e) => ApiDetectionItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return ApiResponse(
      success: (json['success'] as bool?) ?? false,
      isValidAnimal: (json['is_valid_animal'] as bool?) ?? false,
      animalType: (json['animal_type'] as String?) ?? 'unknown',
      detections: detections,
      message: (json['message'] as String?) ?? '',
      rejectionReason: (json['message'] as String?) == 'OK'
          ? null
          : (json['message'] as String?),
    );
  }
}

// =============================================================================
// AI DETECTION SERVICE
// =============================================================================

/// Service utama inferensi AI.
/// Menggunakan [XFile] (cross_file) agar kompatibel dengan web & desktop.
class AIDetectionService {
  late final Dio _dio;

  AIDetectionService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AIConfig.baseUrl,
        connectTimeout: Duration(seconds: AIConfig.connectTimeoutSec),
        receiveTimeout: Duration(seconds: AIConfig.receiveTimeoutSec),
        headers: {'Accept': 'application/json'},
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: true,
          error: true,
          logPrint: (obj) => _log(obj.toString()),
        ),
      );
    }
  }

  void _log(String msg) {
    // ignore: avoid_print
    if (kDebugMode) print('[AIDetectionService] $msg');
  }

  // ===========================================================================
  // PUBLIC
  // ===========================================================================

  /// Mendeteksi penyakit dari [xFile].
  /// Menggunakan [XFile] — kompatibel di Android, iOS, web, dan desktop.
  Future<DetectionResult> detect(XFile xFile) async {
    if (AIConfig.useLocalModel) {
      return _detectWithTFLite(xFile);
    } else {
      return _detectWithHttpApi(xFile);
    }
  }

  // ===========================================================================
  // MODE 1: HTTP API
  // ===========================================================================

  Future<DetectionResult> _detectWithHttpApi(XFile xFile) async {
    try {
      // Baca bytes — cara ini bekerja di semua platform (Android, iOS, web, desktop)
      final Uint8List bytes = await xFile.readAsBytes();
      final String filename = xFile.name.isNotEmpty ? xFile.name : 'image.jpg';

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: filename,
        ),
      });

      final response = await _dio.post(
        AIConfig.detectEndpoint,
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return _parseApiResponse(
          data: response.data,
          imagePath: xFile.path,
        );
      } else {
        return DetectionResult.error(
          imagePath: xFile.path,
          message: 'Server mengembalikan status ${response.statusCode}.',
        );
      }
    } on DioException catch (e) {
      return _handleDioError(e, xFile.path);
    } catch (e) {
      return DetectionResult.error(
        imagePath: xFile.path,
        message: 'Terjadi kesalahan: ${e.toString()}',
      );
    }
  }

  DetectionResult _parseApiResponse({
    required dynamic data,
    required String imagePath,
  }) {
    final Map<String, dynamic> jsonData = data is String
        ? jsonDecode(data) as Map<String, dynamic>
        : data as Map<String, dynamic>;

    final apiResponse = ApiResponse.fromJson(jsonData);

    if (!apiResponse.isValidAnimal) {
      return DetectionResult.invalidImage(
        imagePath: imagePath,
        rejectionReason: apiResponse.rejectionReason,
      );
    }

    final animalType = _parseAnimalType(apiResponse.animalType);

    if (apiResponse.detections.isEmpty) {
      return DetectionResult.healthy(
        imagePath: imagePath,
        animalType: animalType,
      );
    }

    final validDetections = apiResponse.detections
        .where((d) => d.confidence >= AIConfig.confidenceThreshold)
        .toList()
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    if (validDetections.isEmpty) {
      return DetectionResult.healthy(
        imagePath: imagePath,
        animalType: animalType,
      );
    }

    final detectionItems = validDetections.map((d) {
      final diseaseInfo = DiseaseData.getByLabel(d.label);
      return DetectionItem(
        label: d.label,
        confidence: d.confidence,
        diseaseInfo: diseaseInfo,
        boundingBox: d.box,
      );
    }).toList();

    return DetectionResult(
      status: DetectionStatus.detected,
      items: detectionItems,
      detectedAnimalType: animalType,
      detectedAt: DateTime.now(),
      imagePath: imagePath,
    );
  }

  // ===========================================================================
  // MODE 2: TFLite Lokal (PLACEHOLDER)
  // ===========================================================================

  /// Mode simulasi — mengembalikan hasil deteksi demo tanpa koneksi ke server.
  /// Berganti-ganti antara kucing dan anjing dengan berbagai penyakit
  /// sehingga semua flow UI bisa ditest.
  Future<DetectionResult> _detectWithTFLite(XFile xFile) async {
    // Simulasi waktu proses model (1.5 detik)
    await Future.delayed(const Duration(milliseconds: 1500));

    // Baca bytes gambar agar bisa ditampilkan di result screen
    List<int>? imageBytes;
    try {
      imageBytes = await xFile.readAsBytes();
    } catch (_) {}

    // Rotasi demo hasil agar bisa test berbagai skenario
    final demos = [
      // Kucing — Scabies (terdeteksi)
      DetectionResult(
        status: DetectionStatus.detected,
        items: [
          DetectionItem(
            label: 'scabies in cat',
            confidence: 0.91,
            diseaseInfo: DiseaseData.getByLabel('scabies in cat'),
            boundingBox:
                const BoundingBox(x1: 0.10, y1: 0.15, x2: 0.80, y2: 0.88),
          ),
          DetectionItem(
            label: 'ringworm in cat',
            confidence: 0.63,
            diseaseInfo: DiseaseData.getByLabel('ringworm in cat'),
            boundingBox:
                const BoundingBox(x1: 0.30, y1: 0.40, x2: 0.70, y2: 0.75),
          ),
        ],
        detectedAnimalType: AnimalType.cat,
        detectedAt: DateTime.now(),
        imagePath: xFile.path,
        imageBytes: imageBytes,
      ),
      // Anjing — Mange (terdeteksi)
      DetectionResult(
        status: DetectionStatus.detected,
        items: [
          DetectionItem(
            label: 'mange in dog',
            confidence: 0.85,
            diseaseInfo: DiseaseData.getByLabel('mange in dog'),
            boundingBox:
                const BoundingBox(x1: 0.08, y1: 0.12, x2: 0.85, y2: 0.90),
          ),
        ],
        detectedAnimalType: AnimalType.dog,
        detectedAt: DateTime.now(),
        imagePath: xFile.path,
        imageBytes: imageBytes,
      ),
      // Anjing — Parvovirus BERAT (test warna merah)
      DetectionResult(
        status: DetectionStatus.detected,
        items: [
          DetectionItem(
            label: 'parvovirus in dog',
            confidence: 0.78,
            diseaseInfo: DiseaseData.getByLabel('parvovirus in dog'),
          ),
        ],
        detectedAnimalType: AnimalType.dog,
        detectedAt: DateTime.now(),
        imagePath: xFile.path,
        imageBytes: imageBytes,
      ),
      // Kucing — Sehat (test flow healthy)
      DetectionResult.healthy(
        imagePath: xFile.path,
        animalType: AnimalType.cat,
        imageBytes: imageBytes,
      ),
      // Gambar tidak valid (test warning dialog)
      DetectionResult.invalidImage(
        imagePath: xFile.path,
        imageBytes: imageBytes,
      ),
    ];

    // Ambil hasil berikutnya secara berurutan
    final result = demos[_demoIndex % demos.length];
    _demoIndex++;
    return result;
  }

  // Counter untuk rotasi demo
  int _demoIndex = 0;

  // ===========================================================================
  // HELPER
  // ===========================================================================

  AnimalType _parseAnimalType(String type) {
    switch (type.toLowerCase()) {
      case 'cat':
        return AnimalType.cat;
      case 'dog':
        return AnimalType.dog;
      default:
        return AnimalType.unknown;
    }
  }

  DetectionResult _handleDioError(DioException e, String imagePath) {
    String message;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Koneksi timeout. Periksa jaringan Anda dan coba lagi.';
        break;
      case DioExceptionType.connectionError:
        message = 'Tidak dapat terhubung ke server. Pastikan backend berjalan.';
        break;
      case DioExceptionType.badResponse:
        message =
            'Server error (${e.response?.statusCode}). Hubungi administrator.';
        break;
      default:
        message = 'Kesalahan jaringan: ${e.message}';
    }
    return DetectionResult.error(imagePath: imagePath, message: message);
  }

  Future<bool> checkServerHealth() async {
    try {
      final response = await _dio.get(
        AIConfig.healthEndpoint,
        options: Options(
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
