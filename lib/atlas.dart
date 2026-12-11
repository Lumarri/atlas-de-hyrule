import 'dart:convert';
import 'package:flutter/services.dart';

String simple(String value) {
  var s = value.toLowerCase();
  for (var i = 0; i < 7; i++) {
    s = s.replaceAll('áéíóúüñ'[i], 'aeiouun'[i]);
  }
  return s.replaceAll(RegExp("[^a-z0-9]"), "");
}

class Point {
  Point(this.row);
  final Map<String, dynamic> row;
  String get id => row['id'];
  String get kind => row['k'];
  String get name => row['n'];
  String get region => row['r'];
  String get key => row['key'] ?? '';
  String get shrine => row['sh'] ?? '';
  bool get gear => key.contains('Armor_');
  bool get dlc => row['dlc'] == true;
  bool get master => row['master'] == true;
  bool get village => kind == 'l' && !name.startsWith('Posta');
  int get height => row['h'];
  late final Offset xy = Offset(
    (row['x'] as num).toDouble(),
    (row['z'] as num).toDouble(),
  );
  String get title => kind == 's' ? 'Santuario de $name' : name;
  String get type => switch (kind) {
    's' => 'Santuario',
    'a' => 'Tienda',
    'l' => 'Lugar',
    't' => 'Torre',
    'k' => 'Semilla kolog',
    _ => switch (row['box']) {
      'Iron' => 'Cofre de metal',
      'Wood' => 'Cofre de madera',
      'Enemy' => 'Cofre de campamento',
      _ => 'Cofre de piedra',
    },
  };
  String get grid {
    final col = ((xy.dx + 5000) / 1000).floor().clamp(0, 9);
    final cell = ((xy.dy + 4000) / 1000).floor().clamp(0, 7);
    return '${String.fromCharCode(65 + col)}-${cell + 1}';
  }
}

class Atlas {
  static const channel = MethodChannel('atlas/progreso');
  final List<Point> points;
  final Set<String> done = {}, stars = {};
  final Set<String> layers = {'c', 's', 'a'};
  bool dlc = true, master = false, hide = false, labels = true;
  late final index = {for (final p in points) p.id: p};
  late final chests = points.where((p) => p.kind == 'c').toList();
  late final shrines = points.where((p) => p.kind == 's').toList();
  late final landmarks = points.where((p) => 'lt'.contains(p.kind)).toList();
  late final regions = points.map((e) => e.region).toSet().toList()..sort();
  final Map<String, List<Point>> inside = {};
  final Map<String, String> searchText = {};
  Atlas(this.points) {
    for (final p in points) {
      if (p.shrine.isNotEmpty) (inside[p.shrine] ??= []).add(p);
      searchText[p.id] = simple(
        '${p.title} ${p.region} ${p.type} ${p.grid} ${index[p.shrine]?.name ?? ""} ${p.row["loc"] ?? ""} ${p.dlc ? "dlc" : ""} ${p.master ? "experto" : ""} ${p.gear ? "atuendo disfraz" : ""} ${p.kind == "k" ? "korok" : ""}',
      );
    }
  }
  static Future<Atlas> load({bool restore = true}) async {
    final rows =
        jsonDecode(await rootBundle.loadString('assets/data/atlas.json'))
            as List;
    final a = Atlas(rows.map((m) => Point(m)).toList());
    if (restore) {
      final prefs = jsonDecode(
        await channel.invokeMethod<String>('load') ?? '{}',
      );
      a.done.addAll(List<String>.from(prefs['done'] ?? []));
      a.stars.addAll(List<String>.from(prefs['stars'] ?? []));
      if (prefs['layers'] != null) {
        a.layers
          ..clear()
          ..addAll(List<String>.from(prefs['layers']));
      }
      a.dlc = prefs['dlc'] ?? true;
      a.master = prefs['master'] ?? false;
      a.hide = prefs['hide'] ?? false;
      a.labels = prefs['labels'] ?? true;
    }
    return a;
  }

  Future<void> save() => channel.invokeMethod<void>(
    'save',
    jsonEncode({
      'done': done.toList(),
      'stars': stars.toList(),
      'layers': layers.toList(),
      'dlc': dlc,
      'master': master,
      'hide': hide,
      'labels': labels,
    }),
  );
  bool enabled(Point p) => (dlc || !p.dlc) && (master || !p.master);
  String location(Point p) {
    if (p.shrine.isNotEmpty) return index[p.shrine]!.title;
    if (p.row['loc'] != null) return 'Castillo · ${p.row["loc"]}';
    return '${p.region}  ·  ${p.grid}';
  }

  Point nearest(Point p) {
    final list = landmarks.where((e) => e != p).toList();
    return list.reduce(
      (a, b) =>
          (a.xy - p.xy).distanceSquared < (b.xy - p.xy).distanceSquared ? a : b,
    );
  }

  String directions(Point p) {
    final ref = nearest(p);
    final diff = p.xy - ref.xy;
    final article =
        ref.title.startsWith('Castillo') ||
                ref.title.startsWith('Bosque') ||
                ref.title.startsWith('Templo') ||
                ref.title.startsWith('Poblado') ||
                ref.title.startsWith('Bazar') ||
                ref.title.startsWith('Laboratorio')
            ? 'el'
            : 'la';
    final landmark = ref.title[0].toLowerCase() + ref.title.substring(1);
    if (diff.distance < 60) {
      return 'Junto ${article == 'el' ? 'al' : 'a la'} $landmark.';
    }
    final dir =
        [
          'este',
          'sureste',
          'sur',
          'suroeste',
          'oeste',
          'noroeste',
          'norte',
          'noreste',
        ][(diff.direction / 0.7853981634).round() % 8];
    return 'A unos ${(diff.distance / 10).round() * 10} m al $dir ${article == 'el' ? 'del' : 'de la'} $landmark.';
  }
}
