import 'package:flutter/material.dart';

/// Alım gücü kartındaki 6 noktalı mini çizgi grafik.
/// Paket kullanmaz — CustomPaint + Path yeterli.
class PurchasingPowerSparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;

  const PurchasingPowerSparkline({
    super.key,
    required this.values,
    required this.color,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(height: height);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparklinePainter(values, color)),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _SparklinePainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    var min = values.first, max = values.first;
    for (final v in values) {
      if (v < min) min = v;
      if (v > max) max = v;
    }
    // Düz seride çizgi ortada dursun diye yapay aralık aç.
    if (max - min < 1e-9) {
      max += 1;
      min -= 1;
    }

    const pad = 3.0; // uç noktası kenardan taşmasın
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    Offset at(int i) {
      final x = pad + w * i / (values.length - 1);
      final y = pad + h * (1 - (values[i] - min) / (max - min));
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }

    // Çizginin altına hafif dolgu.
    final fill = Path.from(line)
      ..lineTo(at(values.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = color.withValues(alpha: 0.07),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Son (canlı) ayın noktası.
    canvas.drawCircle(at(values.length - 1), 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.color != color || !listEquals(old.values, values);

  static bool listEquals(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
