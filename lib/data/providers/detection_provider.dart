import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/detection_result.dart';
import '../../domain/entities/detection_history.dart';
import '../../domain/usecases/detect_disease_usecase.dart';
import '../../domain/usecases/get_history_usecase.dart';

/// State status untuk proses deteksi.
enum DetectionState {
  idle, // Belum ada aksi
  loading, // Sedang memproses
  success, // Berhasil mendapat hasil
  error, // Terjadi error
}

/// Provider pusat (ChangeNotifier) — jembatan antara UI dan use case.
/// Menggunakan [XFile] agar kompatibel di Android, iOS, web, dan desktop.
class DetectionProvider extends ChangeNotifier {
  final DetectDiseaseUseCase _detectUseCase;
  final SaveHistoryUseCase _saveHistoryUseCase;
  final GetHistoryUseCase _getHistoryUseCase;
  final DeleteHistoryUseCase _deleteHistoryUseCase;
  final ClearHistoryUseCase _clearHistoryUseCase;

  DetectionProvider({
    required DetectDiseaseUseCase detectUseCase,
    required SaveHistoryUseCase saveHistoryUseCase,
    required GetHistoryUseCase getHistoryUseCase,
    required DeleteHistoryUseCase deleteHistoryUseCase,
    required ClearHistoryUseCase clearHistoryUseCase,
  })  : _detectUseCase = detectUseCase,
        _saveHistoryUseCase = saveHistoryUseCase,
        _getHistoryUseCase = getHistoryUseCase,
        _deleteHistoryUseCase = deleteHistoryUseCase,
        _clearHistoryUseCase = clearHistoryUseCase;

  // ── State ──────────────────────────────────────────────────────────────────
  DetectionState _state = DetectionState.idle;
  DetectionResult? _currentResult;
  XFile? _selectedImage;

  /// Bytes gambar yang sedang dipilih — digunakan untuk render Image.memory
  /// secara cross-platform (tidak bergantung pada dart:io File).
  List<int>? _selectedImageBytes;

  String? _errorMessage;
  List<DetectionHistory> _history = [];
  bool _historyLoaded = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  DetectionState get state => _state;
  DetectionResult? get currentResult => _currentResult;
  XFile? get selectedImage => _selectedImage;
  List<int>? get selectedImageBytes => _selectedImageBytes;
  String? get errorMessage => _errorMessage;
  List<DetectionHistory> get history => List.unmodifiable(_history);
  bool get isLoading => _state == DetectionState.loading;
  bool get hasResult => _currentResult != null;

  // ===========================================================================
  // IMAGE SELECTION
  // ===========================================================================

  /// Menyimpan gambar yang dipilih beserta bytes-nya untuk display.
  Future<void> setSelectedImage(XFile image) async {
    _selectedImage = image;
    _currentResult = null;
    _errorMessage = null;
    _state = DetectionState.idle;
    // Baca bytes sekarang agar tersedia untuk Image.memory di semua platform
    try {
      _selectedImageBytes = await image.readAsBytes();
    } catch (_) {
      _selectedImageBytes = null;
    }
    notifyListeners();
  }

  void clearSelectedImage() {
    _selectedImage = null;
    _selectedImageBytes = null;
    _currentResult = null;
    _errorMessage = null;
    _state = DetectionState.idle;
    notifyListeners();
  }

  // ===========================================================================
  // DETEKSI
  // ===========================================================================

  /// Menjalankan deteksi AI pada [imageFile].
  Future<void> detect(XFile imageFile) async {
    _state = DetectionState.loading;
    _errorMessage = null;
    _currentResult = null;
    notifyListeners();

    try {
      final result = await _detectUseCase(imageFile);

      // Sisipkan imageBytes ke result agar layar hasil bisa render gambar
      final resultWithBytes = DetectionResult(
        status: result.status,
        items: result.items,
        detectedAnimalType: result.detectedAnimalType,
        detectedAt: result.detectedAt,
        imagePath: result.imagePath,
        errorMessage: result.errorMessage,
        imageBytes: _selectedImageBytes,
      );

      _currentResult = resultWithBytes;
      _state = DetectionState.success;

      // Auto-save history jika valid
      if (resultWithBytes.isValid) {
        await _saveHistoryUseCase(DetectionHistory.fromResult(resultWithBytes));
        if (_historyLoaded) await loadHistory();
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat deteksi: ${e.toString()}';
      _state = DetectionState.error;
    } finally {
      notifyListeners();
    }
  }

  // ===========================================================================
  // HISTORY
  // ===========================================================================

  Future<void> loadHistory() async {
    try {
      _history = await _getHistoryUseCase();
      _historyLoaded = true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteHistory(String id) async {
    await _deleteHistoryUseCase(id);
    _history.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  Future<void> clearAllHistory() async {
    await _clearHistoryUseCase();
    _history = [];
    notifyListeners();
  }

  // ===========================================================================
  // RESET
  // ===========================================================================

  void reset() {
    _state = DetectionState.idle;
    _currentResult = null;
    _selectedImage = null;
    _selectedImageBytes = null;
    _errorMessage = null;
    notifyListeners();
  }
}
