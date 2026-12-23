import 'package:image_picker/image_picker.dart';
import '../entities/detection_result.dart';
import '../repositories/detection_repository.dart';

/// Use case untuk menjalankan deteksi penyakit pada gambar.
class DetectDiseaseUseCase {
  final DetectionRepository _repository;
  const DetectDiseaseUseCase(this._repository);

  Future<DetectionResult> call(XFile imageFile) async {
    // Validasi: file harus dapat dibaca
    try {
      final bytes = await imageFile.readAsBytes();
      if (bytes.isEmpty) {
        return DetectionResult.error(
          imagePath: imageFile.path,
          message: 'File gambar kosong atau tidak dapat dibaca.',
        );
      }
      // Batasi ukuran: 10 MB
      if (bytes.length > 10 * 1024 * 1024) {
        return DetectionResult.error(
          imagePath: imageFile.path,
          message: 'Ukuran gambar terlalu besar. Maksimal 10 MB.',
        );
      }
    } catch (e) {
      return DetectionResult.error(
        imagePath: imageFile.path,
        message: 'Tidak dapat membaca file gambar: ${e.toString()}',
      );
    }

    return _repository.detectDisease(imageFile);
  }
}
