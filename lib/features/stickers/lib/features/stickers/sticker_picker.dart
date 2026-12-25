import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'sticker_engine.dart';

class StickerPicker extends StatelessWidget {
  const StickerPicker({super.key});
  static const _pack = [
    'assets/stickers/heart.png', 'assets/stickers/star.png', 'assets/stickers/sparkle.png',
    'assets/stickers/crown.png', 'assets/stickers/butterfly.png', 'assets/stickers/mask.png',
  ];
  @override
  Widget build(BuildContext context) => Container(
    height: 200, color: const Color(0xFF17171B),
    child: GridView.count(
      padding: const EdgeInsets.all(12),
      crossAxisCount: 5, crossAxisSpacing: 10, mainAxisSpacing: 10,
      children: [for (final a in _pack)
        InkWell(
          onTap: () {
            context.read<StickerController>().add(Sticker(id: a, asset: a));
            Navigator.pop(context);
          },
          child: Image.asset(a, errorBuilder: (_, __, ___) => const Icon(Icons.sticker))),
      ],
    ));
}
