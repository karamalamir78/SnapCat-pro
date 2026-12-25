import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Sticker {
  final String id;
  final String asset;
  double x, y, scale, rot, z;
  Sticker({required this.id, required this.asset, this.x=0.5, this.y=0.3, this.scale=1, this.rot=0, this.z=0});
  Map<String,dynamic> toJson() => {'id':id,'asset':asset,'x':x,'y':y,'s':scale,'r':rot,'z':z};
  factory Sticker.fromJson(Map<String,dynamic> json) => Sticker(
    id: json['id'] as String, asset: json['asset'] as String,
    x: (json['x'] as num?)?.toDouble() ?? 0.5,
    y: (json['y'] as num?)?.toDouble() ?? 0.3,
    scale: (json['s'] as num?)?.toDouble() ?? 1,
    rot: (json['r'] as num?)?.toDouble() ?? 0,
    z: (json['z'] as num?)?.toDouble() ?? 0,
  );
}
class StickerController extends ChangeNotifier {
  final List<Sticker> items = [];
  void add(Sticker sticker) { items.add(sticker); notifyListeners(); }
  void remove(Sticker sticker) { items.remove(sticker); notifyListeners(); }
  String exportTemplate() => jsonEncode(items.map((e) => e.toJson()).toList());
}
class StickerLayer extends StatelessWidget {
  const StickerLayer({super.key});
  @override Widget build(BuildContext context) {
    final ctrl = context.watch<StickerController>();
    return Stack(children: [
      for (final sticker in ctrl.items)
        Positioned.fill(child: GestureDetector(
          onPanUpdate: (details) {
            sticker.x += details.delta.dx / 1080;
            sticker.y += details.delta.dy / 1920;
            ctrl.notifyListeners();
          },
          child: Transform.rotate(angle: sticker.rot, child: Transform.scale(
            scale: sticker.scale,
            child: Align(alignment: Alignment(sticker.x*2-1, sticker.y*2-1), child: Image.asset(sticker.asset)),
          )),
        )),
    ]);
  }
}
