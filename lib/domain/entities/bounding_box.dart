import 'package:flutter/material.dart';

/// Bounding box dari output YOLOv10.
/// Koordinat dalam format normalized (0.0–1.0) relatif terhadap ukuran gambar.
class BoundingBox {
  /// Koordinat kiri (x1), atas (y1), kanan (x2), bawah (y2).
  /// Semua nilai dalam rentang 0.0–1.0 (normalized).
  final double x1;
  final double y1;
  final double x2;
  final double y2;

  const BoundingBox({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });

  /// Lebar box (normalized).
  double get width => x2 - x1;

  /// Tinggi box (normalized).
  double get height => y2 - y1;

  /// Titik tengah X (normalized).
  double get centerX => (x1 + x2) / 2;

  /// Titik tengah Y (normalized).
  double get centerY => (y1 + y2) / 2;

  /// Area box (normalized).
  double get area => width * height;

  /// Mengonversi ke Rect dalam pixel berdasarkan ukuran gambar yang di-render.
  Rect toPixelRect(Size imageSize) {
    return Rect.fromLTRB(
      x1 * imageSize.width,
      y1 * imageSize.height,
      x2 * imageSize.width,
      y2 * imageSize.height,
    );
  }

  /// Membuat BoundingBox dari format [x_center, y_center, width, height] (YOLO format).
  factory BoundingBox.fromYoloFormat({
    required double xCenter,
    required double yCenter,
    required double width,
    required double height,
  }) {
    return BoundingBox(
      x1: xCenter - width / 2,
      y1: yCenter - height / 2,
      x2: xCenter + width / 2,
      y2: yCenter + height / 2,
    );
  }

  /// Membuat BoundingBox dari JSON response API.
  /// Format yang diterima dari backend Flask/FastAPI:
  /// {"x1": 0.1, "y1": 0.2, "x2": 0.5, "y2": 0.7}
  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      x1: (json['x1'] as num).toDouble(),
      y1: (json['y1'] as num).toDouble(),
      x2: (json['x2'] as num).toDouble(),
      y2: (json['y2'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'x1': x1,
    'y1': y1,
    'x2': x2,
    'y2': y2,
  };

  @override
  String toString() =>
      'BoundingBox(x1: ${x1.toStringAsFixed(3)}, y1: ${y1.toStringAsFixed(3)}, '
      'x2: ${x2.toStringAsFixed(3)}, y2: ${y2.toStringAsFixed(3)})';
}
