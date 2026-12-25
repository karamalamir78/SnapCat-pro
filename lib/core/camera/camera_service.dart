import 'dart:async';
import 'package:flutter/services.dart';

/// الـ Plugin الأصلي يرسم الإطارات في GPU (CameraX/AVFoundation → GL/Metal)
/// ويسجّلها كـ External Texture، ويتحكم بالفلتر عبر Channel.
class CameraService {
  static const _ch = MethodChannel('camcat/camera');
  static const _ev = EventChannel('camcat/faces');

  final _faces = StreamController<List<double>>.broadcast();
  Stream<List<double>> get landmarks => _faces.stream; // 468×(x,y,z) normalized

  Future<int> open({bool front = true}) async =>
      await _ch.invokeMethod('open', {'front': front});

  Future<void> setFilter(String id, Map<String, double> params, double intensity) =>
      _ch.invokeMethod('setFilter', {'id': id, 'params': params, 'intensity': intensity});

  Future<void> setMakeup(String pack, double strength) =>
      _ch.invokeMethod('setMakeup', {'pack': pack, 'strength': strength});

  Future<String> capturePhoto() => _ch.invokeMethod('capturePhoto');
  Future<String> startVideo()  => _ch.invokeMethod('startVideo');
  Future<String> stopVideo()   => _ch.invokeMethod('stopVideo');

  void listen() => _ev.receiveBroadcastStream().cast<List<dynamic>>()
      .listen((f) => _faces.add(f.cast<double>()));
}
