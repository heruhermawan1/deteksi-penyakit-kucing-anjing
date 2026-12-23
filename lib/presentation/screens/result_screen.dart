import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/detection_result.dart';
import '../../domain/entities/disease_info.dart';
import '../widgets/confidence_indicator.dart';
import '../widgets/bounding_box_painter.dart';
import '../widgets/gradient_button.dart';

/// Layar hasil deteksi — kompatibel web & mobile.
/// Gambar ditampilkan via Image.memory (imageBytes dari DetectionResult).
class ResultScreen extends StatefulWidget {
  final DetectionResult result;
  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _contentController;
  late Animation<double> _headerFade;
  late Animation<Offset> _contentSlide;
  int _selectedItemIndex = 0;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _contentController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _headerFade =
        CurvedAnimation(parent: _headerController, curve: Curves.easeOut);
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _contentController, curve: Curves.easeOut));

    _headerController.forward();
    Future.delayed(
        const Duration(milliseconds: 200), () => _contentController.forward());
  }

  @override
  void dispose() {
    _headerController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  DetectionResult get result => widget.result;
  bool get isHealthy => result.status == DetectionStatus.healthy;
  bool get hasItems => result.items.isNotEmpty;
  DetectionItem? get selectedItem =>
      hasItems ? result.items[_selectedItemIndex] : null;

  /// Bytes gambar dari result (disisipkan oleh DetectionProvider).
  Uint8List? get _imageBytes {
    if (result.imageBytes == null) return null;
    return Uint8List.fromList(result.imageBytes!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentController,
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isHealthy) ...[
                        _buildHealthyCard(),
                      ] else ...[
                        if (hasItems && result.items.length > 1)
                          _buildDetectionTabs(),
                        if (hasItems) ...[
                          const SizedBox(height: AppDimensions.spaceMD),
                          _buildPrimaryResultCard(),
                          const SizedBox(height: AppDimensions.spaceLG),
                          _buildDescriptionCard(),
                          const SizedBox(height: AppDimensions.spaceLG),
                          _buildSymptomsCard(),
                          const SizedBox(height: AppDimensions.spaceLG),
                          _buildTreatmentCard(),
                          const SizedBox(height: AppDimensions.spaceLG),
                          _buildFirstAidCard(),
                        ],
                      ],
                      const SizedBox(height: AppDimensions.spaceLG),
                      _buildDisclaimerCard(),
                      const SizedBox(height: AppDimensions.spaceLG),
                      _buildActionButtons(context),
                      const SizedBox(height: AppDimensions.spaceXXL),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sliver AppBar with Image + BoundingBox ─────────────────────────────────
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: AppDimensions.resultImageHeight,
      pinned: true,
      backgroundColor: AppColors.surface,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(76),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 16),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: FadeTransition(
        opacity: _headerFade,
        child: const Text(
          AppStrings.resultTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: _buildImageWithBoundingBox(),
        collapseMode: CollapseMode.parallax,
      ),
    );
  }

  // ── Image + Bounding Box Overlay ───────────────────────────────────────────
  Widget _buildImageWithBoundingBox() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Gambar — gunakan Image.memory untuk cross-platform compatibility
        _imageBytes != null
            ? Image.memory(_imageBytes!, fit: BoxFit.cover)
            : Container(
                color: AppColors.surfaceVariant,
                child: const Center(
                  child: Icon(Icons.image_rounded,
                      size: 64, color: AppColors.textHint),
                ),
              ),

        // Bounding boxes (hanya jika ada bbox dari YOLOv10)
        if (hasItems && result.items.any((i) => i.boundingBox != null))
          LayoutBuilder(
            builder: (_, constraints) => CustomPaint(
              painter: BoundingBoxPainter(
                items:
                    result.items.where((i) => i.boundingBox != null).toList(),
                imageSize: const Size(640, 640),
                displaySize: Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                ),
              ),
            ),
          ),

        // Gradient overlay bawah
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 110,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withAlpha(160)],
              ),
            ),
          ),
        ),

        // Badge status
        Positioned(bottom: 16, left: 16, child: _buildStatusBadge()),

        // Badge jenis hewan
        Positioned(bottom: 16, right: 16, child: _buildAnimalBadge()),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final isDetected = result.status == DetectionStatus.detected;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:
            (isDetected ? AppColors.error : AppColors.success).withAlpha(204),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDetected ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            isDetected ? 'Penyakit Terdeteksi' : 'Sehat',
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(153),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${result.detectedAnimalType.emoji} ${result.detectedAnimalType.displayName}',
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ── Healthy ────────────────────────────────────────────────────────────────
  Widget _buildHealthyCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingXL),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        border: Border.all(color: AppColors.success.withAlpha(76)),
      ),
      child: Column(
        children: const [
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: 56),
          SizedBox(height: 12),
          Text(
            AppStrings.resultHealthy,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.success),
          ),
          SizedBox(height: 8),
          Text(
            AppStrings.resultHealthyDesc,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14, color: AppColors.textSecondary, height: 1.6),
          ),
        ],
      ),
    );
  }

  // ── Multi-detection Tabs ───────────────────────────────────────────────────
  Widget _buildDetectionTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: result.items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isSelected = i == _selectedItemIndex;
          return GestureDetector(
            onTap: () => setState(() => _selectedItemIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: AppColors.primary.withAlpha(51),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${i + 1}. ${item.diseaseInfo?.nameId ?? item.label}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withAlpha(51)
                          : AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${(item.confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Primary Result Card ────────────────────────────────────────────────────
  Widget _buildPrimaryResultCard() {
    final item = selectedItem!;
    final disease = item.diseaseInfo;
    final severity = disease?.severity ?? DiseaseSeverity.mild;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.resultFound,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHint),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      disease?.nameId ?? item.label,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      disease?.name ?? '',
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textHint,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConfidenceIndicator(confidence: item.confidence, size: 72),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppDimensions.spaceMD),
          Row(
            children: [
              _buildInfoChip(
                icon: severity.icon,
                label: 'Tingkat: ${severity.displayName}',
                color: severity.color,
                bgColor: severity.backgroundColor,
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                icon: Icons.pets_rounded,
                label: result.detectedAnimalType.displayName,
                color: AppColors.primary,
                bgColor: AppColors.primaryContainer,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          ConfidenceBar(
              confidence: item.confidence, label: AppStrings.confidenceLabel),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  // ── Description ────────────────────────────────────────────────────────────
  Widget _buildDescriptionCard() {
    final disease = selectedItem?.diseaseInfo;
    if (disease == null) return const SizedBox.shrink();
    return _buildInfoSection(
      icon: Icons.info_outline_rounded,
      title: AppStrings.descriptionLabel,
      iconColor: AppColors.secondary,
      child: Text(
        disease.description,
        style: const TextStyle(
            fontSize: 14, color: AppColors.textSecondary, height: 1.7),
      ),
    );
  }

  // ── Symptoms ───────────────────────────────────────────────────────────────
  Widget _buildSymptomsCard() {
    final disease = selectedItem?.diseaseInfo;
    if (disease == null) return const SizedBox.shrink();
    return _buildInfoSection(
      icon: Icons.sick_rounded,
      title: AppStrings.symptomsLabel,
      iconColor: AppColors.warning,
      child: Column(
        children: disease.symptoms
            .map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 6, right: 10),
                      decoration: const BoxDecoration(
                          color: AppColors.warning, shape: BoxShape.circle),
                    ),
                    Expanded(
                      child: Text(
                        s,
                        style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Treatment ──────────────────────────────────────────────────────────────
  Widget _buildTreatmentCard() {
    final disease = selectedItem?.diseaseInfo;
    if (disease == null) return const SizedBox.shrink();
    return _buildInfoSection(
      icon: Icons.medical_services_rounded,
      title: AppStrings.treatmentLabel,
      iconColor: AppColors.success,
      child: Column(
        children: disease.treatments
            .asMap()
            .entries
            .map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 10, top: 1),
                      decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(6)),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── First Aid ──────────────────────────────────────────────────────────────
  Widget _buildFirstAidCard() {
    final disease = selectedItem?.diseaseInfo;
    if (disease == null) return const SizedBox.shrink();
    final severity = disease.severity;
    final isSevere = severity == DiseaseSeverity.severe;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMD),
      decoration: BoxDecoration(
        color: isSevere ? AppColors.errorLight : AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(
          color: isSevere
              ? AppColors.error.withAlpha(76)
              : AppColors.warning.withAlpha(76),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSevere ? Icons.emergency_rounded : Icons.healing_rounded,
            color: isSevere ? AppColors.error : AppColors.warning,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSevere ? '🚨 Tindakan Segera!' : '🩹 Pertolongan Pertama',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSevere ? AppColors.error : AppColors.warning),
                ),
                const SizedBox(height: 4),
                Text(
                  disease.firstAid,
                  style: TextStyle(
                      fontSize: 13,
                      color: isSevere ? AppColors.error : AppColors.warning,
                      height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Disclaimer ─────────────────────────────────────────────────────────────
  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMD),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_rounded, size: 18, color: AppColors.textHint),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.disclaimerText,
              style: TextStyle(
                  fontSize: 11, color: AppColors.textHint, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action Buttons ─────────────────────────────────────────────────────────
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        GradientButton(
          text: AppStrings.btnDetectAgain,
          icon: Icons.refresh_rounded,
          onPressed: () {
            int count = 0;
            Navigator.popUntil(context, (_) => count++ >= 2);
          },
        ),
        const SizedBox(height: AppDimensions.spaceMD),
        OutlinedButton.icon(
          onPressed: () => _copyResultToClipboard(context),
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Salin Hasil'),
          style: OutlinedButton.styleFrom(
            minimumSize:
                const Size(double.infinity, AppDimensions.buttonHeight),
          ),
        ),
      ],
    );
  }

  // ── Generic Section Card ───────────────────────────────────────────────────
  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          child,
        ],
      ),
    );
  }

  // ── Copy to Clipboard ──────────────────────────────────────────────────────
  void _copyResultToClipboard(BuildContext context) {
    if (!hasItems) return;
    final item = selectedItem!;
    final disease = item.diseaseInfo;

    final text = '''
=== HASIL DETEKSI PETMED AI ===
Hewan      : ${result.detectedAnimalType.displayName}
Penyakit   : ${disease?.nameId ?? item.label}
Confidence : ${(item.confidence * 100).toStringAsFixed(1)}%
Keparahan  : ${disease?.severity.displayName ?? '-'}

Deskripsi:
${disease?.description ?? '-'}

Pertolongan Pertama:
${disease?.firstAid ?? '-'}

⚠️ Hasil ini hanya referensi. Konsultasikan dengan dokter hewan.
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil disalin ke clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
