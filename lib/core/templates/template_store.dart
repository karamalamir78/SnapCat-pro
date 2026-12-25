import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'template_model.dart';

class TemplateStore {
  static final TemplateStore I = TemplateStore._();
  static const _file = 'camcat_templates.json';

  TemplateStore._();

  late Directory _dir;
  Future<void>? _initFuture;
  final List<Template> templates = [];

  Future<void> init() => _initFuture ??= _load();

  Future<void> _load() async {
    _dir = await getApplicationDocumentsDirectory();
    final file = File('${_dir.path}/$_file');

    if (await file.exists()) {
      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is List) {
          templates
            ..clear()
            ..addAll(decoded.whereType<Map<String, dynamic>>().map(Template.fromJson));
          return;
        }
      } on FormatException {
        // Recover from a damaged local template file by restoring defaults.
      } on TypeError {
        // Ignore malformed records and restore the built-in templates.
      }
    }

    templates
      ..clear()
      ..addAll(const [
        Template(
          id: 't_flower_glam',
          name: 'Flower Glam',
          filterId: 'flower',
          makeupPack: 'rose',
          intensity: .85,
          durationMs: 10000,
        ),
        Template(
          id: 't_ice_clean',
          name: 'Ice Clean',
          filterId: 'ice',
          makeupPack: 'natural',
          intensity: .7,
        ),
      ]);
    await _save();
  }

  Future<void> add(Template template) async {
    templates.add(template);
    await _save();
  }

  Future<void> remove(String id) async {
    templates.removeWhere((template) => template.id == id);
    await _save();
  }

  Future<void> _save() => File('${_dir.path}/$_file')
      .writeAsString(jsonEncode(templates.map((item) => item.toJson()).toList()));
}
