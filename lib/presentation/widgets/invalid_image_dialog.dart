import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';

/// Dialog/popup yang muncul ketika gambar tidak mengandung kucing/anjing.
/// Dipanggil dari DetectionScreen setelah hasil deteksi = invalidImage.
class InvalidImageDialog extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  /// Alasan spesifik penolakan dari backend (opsional).
  /// Jika null, menggunakan pesan default.
  final String? rejectionReason;

  const InvalidImageDialog({
    super.key,
    required this.onRetry,
    required this.onCancel,
    this.rejectionReason,
  });

  /// Tampilkan dialog sebagai modal.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onRetry,
    required VoidCallback onCancel,
    String? rejectionReason,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => InvalidImageDialog(
        onRetry: onRetry,
        onCancel: onCancel,
        rejectionReason: rejectionReason,
      ),
    );
  }

  /// Konversi alasan dari backend ke pesan bahasa Indonesia yang ramah pengguna.
  String get _displayMessage {
    final reason = rejectionReason?.toLowerCase() ?? '';
    if (reason.contains('manusia') || reason.contains('kulit')) {
      return AppStrings.warningReasonHuman;
    } else if (reason.contains('pemandangan') ||
        reason.contains('langit') ||
        reason.contains('hijau') ||
        reason.contains('air')) {
      return AppStrings.warningReasonScenery;
    } else if (reason.contains('gelap')) {
      return AppStrings.warningReasonDark;
    } else if (reason.contains('terang') || reason.contains('putih')) {
      return AppStrings.warningReasonBright;
    } else if (reason.contains('polos') ||
        reason.contains('solid') ||
        reason.contains('variasi')) {
      return AppStrings.warningReasonFlat;
    } else if (reason.contains('benda') ||
        reason.contains('objek') ||
        reason.contains('mengenali')) {
      return AppStrings.warningReasonObject;
    }
    return AppStrings.warningMessage;
  }

  /// Icon sesuai jenis penolakan.
  IconData get _icon {
    final reason = rejectionReason?.toLowerCase() ?? '';
    if (reason.contains('manusia')) return Icons.person_off_rounded;
    if (reason.contains('pemandangan') ||
        reason.contains('langit') ||
        reason.contains('hijau')) {
      return Icons.landscape_rounded;
    }
    if (reason.contains('gelap')) {
      return Icons.nights_stay_rounded;
    }
    if (reason.contains('terang')) {
      return Icons.wb_sunny_rounded;
    }
    return Icons.pets_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXXL),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXXL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Warning Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _icon,
              size: 40,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),

          // Title
          Text(
            AppStrings.warningTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSM),

          // Message — pesan spesifik dari backend
          Text(
            _displayMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),

          // Tips container
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMD),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: AppColors.info,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.warningTip,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.info,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: const BorderSide(color: AppColors.border),
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: const Text(
                    AppStrings.warningBtnCancel,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMD),
              Expanded(
                child: ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: AppColors.warning,
                  ),
                  child: const Text(
                    AppStrings.warningBtnRetry,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
