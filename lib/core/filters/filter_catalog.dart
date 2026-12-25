import 'package:flutter/material.dart';
import 'filter_engine.dart';

/// كتالوج الفلاتر — يعكس تصنيفات BeautyCamera (Ins style/Natural/Sweetie/Spring)
/* class FilterSpec {
  final String id, name, category, shader, thumb;
  final Map<String, double> params;
  final bool premium, downloadable;
  const FilterSpec(this.id, this.name, this.category, this.shader, this.thumb, this.params,
      {this.premium = false, this.downloadable = false});
} */

class FilterCatalog {
  static const categories = ['Ins style', 'Natural', 'Sweetie', 'Spring'];

  static const all = <FilterSpec>[
    // ---- Ins style (LUT) ----
    FilterSpec('flower',  'Flower',  'Ins style', 'shaders/lut.frag', 'assets/luts/flower.png',
        {'lut': 1, 'smooth': .35, 'whiten': .25, 'sharpen': .25}),
    FilterSpec('camellia','Camellia','Ins style', 'shaders/lut.frag', 'assets/luts/camellia.png',
        {'lut': 1, 'smooth': .4, 'whiten': .3, 'sharpen': .2}, premium: true),
    FilterSpec('ice',     'Ice',     'Ins style', 'shaders/lut.frag', 'assets/luts/ice.png',
        {'lut': 1, 'smooth': .3, 'whiten': .4, 'sharpen': .3}),
    FilterSpec('winter',  'Winter',  'Ins style', 'shaders/lut.frag', 'assets/luts/winter.png',
        {'lut': 1, 'smooth': .45, 'whiten': .2, 'sharpen': .25}),
    FilterSpec('elegant', 'Elegant', 'Ins style', 'shaders/lut.frag', 'assets/luts/elegant.png',
        {'lut': 1, 'smooth': .5, 'whiten': .15, 'sharpen': .3}, premium: true),
    // ---- Natural (beauty فقط) ----
    FilterSpec('raw', 'Original', 'Natural', 'shaders/beauty.frag', '', {'smooth': 0, 'whiten': 0, 'sharpen': 0}),
    FilterSpec('soft',  'Soft',   'Natural', 'shaders/beauty.frag', '', {'smooth': .5, 'whiten': .2, 'sharpen': .2}),
    FilterSpec('clear', 'Clear',  'Natural', 'shaders/beauty.frag', '', {'smooth': .35, 'whiten': .1, 'sharpen': .45}),
    // ---- Sweetie ----
    FilterSpec('bubble', 'Bubble', 'Sweetie', 'shaders/beauty.frag', '', {'smooth': .7, 'whiten': .45, 'sharpen': .15}),
    FilterSpec('candy',  'Candy',  'Sweetie', 'shaders/lut.frag', 'assets/luts/candy.png', {'lut': 1, 'smooth': .6, 'whiten': .35, 'sharpen': .2}),
    // ---- Spring ----
    FilterSpec('blossom', 'Blossom', 'Spring', 'shaders/lut.frag', 'assets/luts/blossom.png', {'lut': 1, 'smooth': .4, 'whiten': .25, 'sharpen': .3}),
    FilterSpec('dew',     'Dew',     'Spring', 'shaders/beauty.frag', '', {'smooth': .55, 'whiten': .3, 'sharpen': .25}),
  ];

  static List<FilterSpec> byCategory(String c) => all.where((f) => f.category == c).toList();
  static FilterSpec byId(String id) => all.firstWhere((f) => f.id == id, orElse: () => all[5]);
}


class FilterThumb extends StatelessWidget {
  final FilterSpec spec;
  final bool selected;
  const FilterThumb({super.key, required this.spec, required this.selected});

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? const Color(0xFFFF2D55) : const Color(0xFF29292F),
      border: Border.all(color: selected ? Colors.white : Colors.white24, width: 2),
    ),
    alignment: Alignment.center,
    child: Text(
      spec.name,
      maxLines: 2,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 10),
    ),
  );
}
