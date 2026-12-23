import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Jenis hewan yang didukung aplikasi.
enum AnimalType {
  cat,
  dog,
  unknown;

  String get displayName {
    switch (this) {
      case AnimalType.cat:
        return 'Kucing';
      case AnimalType.dog:
        return 'Anjing';
      case AnimalType.unknown:
        return 'Tidak Diketahui';
    }
  }

  String get emoji {
    switch (this) {
      case AnimalType.cat:
        return '🐱';
      case AnimalType.dog:
        return '🐶';
      case AnimalType.unknown:
        return '❓';
    }
  }
}

/// Tingkat keparahan penyakit — mempengaruhi warna badge di UI.
enum DiseaseSeverity {
  mild,
  moderate,
  severe;

  String get displayName {
    switch (this) {
      case DiseaseSeverity.mild:
        return 'Ringan';
      case DiseaseSeverity.moderate:
        return 'Sedang';
      case DiseaseSeverity.severe:
        return 'Berat';
    }
  }

  Color get color {
    switch (this) {
      case DiseaseSeverity.mild:
        return AppColors.success;
      case DiseaseSeverity.moderate:
        return AppColors.warning;
      case DiseaseSeverity.severe:
        return AppColors.error;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case DiseaseSeverity.mild:
        return AppColors.successLight;
      case DiseaseSeverity.moderate:
        return AppColors.warningLight;
      case DiseaseSeverity.severe:
        return AppColors.errorLight;
    }
  }

  IconData get icon {
    switch (this) {
      case DiseaseSeverity.mild:
        return Icons.check_circle_outline_rounded;
      case DiseaseSeverity.moderate:
        return Icons.warning_amber_rounded;
      case DiseaseSeverity.severe:
        return Icons.dangerous_rounded;
    }
  }
}

/// Entitas domain untuk informasi lengkap satu penyakit.
/// Immutable — hanya dibaca, tidak diubah setelah dibuat.
class DiseaseInfo {
  final String id;
  final String name;          // Nama Inggris (sesuai label model)
  final String nameId;        // Nama Indonesia untuk ditampilkan di UI
  final AnimalType animalType;
  final DiseaseSeverity severity;
  final String description;
  final List<String> symptoms;
  final List<String> treatments;
  final String firstAid;      // Penanganan pertama sebelum ke dokter

  const DiseaseInfo({
    required this.id,
    required this.name,
    required this.nameId,
    required this.animalType,
    required this.severity,
    required this.description,
    required this.symptoms,
    required this.treatments,
    required this.firstAid,
  });

  @override
  String toString() => 'DiseaseInfo(id: $id, name: $name, animal: ${animalType.displayName})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is DiseaseInfo && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
