import 'dart:convert';
import 'package:flutter/material.dart';

class Sticker {
  final String id, asset; double x, y, scale, rot, z;
  Sticker({required this.id, required this.asset,
    this.x=0.5,this.y=0.3,this.scale=1,this.rot=0,this.z=0});
  Map<String,dynamic> toJson() => {'id':id,'asset':asset,'x':x,'y':y,'s':scale,'r':rot,'z':z};
  factory Sticker.fromJson(j) => Sticker(id:j['id'],asset:j['asset'],
    x:j['x'],y:j['y'],scale:j['s'],rot:j['r'],z:j['z']);
}

class StickerController extends ChangeNotifier {
  final List<Sticker> items = [];
  void add(Sticker s){ items.add(s); notifyListeners(); }
  void remove(Sticker s){ items.remove(s); notifyListeners(); }
  String exportTemplate() => jsonEncode(items.map((e)=>e.toJson()).toList());
}

class StickerLayer extends StatelessWidget {
  const StickerLayer({super.key});
  @override Widget build(BuildContext c){
    final ctrl = context.watch<StickerController>();
    return Stack(children: [for (final s in ctrl.items)
      Positioned.fill(child: GestureDetector(
        onPanUpdate: (d){ s.x += d.delta.dx/1080; s.y += d.delta.dy/1920; ctrl.notifyListeners(); },
        child: Transform.rotate(angle: s.rot,
          child: Transform.scale(scale: s.scale,
            child: Align(alignment: Alignment(s.x*2-1, s.y*2-1),
              child: Image.asset(s.asset)))))
      )]);
  }
}
