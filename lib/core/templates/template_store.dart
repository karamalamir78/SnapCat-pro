import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'template_model.dart';

class TemplateStore {
  static final TemplateStore I = TemplateStore._();
  static const _file = 'camcat_templates.json';

  late final Directory _dir;
  final List<Template> templates = [];

  Future<void> init() async {
    _dir = await getApplicationDocumentsDirectory();
    final f = File('${_dir.path}/$_file');
    if (await f.exists()) {
      templates.addAll((jsonDecode(await f.readAsString()) as List)
          .map((e) => Template.fromJson(e)));
    } else {
      templates.addAll([
        Template(id: 't_flower_glam', name: 'Flower Glam', filterId: 'flower',
            makeupPack: 'rose', intensity: .85, durationMs: 10000),
        Template(id: 't_ice_clean', name: 'Ice Clean', filterId: 'ice',
            makeupPack: 'natural', intensity: .7),
      ]);
      await _save();
    }
  }

  Future<void> add(Template t) async { templates.add(t); await _save(); }
  Future<void> remove(String id) async { templates.removeWhere((t) => t.id == id); await _save(); }
  Future<void> _save() => File('${_dir.path}/$_file')
      .writeAsString(jsonEncode(templates.map((e) => e.toJson()).toList()));
}
