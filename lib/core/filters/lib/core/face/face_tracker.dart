import 'dart:async';
import 'package:flutter/foundation.dart';
import '../camera/camera_service.dart';

/// 468 نقطة من MediaPipe، إحداثيات normalized (0..1)
class FaceTracker extends ChangeNotifier {
  List<double>? landmarks;
  bool get hasFace => landmarks != null;

  FaceTracker() {
    CameraService.I.landmarks.listen((lm) {
      landmarks = lm;
      notifyListeners();
    });
  }

  Offset2 at(int i) => Offset2(landmarks![i * 3], landmarks![i * 3 + 1]);
}

class Offset2 {
  final double x, y;
  const Offset2(this.x, this.y);
}
