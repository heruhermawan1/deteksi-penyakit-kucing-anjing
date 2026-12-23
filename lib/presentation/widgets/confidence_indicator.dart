import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Widget untuk menampilkan confidence score sebagai progress bar melingkar.
class ConfidenceIndicator extends StatelessWidget {
  final double confidence; // 0.0 – 1.0
  final double size;
  final double lineWidth;
  final bool showLabel;

  const ConfidenceIndicator({
    super.key,
    required this.confidence,
    this.size = 80,
    this.lineWidth = 8,
    this.showLabel = true,
  });

  Color get _color {
    if (confidence >= 0.80) return AppColors.confidenceHigh;
    if (confidence >= 0.50) return AppColors.confidenceMedium;
    return AppColors.confidenceLow;
  }

  @override
  Widget build(BuildContext context) {
    final percent = (confidence * 100).toStringAsFixed(1);
    return CircularPercentIndicator(
      radius: size / 2,
      lineWidth: lineWidth,
      percent: confidence.clamp(0.0, 1.0),
      backgroundColor: _color.withAlpha(30),
      progressColor: _color,
      circularStrokeCap: CircularStrokeCap.round,
      animation: true,
      animationDuration: 800,
      center: showLabel
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontSize: size * 0.18,
                    fontWeight: FontWeight.w700,
                    color: _color,
                  ),
                ),
                Text(
                  'yakin',
                  style: TextStyle(
                    fontSize: size * 0.12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            )
          : null,
    );
  }
}

/// Widget progress bar horizontal untuk confidence score.
class ConfidenceBar extends StatelessWidget {
  final double confidence;
  final String label;

  const ConfidenceBar({
    super.key,
    required this.confidence,
    required this.label,
  });

  Color get _color {
    if (confidence >= 0.80) return AppColors.confidenceHigh;
    if (confidence >= 0.50) return AppColors.confidenceMedium;
    return AppColors.confidenceLow;
  }

  @override
  Widget build(BuildContext context) {
    final percent = (confidence * 100).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        LinearPercentIndicator(
          percent: confidence.clamp(0.0, 1.0),
          lineHeight: 8,
          backgroundColor: _color.withAlpha(30),
          progressColor: _color,
          barRadius: const Radius.circular(AppDimensions.radiusCircle),
          padding: EdgeInsets.zero,
          animation: true,
          animationDuration: 800,
        ),
      ],
    );
  }
}
