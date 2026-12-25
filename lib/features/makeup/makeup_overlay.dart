import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../core/camera/camera_service.dart';

/// يرسم أحمر شفاه + بلاشر فوق الإحداثيات الطبيعية (0..1) من MediaPipe [[10]]
class MakeupOverlay extends StatefulWidget {
  const MakeupOverlay({super.key});
  @override State<MakeupOverlay> createState() => _MakeupOverlayState();
}
class _MakeupOverlayState extends State<MakeupOverlay> {
  List<double>? _lm;
  @override
  void initState() {
    super.initState();
    CameraService().landmarks.listen((f) => setState(() => _lm = f));
  }
  Offset p(int i) => Offset(_lm![i*3], _lm![i*3+1]);
  @override
  Widget build(_) => _lm == null ? const SizedBox.shrink() : CustomPaint(size: Size.infinite, painter: _Lip(_lm!));
}
class _Lip extends CustomPainter {
  final List<double> lm; _Lip(this.lm);
  static const upper = [61,146,91,181,84,17,314,405,321,375,291];
  static const lower = [61,185,40,39,37,0,267,269,270,409,291];
  @override void paint(Canvas c, Size s) {
    final path = Path()..moveTo(lm[61*3]*s.width, lm[61*3+1]*s.height);
    for (final i in upper) path.lineTo(lm[i*3]*s.width, lm[i*3+1]*s.height);
    for (final i in lower.reversed) path.lineTo(lm[i*3]*s.width, lm[i*3+1]*s.height);
    path.close();
    c.drawPath(path, Paint()..color = const Color(0xFFD6335C)
      ..blendMode = BlendMode.multiply ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4));
  }
  @override bool shouldRepaint(_) => true;
}
