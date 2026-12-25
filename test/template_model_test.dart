import 'package:flutter_test/flutter_test.dart';
import 'package:camcat_pro/core/templates/template_model.dart';

void main() {
  test('Template round-trip JSON', () {
    const template = Template(
      id: 'x',
      name: 'X',
      filterId: 'flower',
      makeupPack: 'rose',
      intensity: .9,
      durationMs: 5000,
    );
    expect(Template.fromJson(template.toJson()).toJson(), template.toJson());
  });
}
