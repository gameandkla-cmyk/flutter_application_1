import 'package:flutter/material.dart';
import '../models/eq_band.dart';
import 'dart:math';

class EqPainter extends CustomPainter {
  final List<EqBand> bands;
  final Size size;

  EqPainter({required this.bands, required this.size});

  // แปลง frequency เป็นตำแหน่ง X บนหน้าจอ (Logarithmic Scale)
  double freqToX(double freq) {
    double logMin = log(20);
    double logMax = log(20000);
    double logFreq = log(freq);
    return (logFreq - logMin) / (logMax - logMin) * size.width;
  }

  // แปลง gain เป็นตำแหน่ง Y บนหน้าจอ
  double gainToY(double gain) {
    return (1 - (gain + 12) / 24) * size.height;
  }

  // แปลงตำแหน่ง X กลับเป็น frequency
  static double xToFreq(double x, double width) {
    double logMin = log(20);
    double logMax = log(20000);
    double logFreq = logMin + (x / width) * (logMax - logMin);
    return exp(logFreq).clamp(20.0, 20000.0);
  }

  // แปลงตำแหน่ง Y กลับเป็น gain
  static double yToGain(double y, double height) {
    return ((1 - y / height) * 24 - 12).clamp(-12.0, 12.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawLabels(canvas, size);
    _drawCurve(canvas, size);
    _drawNodes(canvas, size);
  }

  // วาด Grid เส้นตาราง
  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1;

    // เส้นแนวนอน dB
    List<double> dbLines = [-12, -6, 0, 6, 12];
    for (double db in dbLines) {
      double y = gainToY(db);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // เส้นแนวตั้ง frequency
    List<double> freqLines = [
      20, 50, 100, 200, 500,
      1000, 2000, 5000, 10000, 20000
    ];
    for (double freq in freqLines) {
      double x = freqToX(freq);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  // วาด Labels ตัวเลข
  void _drawLabels(Canvas canvas, Size size) {
    final textStyle = TextStyle(
      color: Colors.white.withOpacity(0.5),
      fontSize: 10,
    );

    // Labels แกน X (frequency)
    Map<double, String> freqLabels = {
      20: '20',
      50: '50',
      100: '100',
      200: '200',
      500: '500',
      1000: '1k',
      2000: '2k',
      5000: '5k',
      10000: '10k',
      20000: '20k',
    };

    freqLabels.forEach((freq, label) {
      double x = freqToX(freq);
      _drawText(canvas, label, Offset(x - 10, size.height - 15), textStyle);
    });

    // Labels แกน Y (dB)
    Map<double, String> dbLabels = {
      12: '+12',
      6: '+6',
      0: '0',
      -6: '-6',
      -12: '-12',
    };

    dbLabels.forEach((db, label) {
      double y = gainToY(db);
      _drawText(canvas, label, Offset(4, y - 6), textStyle);
    });
  }

  // วาด EQ Curve
  void _drawCurve(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool started = false;

    for (double x = 0; x <= size.width; x += 1) {
      double freq = xToFreq(x, size.width);
      double totalGain = _calculateTotalGain(freq);
      double y = gainToY(totalGain);

      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  // คำนวณ gain รวมของทุก band ที่ความถี่นั้น
  double _calculateTotalGain(double freq) {
    double totalGain = 0;
    for (EqBand band in bands) {
      double distance = (log(freq) - log(band.frequency)).abs();
      double influence = band.gain * exp(-distance * band.q * 2);
      totalGain += influence;
    }
    return totalGain.clamp(-12.0, 12.0);
  }

  // วาด Node วงกลม
  void _drawNodes(Canvas canvas, Size size) {
    for (EqBand band in bands) {
      double x = freqToX(band.frequency);
      double y = gainToY(band.gain);

      // วงกลมด้านนอก
      final outerPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 14, outerPaint);

      // วงกลมด้านใน
      final innerPaint = Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 10, innerPaint);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(EqPainter oldDelegate) => true;
}