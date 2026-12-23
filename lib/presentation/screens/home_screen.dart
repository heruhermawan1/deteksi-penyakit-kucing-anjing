import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/disease_data.dart';
import '../../core/di/service_locator.dart';
import '../widgets/action_card.dart';
import 'detection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingPage,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: AppDimensions.spaceMD),
                _buildHeroSection(context),
                const SizedBox(height: AppDimensions.spaceXL),
                _buildSectionLabel('Mulai Deteksi'),
                const SizedBox(height: AppDimensions.spaceMD),
                _buildActionButtons(context),
                const SizedBox(height: AppDimensions.spaceXL),
                _buildStatsRow(),
                const SizedBox(height: AppDimensions.spaceXL),
                _buildSectionLabel(AppStrings.featuredTitle),
                const SizedBox(height: AppDimensions.spaceMD),
                _buildDiseaseChips(),
                const SizedBox(height: AppDimensions.spaceXL),
                _buildHowToUseSection(),
                const SizedBox(height: AppDimensions.spaceXXL),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── App Bar ─────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.surface,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingPage,
                AppDimensions.paddingMD,
                AppDimensions.paddingPage,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Logo
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.pets_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        AppStrings.appName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      // Info button
                      IconButton(
                        icon: const Icon(Icons.info_outline_rounded,
                            color: Colors.white70),
                        onPressed: () => _showAboutDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  const Text(
                    AppStrings.appDescription,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.pets_rounded, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        collapseMode: CollapseMode.parallax,
      ),
    );
  }

  // ── Hero Section ─────────────────────────────────────────────────────────────
  Widget _buildHeroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withAlpha(128),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        border: Border.all(color: AppColors.primaryLight.withAlpha(76)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Deteksi Dini\nPenyakit Hewan Peliharaan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Menggunakan AI YOLOv10 & CNN untuk 22 jenis penyakit',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.biotech_rounded,
              color: AppColors.primary,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Label ────────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ── Action Buttons ───────────────────────────────────────────────────────────
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        ActionCard(
          title: AppStrings.btnOpenCamera,
          subtitle: AppStrings.btnCameraSubtitle,
          icon: Icons.camera_alt_rounded,
          gradient: AppColors.primaryGradient,
          onTap: () => _openCamera(context),
        ),
        const SizedBox(height: AppDimensions.spaceMD),
        ActionCard(
          title: AppStrings.btnOpenGallery,
          subtitle: AppStrings.btnGallerySubtitle,
          icon: Icons.photo_library_rounded,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0277BD), Color(0xFF004C8C)],
          ),
          onTap: () => _openGallery(context),
        ),
      ],
    );
  }

  // ── Stats Row ────────────────────────────────────────────────────────────────
  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('22', 'Penyakit', Icons.medical_services_rounded),
        const SizedBox(width: AppDimensions.spaceMD),
        _buildStatCard('2', 'Hewan', Icons.pets_rounded),
        const SizedBox(width: AppDimensions.spaceMD),
        _buildStatCard('AI', 'Powered', Icons.smart_toy_rounded),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Disease Chips ────────────────────────────────────────────────────────────
  Widget _buildDiseaseChips() {
    final catDiseases = DiseaseData.catDiseases;
    final dogDiseases = DiseaseData.dogDiseases;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimalDiseaseRow(
            '🐱 Kucing', catDiseases.map((d) => d.nameId).toList()),
        const SizedBox(height: AppDimensions.spaceSM),
        _buildAnimalDiseaseRow(
            '🐶 Anjing', dogDiseases.map((d) => d.nameId).toList()),
      ],
    );
  }

  Widget _buildAnimalDiseaseRow(String animalLabel, List<String> diseases) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          animalLabel,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: diseases
                .map(
                  (name) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withAlpha(102),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.primaryLight.withAlpha(102)),
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  // ── How To Use ───────────────────────────────────────────────────────────────
  Widget _buildHowToUseSection() {
    final steps = [
      (
        icon: Icons.camera_alt_rounded,
        title: 'Ambil/Pilih Foto',
        desc: 'Gunakan kamera atau pilih foto dari galeri',
      ),
      (
        icon: Icons.analytics_rounded,
        title: 'AI Menganalisis',
        desc: 'Model AI memproses gambar secara otomatis',
      ),
      (
        icon: Icons.medical_services_rounded,
        title: 'Lihat Hasil',
        desc: 'Dapatkan informasi penyakit dan saran penanganan',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(AppStrings.howToUseTitle),
        const SizedBox(height: AppDimensions.spaceMD),
        ...steps.asMap().entries.map(
              (entry) => _buildStepItem(
                stepNumber: entry.key + 1,
                icon: entry.value.icon,
                title: entry.value.title,
                description: entry.value.desc,
                isLast: entry.key == steps.length - 1,
              ),
            ),
      ],
    );
  }

  Widget _buildStepItem({
    required int stepNumber,
    required IconData icon,
    required String title,
    required String description,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step indicator
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$stepNumber',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40,
                  color: AppColors.divider,
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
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

  // ── Actions ──────────────────────────────────────────────────────────────────
  Future<void> _openCamera(BuildContext context) async {
    final picker = ServiceLocator.imagePickerService;
    final result = await picker.pickFromCamera(context);
    if (!context.mounted) return;
    if (result.isSuccess) {
      _navigateToDetection(context, result.file!);
    } else if (result.errorMessage != null) {
      _showSnackBar(context, result.errorMessage!);
    }
  }

  Future<void> _openGallery(BuildContext context) async {
    final picker = ServiceLocator.imagePickerService;
    final result = await picker.pickFromGallery(context);
    if (!context.mounted) return;
    if (result.isSuccess) {
      _navigateToDetection(context, result.file!);
    } else if (result.errorMessage != null) {
      _showSnackBar(context, result.errorMessage!);
    }
  }

  void _navigateToDetection(BuildContext context, XFile imageFile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetectionScreen(imageFile: imageFile),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        ),
        title: Row(
          children: const [
            Icon(Icons.pets_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text(AppStrings.appName),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.appDescription),
            const SizedBox(height: 12),
            const Text('Versi: ${AppStrings.appVersion}'),
            const SizedBox(height: 8),
            const Text(
              '⚠️ Hasil deteksi hanya sebagai referensi. Konsultasikan dengan dokter hewan untuk diagnosis tepat.',
              style: TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
