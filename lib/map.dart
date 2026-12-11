import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'art.dart';
import 'atlas.dart';

const _origin = Offset(-225, -328);
const layerNames = {
  'c': 'Cofres',
  's': 'Santuarios',
  'a': 'Atuendos',
  'k': 'Kolog',
  't': 'Torres',
};

class World extends StatefulWidget {
  const World({
    super.key,
    required this.atlas,
    required this.toggle,
    required this.open,
    required this.group,
  });
  final Atlas atlas;
  final ValueChanged<String> toggle;
  final ValueChanged<Point> open;
  final ValueChanged<List<Point>> group;
  @override
  State<World> createState() => WorldState();
}

class _Marker {
  _Marker(this.pt, this.icon, this.position) : items = [pt];
  final Point pt;
  final String icon;
  final Offset position;
  final List<Point> items;
}

class WorldState extends State<World> with SingleTickerProviderStateMixin {
  Offset center = _origin, anchor = Offset.zero;
  double scale = 0, initial = 0;
  Size size = Size.zero;
  Point? target;
  final List<_Marker> _pins = [];
  final _placeLabels = <Rect, Point>{};
  late final anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 270),
  );
  Offset start = Offset.zero, end = Offset.zero;
  double from = 1, to = 1;
  Atlas get a => widget.atlas;
  @override
  void initState() {
    super.initState();
    anim.addListener(() {
      final f = Curves.easeOutCubic.transform(anim.value);
      setState(() {
        scale = from + (to - from) * f;
        center = bound(Offset.lerp(start, end, f)!);
      });
    });
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  double get minZoom =>
      math.max(.019, math.min(size.width / 10240, (size.height - 95) / 8192));
  double get normal => math.max(.16, math.min(.31, size.width / 2010));
  Offset bound(Offset c) {
    final maxX = math.max(0.0, 5120 - (size.width - 72) / (2 * scale));
    final maxZ = math.max(0.0, 4096 - (size.height - 120) / (2 * scale));
    return Offset(c.dx.clamp(-maxX, maxX), c.dy.clamp(-maxZ, maxZ));
  }

  Offset get middle => size.center(Offset.zero);
  Offset screen(Offset point) => (point - center) * scale + middle;
  Offset world(Offset pos) => (pos - middle) / scale + center;
  void jump(Offset c, double s) {
    anim.stop();
    start = center;
    end = c;
    from = scale;
    to = s.clamp(minZoom, 6);
    anim.forward(from: 0);
  }

  void focus(Point p) {
    anim.stop();
    setState(() {
      target = p;
      scale = 1.45;
      center = bound(p.xy);
    });
  }

  void clear() => setState(() => target = null);
  Offset tapPos = Offset.zero;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      size = box.biggest;
      if (scale == 0) scale = normal;
      scale = math.max(minZoom, scale);
      center = bound(center);
      final top = screen(const Offset(-5120, -4096));
      final worldRect = top & Size(scale * 10240, scale * 8192);
      final labels = <Widget>[];
      layoutPins(labels);
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (d) {
                anim.stop();
                anchor = world(d.localFocalPoint);
                initial = scale;
              },
              onScaleUpdate:
                  (d) => setState(() {
                    scale = (initial * d.scale).clamp(minZoom, 6);
                    center = bound(
                      anchor - (d.localFocalPoint - middle) / scale,
                    );
                  }),
              onDoubleTapDown: (d) => tapPos = d.localPosition,
              onDoubleTap: () => jump(world(tapPos), scale * 2),
              onTapUp: (d) {
                for (final pin in _pins) {
                  if ((pin.position - d.localPosition).distance < 23) {
                    _choose(pin);
                    return;
                  }
                }
                for (final entry in _placeLabels.entries) {
                  if (entry.key.contains(d.localPosition)) {
                    widget.open(entry.value);
                    return;
                  }
                }
                clear();
              },
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0xff1d4145)),
                  ),
                  Positioned.fromRect(
                    rect: worldRect,
                    child: Image.asset(
                      'assets/map/base.webp',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                  if (scale > .17 && size.longestSide < 1200 || scale > .34)
                    ...tiles(top),
                  ...labels,
                  ..._pins.map(_drawPin),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            height: 86,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [deep.withValues(alpha: .35), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned(left: 0, right: 0, top: 13, child: filters()),
          Positioned(
            right: 15,
            bottom: target != null ? 92 : 18,
            child: Column(
              children: [
                if (size.height > 330)
                  Container(
                    decoration: controlStyle,
                    child: Column(
                      children: [
                        button(
                          Icons.add_rounded,
                          'Acercar',
                          () => jump(center, scale * 1.65),
                        ),
                        Container(
                          width: 28,
                          height: 1,
                          color: gold.withValues(alpha: .25),
                        ),
                        button(
                          Icons.remove_rounded,
                          'Alejar',
                          () => jump(center, scale / 1.65),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Container(
                  decoration: controlStyle,
                  child: button(
                    Icons.my_location_outlined,
                    'Volver a Hyrule central',
                    () {
                      clear();
                      jump(_origin, normal);
                    },
                  ),
                ),
              ],
            ),
          ),
          if (size.height > 270)
            Positioned(
              left: 16,
              bottom: target != null ? 94 : 17,
              child: Semantics(
                button: true,
                label: 'Ver todo Hyrule',
                child: GestureDetector(
                  onTap: () {
                    clear();
                    jump(Offset.zero, minZoom);
                  },
                  child: Column(
                    children: [
                      Text(
                        'N',
                        style: serif(14, weight: FontWeight.bold).copyWith(
                          shadows: const [Shadow(color: pale, blurRadius: 4)],
                        ),
                      ),
                      glyph('rose', 62),
                    ],
                  ),
                ),
              ),
            ),
          if (target != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Material(
                elevation: 5,
                color: paper,
                borderRadius: BorderRadius.circular(17),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 14, right: 4),
                  leading: glyph(target!.gear ? 'a' : target!.kind, 36),
                  title: Text(
                    target!.title,
                    style: serif(16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    a.location(target!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    onPressed: clear,
                    icon: const Icon(Icons.close),
                    tooltip: 'Quitar selección',
                  ),
                  onTap: () => widget.open(target!),
                ),
              ),
            ),
        ],
      );
    },
  );
  static final controlStyle = BoxDecoration(
    color: deep.withValues(alpha: .96),
    borderRadius: BorderRadius.circular(15),
    border: Border.all(color: gold.withValues(alpha: .64)),
    boxShadow: shadow,
  );
  Widget button(IconData icon, String tip, VoidCallback action) =>
      SizedBox.square(
        dimension: 44,
        child: IconButton(
          onPressed: action,
          tooltip: tip,
          icon: Icon(icon, color: pale, size: 24),
        ),
      );
  List<Widget> tiles(Offset top) {
    final span = 512 * scale;
    final result = <Widget>[];
    for (
      int x = math.max(0, (-top.dx / span).floor());
      x < 20 && top.dx + x * span < size.width;
      x++
    ) {
      for (
        int y = math.max(0, (-top.dy / span).floor());
        y < 16 && top.dy + y * span < size.height;
        y++
      ) {
        result.add(
          Positioned(
            key: ValueKey('tile-$x-$y'),
            top: top.dy + y * span,
            left: top.dx + x * span,
            width: span + .45,
            height: span + .45,
            child: Image.asset(
              'assets/map/${x}_$y.webp',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.low,
            ),
          ),
        );
      }
    }
    return result;
  }

  Widget filters() {
    final compact = size.width < 372;
    final children = <Widget>[];
    for (final k in layerNames.keys) {
      final active = a.layers.contains(k);
      if (!'csa'.contains(k) && !active) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Semantics(
            button: true,
            selected: active,
            child: GestureDetector(
              onTap: () => widget.toggle(k),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 40,
                padding: EdgeInsets.only(
                  left: compact ? 6 : 9,
                  right: compact ? 9 : 13,
                ),
                decoration: BoxDecoration(
                  color: active ? deep : paper,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: active ? inks[k]!.withValues(alpha: .85) : border,
                    width: 1.25,
                  ),
                  boxShadow: shadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: active ? 1 : .5,
                      child: glyph(k, compact ? 22 : 25),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      layerNames[k]!,
                      style: TextStyle(
                        fontSize: compact ? 12 : 13,
                        fontWeight: FontWeight.w800,
                        color: active ? Colors.white : muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: size.width),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: children,
          ),
        ),
      ),
    );
  }

  void layoutPins(List<Widget> labels) {
    _pins.clear();
    _placeLabels.clear();
    final view = Rect.fromLTRB(
      20,
      size.height < 190 ? 0 : 78,
      size.width - 23,
      size.height - (target == null ? 20 : 96),
    );
    bool covered(Offset v) {
      final bottom = size.height - v.dy - (target == null ? 0 : 74);
      if (v.dx < 97 && bottom < 115) return true;
      if (v.dx > size.width - 85 && bottom < (size.height > 330 ? 188 : 82)) {
        return true;
      }
      return false;
    }

    final exclusions = <Rect>[];
    void label(
      String title,
      Offset p,
      double font, {
      bool castle = false,
      bool upper = false,
      Point? place,
    }) {
      if (!view.contains(p)) return;
      final text = upper ? title.toUpperCase() : title;
      final style = serif(font, weight: FontWeight.w700).copyWith(
        letterSpacing: upper ? 1.8 : .15,
        shadows: const [
          Shadow(color: Color(0x990f2518), offset: Offset(0, 1), blurRadius: 3),
        ],
      );
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      final r = Rect.fromCenter(
        center: p,
        width: tp.width + 8,
        height: tp.height + 6,
      );
      tp.dispose();
      if (covered(p) ||
          r.left < 5 ||
          r.right > size.width - 5 ||
          castle && r.top < 107) {
        return;
      }
      if (exclusions.any((b) => b.overlaps(r))) return;
      exclusions.add(
        castle ? r.expandToInclude(r.shift(const Offset(0, -46))) : r,
      );
      if (place != null) _placeLabels[exclusions.last] = place;
      if (castle) {
        labels.add(
          Positioned(
            top: r.top - 45,
            left: p.dx - 23,
            child: glyph('castle', 46),
          ),
        );
      }
      labels.add(
        Positioned.fromRect(
          rect: r,
          child: Center(
            child: Stack(
              children: [
                Text(
                  text,
                  textScaler: TextScaler.noScaling,
                  style: style.copyWith(
                    foreground:
                        Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3.2
                          ..strokeJoin = StrokeJoin.round
                          ..color = const Color(0xfff6edca),
                  ),
                ),
                Text(
                  text,
                  textScaler: TextScaler.noScaling,
                  style: style.copyWith(shadows: []),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (a.labels && scale < 1.4) {
      if (scale >= .105) {
        label(
          'Castillo de Hyrule',
          screen(const Offset(-254, -1067)) + const Offset(0, 28),
          16,
          castle: true,
          place: a.index["HyruleCastle"],
        );
        if (scale < .42) {
          label(
            'Llanura de Hyrule',
            screen(const Offset(-345, 281)),
            15,
            upper: true,
          );
          label('Gran bosque de Hyrule', screen(const Offset(401, -2371)), 15);
          label('Lago Hylia', screen(const Offset(-72, 2605)), 16, upper: true);
          label('Meseta de los albores', screen(const Offset(-891, 1925)), 14);
          label('Montaña de la Muerte', screen(const Offset(2510, -2700)), 15);
          label('Monte Lanayru', screen(const Offset(3850, 1330)), 16);
          label('Picos Gemelos', screen(const Offset(1313, 1846)), 15);
          label('Desierto de Gerudo', screen(const Offset(-3480, 3290)), 15);
        }
        for (final p in a.landmarks) {
          if (p.kind == 'l' &&
              p.id != 'HyruleCastle' &&
              (scale > .29 || p.village)) {
            label(p.name, screen(p.xy) + const Offset(0, 22), 14, place: p);
          }
        }
      } else {
        for (final p in a.landmarks.where((p) => p.kind == 't')) {
          label(p.region, screen(p.xy), 13);
        }
      }
    }
    if (target != null) {
      _pins.add(
        _Marker(target!, target!.gear ? 'a' : target!.kind, screen(target!.xy)),
      );
    }
    final visible = <Point>[];
    for (final p in a.points) {
      if (p == target || !a.enabled(p) || (a.hide && a.done.contains(p.id))) {
        continue;
      }
      if (!view.contains(screen(p.xy)) || covered(screen(p.xy))) continue;
      var shown =
          a.layers.contains(p.kind) || (p.gear && a.layers.contains('a'));
      if (p.kind == 'l' &&
          p.village &&
          p.id != 'HyruleCastle' &&
          scale > .28 &&
          a.labels) {
        shown = true;
      }
      if (!shown) continue;
      if (p.shrine.isNotEmpty &&
          a.layers.contains('s') &&
          (!a.hide || !a.done.contains(p.shrine)) &&
          !(p.gear && a.layers.contains('a'))) {
        continue;
      }
      visible.add(p);
    }
    int priority(Point p) =>
        a.stars.contains(p.id)
            ? 0
            : p.kind == 's'
            ? 1
            : p.gear && a.layers.contains('a')
            ? 2
            : p.kind == 't' || p.kind == 'a'
            ? 3
            : p.kind == 'c'
            ? 4
            : 5;
    visible.sort((p, q) {
      final d = priority(p) - priority(q);
      return d != 0 ? d : p.id.compareTo(q.id);
    });
    final sep =
        scale < .11
            ? 75.0
            : scale < .33
            ? 66.0
            : scale < .7
            ? 53.0
            : 43.0;
    for (final pt in visible) {
      final v = screen(pt.xy);
      _Marker? near;
      double best = sep;
      for (final m in _pins) {
        final d = (m.position - v).distance;
        if (d < best) {
          near = m;
          best = d;
        }
      }
      if (near != null) {
        near.items.add(pt);
        continue;
      }
      if (scale < .8 && exclusions.any((b) => b.inflate(21).contains(v))) {
        continue;
      }
      _pins.add(
        _Marker(pt, pt.gear && a.layers.contains('a') ? 'a' : pt.kind, v),
      );
    }
  }

  void _choose(_Marker m) {
    if (m.items.length == 1 || m.pt == target) {
      widget.open(m.pt);
      return;
    }
    final spread = m.items
        .map((e) => (m.pt.xy - e.xy).distance)
        .reduce(math.max);
    if (spread * 6 < 44 || scale >= 5.9) {
      widget.group(m.items);
      return;
    }
    jump(m.pt.xy, math.min(6, math.max(scale * 2.3, 72 / spread)));
  }

  Widget _drawPin(_Marker m) {
    final marked = a.done.contains(m.pt.id), active = m.pt == target;
    final n = m.items.length;
    final color = inks[m.icon] ?? gold;
    return Positioned(
      left: m.position.dx - 24,
      top: m.position.dy - 24,
      child: Semantics(
        onTap: () => _choose(m),
        label: n > 1 ? '$n puntos, acercar' : m.pt.title,
        button: true,
        child: IgnorePointer(
          child: SizedBox.square(
            dimension: 48,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (active)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white38,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                Container(
                  width: active ? 40 : 35,
                  height: active ? 40 : 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: marked ? teal : deep,
                    border: Border.all(
                      width: 1.7,
                      color: marked ? Colors.white : color,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x881d261e),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                      BoxShadow(color: Color(0x99594a26), spreadRadius: .6),
                    ],
                  ),
                  child: Center(
                    child:
                        marked
                            ? const Icon(
                              Icons.done_rounded,
                              color: Colors.white,
                              size: 23,
                            )
                            : glyph(m.icon, active ? 32 : 28),
                  ),
                ),
                if (n > 1 && !active)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(
                        minWidth: 17,
                        minHeight: 17,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: pale,
                        border: Border.all(color: deep, width: 1.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$n',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: deep,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                if (a.stars.contains(m.pt.id))
                  const Positioned(
                    left: 1,
                    bottom: 0,
                    child: Icon(
                      Icons.bookmark,
                      color: gold,
                      size: 17,
                      shadows: [Shadow(color: deep, blurRadius: 4)],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
