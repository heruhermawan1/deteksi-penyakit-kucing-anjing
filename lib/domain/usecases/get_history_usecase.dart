import '../entities/detection_history.dart';
import '../repositories/detection_repository.dart';

/// Use case untuk mengambil riwayat deteksi.
class GetHistoryUseCase {
  final DetectionRepository _repository;
  const GetHistoryUseCase(this._repository);

  Future<List<DetectionHistory>> call() => _repository.getDetectionHistory();
}

/// Use case untuk menyimpan satu entri riwayat.
class SaveHistoryUseCase {
  final DetectionRepository _repository;
  const SaveHistoryUseCase(this._repository);

  Future<void> call(DetectionHistory history) =>
      _repository.saveDetectionHistory(history);
}

/// Use case untuk menghapus satu entri riwayat.
class DeleteHistoryUseCase {
  final DetectionRepository _repository;
  const DeleteHistoryUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteDetectionHistory(id);
}

/// Use case untuk menghapus semua riwayat.
class ClearHistoryUseCase {
  final DetectionRepository _repository;
  const ClearHistoryUseCase(this._repository);

  Future<void> call() => _repository.clearAllHistory();
}
