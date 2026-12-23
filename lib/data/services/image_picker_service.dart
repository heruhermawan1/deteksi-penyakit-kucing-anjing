import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Hasil operasi pick/capture gambar.
/// Menggunakan [XFile] (cross_file) agar kompatibel dengan web & desktop.
class ImagePickResult {
  final XFile? file;
  final String? errorMessage;
  final bool permissionDenied;

  const ImagePickResult({
    this.file,
    this.errorMessage,
    this.permissionDenied = false,
  });

  bool get isSuccess => file != null && errorMessage == null;
  bool get isCancelled =>
      file == null && errorMessage == null && !permissionDenied;
}

/// Service untuk mengambil gambar dari kamera atau galeri.
/// Kompatibel dengan Android, iOS, Web, dan Windows.
class ImagePickerService {
  final ImagePicker _picker = ImagePicker();

  static const int _imageQuality = 90;
  static const double _maxImageDimension = 1280.0;

  // ===========================================================================
  // KAMERA
  // ===========================================================================

  Future<ImagePickResult> pickFromCamera(BuildContext context) async {
    // Minta izin kamera hanya di Android/iOS
    if (!kIsWeb) {
      try {
        final status = await Permission.camera.request();
        if (!context.mounted) {
          return const ImagePickResult(permissionDenied: true);
        }
        if (status.isPermanentlyDenied) {
          _showPermissionDialog(
            context,
            title: 'Izin Kamera Diperlukan',
            message:
                'Izin kamera ditolak secara permanen. Aktifkan di Pengaturan > Aplikasi.',
          );
          return const ImagePickResult(permissionDenied: true);
        }
        if (status.isDenied) {
          return const ImagePickResult(
            permissionDenied: true,
            errorMessage: 'Izin kamera ditolak.',
          );
        }
      } catch (_) {
        // Platform tidak mendukung permission_handler — lanjutkan saja
      }
    }

    try {
      final XFile? xfile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: _imageQuality,
        maxWidth: _maxImageDimension,
        maxHeight: _maxImageDimension,
      );
      if (xfile == null) return const ImagePickResult();
      return ImagePickResult(file: xfile);
    } catch (e) {
      return ImagePickResult(
        errorMessage: 'Gagal mengakses kamera: ${e.toString()}',
      );
    }
  }

  // ===========================================================================
  // GALERI
  // ===========================================================================

  Future<ImagePickResult> pickFromGallery(BuildContext context) async {
    // Minta izin galeri hanya di Android/iOS
    if (!kIsWeb) {
      try {
        final status = await Permission.photos.request();
        if (!context.mounted) {
          return const ImagePickResult(permissionDenied: true);
        }
        if (status.isDenied) {
          final storageStatus = await Permission.storage.request();
          if (!context.mounted) {
            return const ImagePickResult(permissionDenied: true);
          }
          if (storageStatus.isPermanentlyDenied) {
            _showPermissionDialog(
              context,
              title: 'Izin Galeri Diperlukan',
              message:
                  'Izin galeri ditolak secara permanen. Aktifkan di Pengaturan > Aplikasi.',
            );
            return const ImagePickResult(permissionDenied: true);
          }
          if (storageStatus.isDenied) {
            return const ImagePickResult(
              permissionDenied: true,
              errorMessage: 'Izin galeri ditolak.',
            );
          }
        }
        if (status.isPermanentlyDenied) {
          _showPermissionDialog(
            context,
            title: 'Izin Galeri Diperlukan',
            message:
                'Izin galeri ditolak secara permanen. Aktifkan di Pengaturan > Aplikasi.',
          );
          return const ImagePickResult(permissionDenied: true);
        }
      } catch (_) {
        // Platform tidak mendukung permission_handler — lanjutkan saja
      }
    }

    try {
      final XFile? xfile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: _imageQuality,
        maxWidth: _maxImageDimension,
        maxHeight: _maxImageDimension,
      );
      if (xfile == null) return const ImagePickResult();
      return ImagePickResult(file: xfile);
    } catch (e) {
      return ImagePickResult(
        errorMessage: 'Gagal mengakses galeri: ${e.toString()}',
      );
    }
  }

  // ===========================================================================
  // HELPER
  // ===========================================================================

  void _showPermissionDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // openAppSettings() hanya tersedia di Android/iOS
              try {
                openAppSettings();
              } catch (_) {}
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }
}
