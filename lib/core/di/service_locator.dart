import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/ai_detection_service.dart';
import '../../data/services/image_picker_service.dart';
import '../../data/repositories/detection_repository_impl.dart';
import '../../data/providers/detection_provider.dart';
import '../../domain/repositories/detection_repository.dart';
import '../../domain/usecases/detect_disease_usecase.dart';
import '../../domain/usecases/get_history_usecase.dart';

/// Service locator sederhana — inisialisasi semua dependensi.
/// Dipanggil sekali saat aplikasi mulai di [main.dart].
class ServiceLocator {
  ServiceLocator._();

  static DetectionProvider? _detectionProvider;
  static ImagePickerService? _imagePickerService;

  /// Inisialisasi semua dependensi.
  static Future<void> initialize() async {
    // ── External dependencies ──
    final prefs = await SharedPreferences.getInstance();

    // ── Services ──
    final aiService = AIDetectionService();
    _imagePickerService = ImagePickerService();

    // ── Repository ──
    final DetectionRepository repository = DetectionRepositoryImpl(
      aiService: aiService,
      prefs: prefs,
    );

    // ── Use Cases ──
    final detectUseCase = DetectDiseaseUseCase(repository);
    final saveHistoryUseCase = SaveHistoryUseCase(repository);
    final getHistoryUseCase = GetHistoryUseCase(repository);
    final deleteHistoryUseCase = DeleteHistoryUseCase(repository);
    final clearHistoryUseCase = ClearHistoryUseCase(repository);

    // ── Provider ──
    _detectionProvider = DetectionProvider(
      detectUseCase: detectUseCase,
      saveHistoryUseCase: saveHistoryUseCase,
      getHistoryUseCase: getHistoryUseCase,
      deleteHistoryUseCase: deleteHistoryUseCase,
      clearHistoryUseCase: clearHistoryUseCase,
    );
  }

  static DetectionProvider get detectionProvider {
    assert(
      _detectionProvider != null,
      'ServiceLocator belum diinisialisasi. Panggil ServiceLocator.initialize() terlebih dahulu.',
    );
    return _detectionProvider!;
  }

  static ImagePickerService get imagePickerService {
    assert(
      _imagePickerService != null,
      'ServiceLocator belum diinisialisasi.',
    );
    return _imagePickerService!;
  }
}
