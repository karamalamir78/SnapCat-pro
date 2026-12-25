import 'dart:async';
import 'package:flutter/services.dart';

/// Native camera bridge shared by the camera screen and overlays.
class CameraService {
  CameraService._();
  static final CameraService I = CameraService._();
  factory CameraService() => I;

  static const _ch = MethodChannel('camcat/camera');
  static const _ev = EventChannel('camcat/faces');

  final _faces = StreamController<List<double>>.broadcast();
  StreamSubscription<dynamic>? _nativeSubscription;

  Stream<List<double>> get landmarks => _faces.stream;

  Future<int> open({bool front = true}) async {
    final id = await _ch.invokeMethod<int>('open', {'front': front});
    if (id == null) {
      throw PlatformException(
        code: 'camera_open_failed',
        message: 'The native camera plugin returned no texture ID.',
      );
    }
    return id;
  }

  Future<void> setFilter(
    String id,
    Map<String, double> params,
    double intensity,
  ) =>
      _ch.invokeMethod<void>(
        'setFilter',
        {'id': id, 'params': params, 'intensity': intensity},
      );

  Future<void> setMakeup(String pack, double strength) =>
      _ch.invokeMethod<void>(
        'setMakeup',
        {'pack': pack, 'strength': strength},
      );

  Future<String> capturePhoto() async =>
      await _ch.invokeMethod<String>('capturePhoto') ?? '';

  Future<String> startVideo() async =>
      await _ch.invokeMethod<String>('startVideo') ?? '';

  Future<String> stopVideo() async =>
      await _ch.invokeMethod<String>('stopVideo') ?? '';

  void listen() {
    if (_nativeSubscription != null) return;
    _nativeSubscription = _ev.receiveBroadcastStream().listen(
      (event) {
        if (event is List) {
          _faces.add(event.map((value) => (value as num).toDouble()).toList());
        }
      },
      onError: (Object error, StackTrace stack) {
        _faces.addError(error, stack);
      },
    );
  }

  Future<void> close() async {
    await _nativeSubscription?.cancel();
    _nativeSubscription = null;
    await _ch.invokeMethod<void>('close');
  }
}
