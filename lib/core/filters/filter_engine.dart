import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class FilterSpec {
  final String id, name, category, shader, thumb;
  final Map<String, double> params;   // smooth, whiten, lutStrength...
  final bool premium, downloadable;
  const FilterSpec(this.id, this.name, this.category, this.shader, this.thumb,
      this.params, {this.premium = false, this.downloadable = false});
}

class FilterEngine extends ChangeNotifier {
  static final FilterEngine I = FilterEngine._();
  final Map<String, ui.FragmentProgram> _programs = {};
  FilterSpec _active = const FilterSpec('raw','Original','Natural','shaders/beauty.frag','',{});
  double _intensity = 0.8;

  FilterSpec get active => _active;
  double get intensity => _intensity;

  void select(FilterSpec f) { _active = f; notifyListeners(); }
  void setIntensity(double v) { _intensity = v.clamp(0.0, 1.0); notifyListeners(); }

  Future<ui.FragmentShader> _shader(FilterSpec f) async {
    final p = _programs[f.shader] ??= await ui.FragmentProgram.fromAsset(f.shader);
    final s = p.fragmentShader();
    s.setFloat(0, f.params['smooth'] ?? 0);   // uSmooth
    s.setFloat(1, f.params['whiten'] ?? 0);   // uWhiten
    s.setFloat(2, f.params['sharpen'] ?? 0.3);// uSharpen
    s.setFloat(3, _intensity);                // uIntensity
    return s;
  }

  /// غلّف أي صورة/فيديو-إطار بالفلتر النشط (مسار ما بعد الالتقاط)
  Widget apply(Widget child) => FutureBuilder<ui.FragmentShader>(
    future: _shader(_active),
    builder: (_, snap) => snap.hasData
        ? ImageFiltered(imageFilter: ui.ImageFilter.shader(snap.data!), child: child)
        : child,
  );
}
