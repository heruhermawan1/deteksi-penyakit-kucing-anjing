import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/di/service_locator.dart';
import '../../data/providers/detection_provider.dart';
import '../../domain/entities/detection_result.dart';
import '../widgets/gradient_button.dart';
import '../widgets/invalid_image_dialog.dart';
import '../widgets/loading_overlay.dart';
import 'result_screen.dart';

/// Layar preview gambar sebelum dideteksi.
/// Menerima [XFile] — kompatibel di Android, iOS, web, dan desktop.
class DetectionScreen extends StatefulWidget {
  final XFile imageFile;

  const DetectionScreen({super.key, required this.imageFile});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _resultHandled = false;

  /// Bytes gambar untuk Image.memory — cross-platform safe
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();

    _loadImageBytes();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ServiceLocator.detectionProvider.setSelectedImage(widget.imageFile);
    });
  }

  Future<void> _loadImageBytes() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      if (mounted) setState(() => _imageBytes = bytes);
    } catch (_) {}
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: ServiceLocator.detectionProvider,
      child: Consumer<DetectionProvider>(
        builder: (context, provider, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleDetectionResult(context, provider);
          });
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context, provider),
            body: Stack(
              children: [
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildBody(context, provider),
                ),
                if (provider.isLoading) const LoadingOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  AppBar _buildAppBar(BuildContext context, DetectionProvider provider) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded),
        onPressed: provider.isLoading ? null : () => Navigator.pop(context),
      ),
      title: const Text(AppStrings.detectionTitle),
      actions: [
        if (!provider.isLoading)
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _resultHandled = false;
              provider.reset();
            },
            tooltip: 'Reset',
          ),
      ],
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody(BuildContext context, DetectionProvider provider) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppDimensions.paddingPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildImagePreview(),
          const SizedBox(height: AppDimensions.spaceLG),
          _buildInfoTips(),
          const SizedBox(height: AppDimensions.spaceLG),
          GradientButton(
            text: AppStrings.btnAnalyze,
            icon: Icons.biotech_rounded,
            isLoading: provider.isLoading,
            onPressed: provider.isLoading
                ? null
                : () => _runDetection(context, provider),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          OutlinedButton.icon(
            onPressed: provider.isLoading ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text(AppStrings.btnRetake),
            style: OutlinedButton.styleFrom(
              minimumSize:
                  const Size(double.infinity, AppDimensions.buttonHeight),
            ),
          ),
        ],
      ),
    );
  }

  // ── Image Preview ─────────────────────────────────────────────────────────
  Widget _buildImagePreview() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              height: AppDimensions.imagePreviewHeight,
              child: _imageBytes != null
                  ? Image.memory(
                      _imageBytes!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColors.surfaceVariant,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
            ),
            // Gradient overlay + label
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMD),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withAlpha(153),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.photo_rounded,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      AppStrings.imagePreviewTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(51),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Siap',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tips ──────────────────────────────────────────────────────────────────
  Widget _buildInfoTips() {
    final tips = [
      (
        icon: Icons.pets_rounded,
        text: 'Pastikan objek adalah kucing atau anjing'
      ),
      (icon: Icons.light_mode_rounded, text: 'Gunakan pencahayaan yang cukup'),
      (
        icon: Icons.crop_free_rounded,
        text: 'Objek hewan terlihat jelas dan tidak buram'
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMD),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.secondary.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.tips_and_updates_rounded,
                  size: 16, color: AppColors.info),
              SizedBox(width: 6),
              Text(
                'Tips untuk hasil terbaik',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(tip.icon, size: 14, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip.text,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.info,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logic ─────────────────────────────────────────────────────────────────
  Future<void> _runDetection(
      BuildContext context, DetectionProvider provider) async {
    _resultHandled = false;
    await provider.detect(widget.imageFile);
  }

  void _handleDetectionResult(
      BuildContext context, DetectionProvider provider) {
    if (provider.state != DetectionState.success) return;
    if (provider.currentResult == null) return;
    if (_resultHandled) return;
    _resultHandled = true;

    final result = provider.currentResult!;

    switch (result.status) {
      case DetectionStatus.invalidImage:
        InvalidImageDialog.show(
          context,
          onRetry: () {
            Navigator.pop(context); // tutup dialog
            Navigator.pop(context); // balik ke home
          },
          onCancel: () {
            Navigator.pop(context); // tutup dialog saja
            _resultHandled = false;
          },
          rejectionReason: result.rejectionReason,
        );
        break;

      case DetectionStatus.detected:
      case DetectionStatus.healthy:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
        );
        break;

      case DetectionStatus.error:
        _resultHandled = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.errorMessage ?? AppStrings.errorInference),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Coba Lagi',
              textColor: Colors.white,
              onPressed: () => _runDetection(context, provider),
            ),
          ),
        );
        break;
    }
  }
}
