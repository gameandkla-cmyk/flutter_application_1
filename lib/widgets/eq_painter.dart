import 'package:flutter/material.dart';
import '../models/eq_band.dart';
import 'dart:math';

class EqPainter extends CustomPainter {
  final List<EqBand> bands;
  final Size size;
  final String filterType;

  EqPainter({
    required this.bands,
    required this.size,
    this.filterType = 'bell',
  });

  double freqToX(double freq) {
    double logMin = log(20);
    double logMax = log(20000);
    double logFreq = log(freq);
    return (logFreq - logMin) / (logMax - logMin) * size.width;
  }

  double gainToY(double gain) {
    return (1 - (gain + 12) / 24) * size.height;
  }

  static double xToFreq(double x, double width) {
    double logMin = log(20);
    double logMax = log(20000);
    double logFreq = logMin + (x / width) * (logMax - logMin);
    return exp(logFreq).clamp(20.0, 20000.0);
  }

  static double yToGain(double y, double height) {
    return ((1 - y / height) * 24 - 12).clamp(-12.0, 12.0);
  }

  // คำนวณ gain ตาม filter type
  double _calculateTotalGain(double freq) {
    double totalGain = 0;

    for (EqBand band in bands) {
      double logFreq = log(freq);
      double logCenter = log(band.frequency);
      double distance = logFreq - logCenter;

      switch (filterType) {
        case 'lowpass':
          // ความถี่ต่ำกว่า cutoff ผ่าน สูงกว่าถูกตัด
          if (freq <= band.frequency) {
            totalGain += 0;
          } else {
            double octaves = (logFreq - logCenter) / log(2);
            totalGain += (-12 * octaves).clamp(-12.0, 0.0);
          }
          break;

        case 'highpass':
          // ความถี่สูงกว่า cutoff ผ่าน ต่ำกว่าถูกตัด
          if (freq >= band.frequency) {
            totalGain += 0;
          } else {
            double octaves = (logCenter - logFreq) / log(2);
            totalGain += (-12 * octaves).clamp(-12.0, 0.0);
          }
          break;

        case 'bell':
        case 'multi':
        default:
          // Bell curve ปกติ
          double influence = band.gain * exp(-distance * distance * band.q * 2);
          totalGain += influence;
          break;
      }
    }

    return totalGain.clamp(-12.0, 12.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawLabels(canvas, size);
    _drawCurve(canvas, size);
    _drawNodes(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1;

    List<double> dbLines = [-12, -6, 0, 6, 12];
    for (double db in dbLines) {
      double y = gainToY(db);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    List<double> freqLines = [
      20, 50, 100, 200, 500,
      1000, 2000, 5000, 10000, 20000
    ];
    for (double freq in freqLines) {
      double x = freqToX(freq);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  void _drawLabels(Canvas canvas, Size size) {
    final textStyle = TextStyle(
      color: Colors.white.withOpacity(0.5),
      fontSize: 10,
    );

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

  void _drawNodes(Canvas canvas, Size size) {
    for (EqBand band in bands) {
      double x = freqToX(band.frequency);
      double y = gainToY(band.gain);

      final outerPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 14, outerPaint);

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