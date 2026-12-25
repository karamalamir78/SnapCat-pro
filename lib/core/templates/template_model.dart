/// قالب = فلتر + ماكياج + ملصقات + إعدادات. قابل للمشاركة كـ JSON.
class Template {
  final String id, name;
  final String filterId, makeupPack;
  final double intensity;
  final List<Map<String, dynamic>> stickers;
  final int durationMs; // 0 = صورة

  const Template({required this.id, required this.name, required this.filterId,
      this.makeupPack = 'none', this.intensity = 0.8, this.stickers = const [], this.durationMs = 0});

  factory Template.fromJson(Map<String, dynamic> j) => Template(
        id: j['id'], name: j['name'], filterId: j['filter'],
        makeupPack: j['makeup'] ?? 'none', intensity: (j['intensity'] ?? 0.8).toDouble(),
        stickers: List<Map<String, dynamic>>.from(j['stickers'] ?? []),
        durationMs: j['duration'] ?? 0);

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'filter': filterId, 'makeup': makeupPack,
       'intensity': intensity, 'stickers': stickers, 'duration': durationMs};
}
