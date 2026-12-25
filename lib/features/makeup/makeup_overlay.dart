import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/camera/camera_service.dart';

/// يرسم أحمر شفاه + بلاشر فوق الإحداثيات الطبيعية (0..1) من MediaPipe [[10]]
class MakeupOverlay extends StatefulWidget {
  const MakeupOverlay({super.key});

  @override
  State<MakeupOverlay> createState() => _MakeupOverlayState();
}

class _MakeupOverlayState extends State<MakeupOverlay> {
  List<double>? _lm;
  StreamSubscription<List<double>>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = CameraService.I.landmarks.listen((frame) {
      if (mounted) {
        setState(() => _lm = frame);
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _lm == null
      ? const SizedBox.shrink()
      : CustomPaint(
          size: Size.infinite,
          painter: _Lip(_lm!),
        );
}

class _Lip extends CustomPainter {
  _Lip(this.lm);

  final List<double> lm;
  static const upper = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291];
  static const lower = [61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(lm[61 * 3] * size.width, lm[61 * 3 + 1] * size.height);
    for (final index in upper) {
      path.lineTo(lm[index * 3] * size.width, lm[index * 3 + 1] * size.height);
    }
    for (final index in lower.reversed) {
      path.lineTo(lm[index * 3] * size.width, lm[index * 3 + 1] * size.height);
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFD6335C)
        ..blendMode = BlendMode.multiply
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _Lip oldDelegate) => oldDelegate.lm != lm;
}
