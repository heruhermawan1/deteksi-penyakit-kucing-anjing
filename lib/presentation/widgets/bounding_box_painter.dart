import 'package:flutter/material.dart';
import '../../core/constants/app_dimensions.dart';
import '../../domain/entities/detection_result.dart';

/// CustomPainter yang menggambar bounding box YOLOv10 di atas gambar hasil deteksi.
class BoundingBoxPainter extends CustomPainter {
  final List<DetectionItem> items;
  final Size imageSize; // Ukuran asli gambar
  final Size displaySize; // Ukuran widget yang di-render

  static const List<Color> _boxColors = [
    Color(0xFF00897B),
    Color(0xFF0277BD),
    Color(0xFFE53935),
    Color(0xFFF57F17),
    Color(0xFF7B1FA2),
    Color(0xFF00838F),
  ];

  const BoundingBoxPainter({
    required this.items,
    required this.imageSize,
    required this.displaySize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.boundingBox == null) continue;

      final color = _boxColors[i % _boxColors.length];
      final box = item.boundingBox!;

      // Konversi normalized coords ke pixel display coords
      final scaleX = size.width;
      final scaleY = size.height;

      final rect = Rect.fromLTRB(
        box.x1 * scaleX,
        box.y1 * scaleY,
        box.x2 * scaleX,
        box.y2 * scaleY,
      );

      // Gambar box
      final boxPaint = Paint()
        ..color = color
        ..strokeWidth = AppDimensions.boundingBoxStroke
        ..style = PaintingStyle.stroke;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        boxPaint,
      );

      // Background semi-transparan di dalam box
      final fillPaint = Paint()
        ..color = color.withAlpha(25)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        fillPaint,
      );

      // Label dengan confidence
      _drawLabel(canvas, rect, item, color);
    }
  }

  void _drawLabel(
    Canvas canvas,
    Rect boxRect,
    DetectionItem item,
    Color color,
  ) {
    final label =
        '${item.diseaseInfo?.nameId ?? item.label} ${(item.confidence * 100).toStringAsFixed(0)}%';

    const fontSize = AppDimensions.boundingBoxLabelFontSize;
    const padding = AppDimensions.boundingBoxLabelPadding;

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final labelWidth = textPainter.width + padding * 2;
    final labelHeight = textPainter.height + padding * 2;

    // Posisi label — di atas box, atau di dalam jika box di tepi atas
    double labelTop = boxRect.top - labelHeight;
    if (labelTop < 0) labelTop = boxRect.top;

    final labelRect = Rect.fromLTWH(
      boxRect.left,
      labelTop,
      labelWidth,
      labelHeight,
    );

    // Background label
    final bgPaint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        labelRect,
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
      bgPaint,
    );

    // Text label
    textPainter.paint(
      canvas,
      Offset(labelRect.left + padding, labelRect.top + padding),
    );
  }

  @override
  bool shouldRepaint(BoundingBoxPainter oldDelegate) =>
      oldDelegate.items != items || oldDelegate.displaySize != displaySize;
}
