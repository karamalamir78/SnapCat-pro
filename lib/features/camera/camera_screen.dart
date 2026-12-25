import 'package:flutter/material.dart';
import '../../core/camera/camera_service.dart';
import '../../core/filters/filter_engine.dart';
import '../../core/filters/filter_catalog.dart';
import '../makeup/makeup_overlay.dart';
import '../stickers/sticker_engine.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final _cam = CameraService();
  int? _textureId;
  bool _front = true, _flash = false, _recording = false;
  double _intensity = 0.8;

  @override
  void initState() {
    super.initState();
    _cam.listen();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final id = await _cam.open(front: _front);
      if (mounted) setState(() => _textureId = id);
    } catch (error) {
      debugPrint('Camera initialization failed: $error');
    }
  }

  @override
  void dispose() {
    _cam.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        // 1) البث الكامل (Snapchat-style full-bleed)
        Positioned.fill(child: _textureId == null
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Transform.scale(scale: 1.1,
                child: Texture(textureId: _textureId!))),

        // 2) طبقات الماكياج + الملصقات فوق البث
        const Positioned.fill(child: MakeupOverlay()),
        const Positioned.fill(child: StickerLayer()),

        // 3) شريط علوي: بروفايل + فلاش + قلب + بحث (كنز Snapchat)
        SafeArea(child: Padding(padding: const EdgeInsets.all(12),
          child: Row(children: [
            _topBtn(Icons.face_retouching_natural, () {}),
            const Spacer(),
            _topBtn(_flash ? Icons.flash_on : Icons.flash_off, () => setState(() => _flash = !_flash)),
            const SizedBox(width: 10),
            _topBtn(Icons.flip_camera_ios_outlined, () => _flip()),
            const SizedBox(width: 10),
            _topBtn(Icons.search_rounded, () {}),
          ]))),

        // 4) شريط الفلاتر العمودي يساراً (سحب أفقي = تبديل، مثل Snapchat)
        Align(alignment: Alignment.centerLeft,
          child: SizedBox(width: 84, height: 420,
            child: ListView.builder(
              itemCount: FilterCatalog.byCategory('Ins style').length,
              itemBuilder: (_, i) {
                final f = FilterCatalog.byCategory('Ins style')[i];
                return Padding(padding: const EdgeInsets.all(6),
                  child: GestureDetector(
                    onTap: () => _cam.setFilter(f.id, f.params, _intensity),
                    child: FilterThumb(spec: f,
                      selected: FilterEngine.I.active.id == f.id),
                  ));
              }))),

        // 5) أدوات سفلية قابلة للسحب لأعلى (سحب Snapchat لأدوات الكاميرا)
        Align(alignment: Alignment.bottomCenter, child: _bottomBar(context)),
      ]),
    );
  }

  Future<void> _flip() async {
    setState(() { _front = !_front; _textureId = null; });
    await _initializeCamera();
  }

  Widget _topBtn(IconData i, VoidCallback t) => Material(
    color: Colors.black45, shape: const CircleBorder(),
    child: InkWell(onTap: t, radius: 24,
      child: Padding(padding: const EdgeInsets.all(10),
        child: Icon(i, color: Colors.white))));

  Widget _bottomBar(BuildContext ctx) => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    decoration: const BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black87])),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Slider(value: _intensity, onChanged: (v) => setState(() => _intensity = v),
        activeColor: const Color(0xFFFF2D55), inactiveColor: Colors.white24),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(icon: const Icon(Icons.photo_library_outlined, color: Colors.white), onPressed: () {}),
        GestureDetector(
          onTapDown: (_) {},
          onLongPressStart: (_) async { _recording = true; await _cam.startVideo(); },
          onLongPressEnd: (_) async { _recording = false; final p = await _cam.stopVideo(); debugPrint('video: $p'); },
          onTap: () async => debugPrint('photo: ${await _cam.capturePhoto()}'),
          child: AnimatedContainer(duration: 200.ms, width: 78, height: 78,
            decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 5),
              color: _recording ? const Color(0xFFFF2D55) : Colors.white))),
        IconButton(icon: const Icon(Icons.auto_awesome, color: Colors.white), onPressed: () {}),
      ]),
    ]));
}

extension on int { Duration get ms => Duration(milliseconds: this); }
