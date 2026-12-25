import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/face/face_tracker.dart';

/// ماكياج موجه بنقاط الوجه (شفاه + بلاشر) — يُرسم فوق البث مباشرة.
class MakeupOverlay extends StatefulWidget {
  const MakeupOverlay({super.key});
  @override State<MakeupOverlay> createState() => _MakeupOverlayState();
}
class _MakeupOverlayState extends State<MakeupOverlay> {
  final _tracker = FaceTracker();
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: _tracker,
    child: Consumer<FaceTracker>(builder: (_, t, __) => !t.hasFace
        ? const SizedBox.shrink()
        : CustomPaint(size: Size.infinite, painter: _MakeupPainter(t))),
  );
}

class _MakeupPainter extends CustomPainter {
  final FaceTracker t;
  _MakeupPainter(this.t);
  static const _upperLip = [61,146,91,181,84,17,314,405,321,375,291];
  static const _lowerLip = [61,185,40,39,37,0,267,269,270,409,291];
  static const _cheeks = [50, 280];

  @override
  void paint(Canvas c, Size s) {
    // شفاه
    final lip = Path()..moveTo(t.at(_upperLip.first).x * s.width, t.at(_upperLip.first).y * s.height);
    for (final i in _upperLip) lip.lineTo(t.at(i).x * s.width, t.at(i).y * s.height);
    for (final i in _lowerLip.reversed) lip.lineTo(t.at(i).x * s.width, t.at(i).y * s.height);
    lip.close();
    c.drawPath(lip, Paint()
      ..color = const Color(0xFFD6335C).withValues(alpha: .75)
      ..blendMode = BlendMode.multiply
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    // بلاشر
    for (final i in _cheeks) {
      final p = Offset(t.at(i).x * s.width, t.at(i).y * s.height);
      c.drawCircle(p, s.width * .09, Paint()
        ..color = const Color(0xFFFF9EB2).withValues(alpha: .25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
    }
  }
  @override bool shouldRepaint(_MakeupPainter old) => true;
}
