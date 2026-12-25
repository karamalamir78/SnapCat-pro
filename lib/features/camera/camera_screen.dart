import 'package:camera/camera.dart';
import 'package:gal/gal.dart';
import 'package:flutter/material.dart';
import '../../core/filters/filter_engine.dart';
import '../../core/filters/filter_catalog.dart';
import '../makeup/makeup_overlay.dart';
import '../stickers/sticker_engine.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _initializing = true;
  bool _recording = false;
  bool _busy = false;
  bool _flash = false;
  double _intensity = 0.8;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (mounted) setState(() { _initializing = true; _error = null; });
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) throw CameraException('no_camera', 'No camera is available on this device.');
      _cameraIndex = _cameraIndex.clamp(0, _cameras.length - 1);
      final previous = _controller;
      _controller = null;
      await previous?.dispose();
      final controller = CameraController(
        _cameras[_cameraIndex],
        ResolutionPreset.high,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) { await controller.dispose(); return; }
      setState(() { _controller = controller; _initializing = false; });
      await controller.setFlashMode(_flash ? FlashMode.torch : FlashMode.off);
    } on CameraException catch (e) {
      if (mounted) setState(() { _initializing = false; _error = 'e.description ?? e.code'; });
    } catch (e) {
      if (mounted) setState(() { _initializing = false; _error = e.toString(); });
    }
  }

  Future<void> _flip() async {
    if (_cameras.length < 2 || _busy || _recording) return;
    setState(() => _cameraIndex = (_cameraIndex + 1) % _cameras.length);
    await _initializeCamera();
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final next = !_flash;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flash = next);
    } on CameraException catch (e) {
      _showMessage(e.description ?? 'Flash is unavailable.');
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy || _recording) return;
    setState(() => _busy = true);
    try {
      final file = await controller.takePicture();
      await Gal.putImage(file.path, album: 'CamCat Pro');
      _showMessage('Photo saved to your gallery.');
    } on CameraException catch (e) {
      _showMessage(e.description ?? 'Could not capture photo.');
    } catch (e) {
      _showMessage('Could not save photo to gallery: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startRecording() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy || _recording) return;
    try {
      await controller.startVideoRecording();
      if (mounted) setState(() => _recording = true);
    } on CameraException catch (e) {
      _showMessage(e.description ?? 'Could not start video recording.');
    }
  }

  Future<void> _stopRecording() async {
    final controller = _controller;
    if (controller == null || !_recording) return;
    try {
      final file = await controller.stopVideoRecording();
      await Gal.putVideo(file.path, album: 'CamCat Pro');
      if (mounted) setState(() => _recording = false);
      _showMessage('Video saved to your gallery.');
    } on CameraException catch (e) {
      _showMessage(e.description ?? 'Could not stop video recording.');
      if (mounted) setState(() => _recording = false);
    } catch (e) {
      if (mounted) setState(() => _recording = false);
      _showMessage('Could not save video to gallery: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: controller != null && controller.value.isInitialized
              ? CameraPreview(controller)
              : Center(
                  child: _initializing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.camera_alt_outlined, color: Colors.white70, size: 42),
                            const SizedBox(height: 12),
                            Text(_error ?? 'Camera is unavailable.', textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white)),
                            const SizedBox(height: 12),
                            ElevatedButton(onPressed: _initializeCamera, child: const Text('Retry')),
                          ]),
                        ),
                ),
        ),
        if (controller != null && controller.value.isInitialized) ...[
          const Positioned.fill(child: MakeupOverlay()),
          const Positioned.fill(child: StickerLayer()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                _topBtn(Icons.face_retouching_natural, () {}),
                const Spacer(),
                _topBtn(_flash ? Icons.flash_on : Icons.flash_off, _toggleFlash),
                const SizedBox(width: 10),
                _topBtn(Icons.flip_camera_ios_outlined, _flip),
              ]),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 84,
              height: 420,
              child: ListView(
                children: FilterCatalog.byCategory('Ins style').map((filter) {
                  return Padding(
                    padding: const EdgeInsets.all(6),
                    child: GestureDetector(
                      onTap: () {
                        FilterEngine.I.select(filter);
                        _showMessage('Filter selected. Live filter rendering is not implemented yet.');
                      },
                      child: FilterThumb(spec: filter, selected: FilterEngine.I.active.id == filter.id),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Slider(
                  value: _intensity,
                  onChanged: (value) => setState(() => _intensity = value),
                  activeColor: const Color(0xFFFF2D55),
                  inactiveColor: Colors.white24,
                ),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(
                    tooltip: 'Open gallery',
                    icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
                    onPressed: () async {
                      try { await Gal.open(); } catch (e) { _showMessage('Could not open gallery: $e'); }
                    },
                  ),
                  GestureDetector(
                    onLongPressStart: (_) => _startRecording(),
                    onLongPressEnd: (_) => _stopRecording(),
                    onTap: _takePhoto,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 5),
                        color: _recording ? const Color(0xFFFF2D55) : Colors.white,
                      ),
                      child: _busy ? const Padding(
                        padding: EdgeInsets.all(22),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ) : null,
                    ),
                  ),
                  const IconButton(
                    icon: Icon(Icons.auto_awesome, color: Colors.white),
                    onPressed: null,
                  ),
                ]),
              ]),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _topBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.black45,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          radius: 24,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white),
          ),
        ),
      );
}
