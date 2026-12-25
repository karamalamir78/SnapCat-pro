import 'package:flutter_test/flutter_test.dart';
import 'package:camcat_pro/core/filters/filter_catalog.dart';

void main() {
  test('كل فلتر له shader صحيح ومعاملات 0..1', () {
    for (final f in FilterCatalog.all) {
      expect(f.shader, anyOf(endsWith('.frag'), endsWith('.glsl')));
      f.params.forEach((k, v) { if (k != 'lut') expect(v, inInclusiveRange(0, 1), reason: '$f.$k'); });
    }
  });
  test('byId يرجع raw عند الفشل', () {
    expect(FilterCatalog.byId('nope').id, 'raw');
  });
  test('تصنيفات التغطية كاملة', () {
    for (final c in FilterCatalog.categories) {
      expect(FilterCatalog.byCategory(c), isNotEmpty, reason: c);
    }
  });
}
