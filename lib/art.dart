import 'dart:math' as math;
import 'package:flutter/material.dart';

const deep = Color(0xff102a33),
    sea = Color(0xff143940),
    gold = Color(0xfff4d493),
    pale = Color(0xfffff5d8),
    paper = Color(0xfff9f6ec),
    muted = Color(0xff586a69),
    teal = Color(0xff126b66),
    border = Color(0xffdedbcf);
const shadow = [
  BoxShadow(color: Color(0x50091e23), blurRadius: 10, offset: Offset(0, 3)),
];
const inks = {
  'c': Color(0xffffc252),
  's': Color(0xff52e5fa),
  'a': Color(0xffd6adff),
  'k': Color(0xffb7e671),
  't': gold,
  'l': gold,
};
TextStyle serif(
  double size, {
  Color color = deep,
  FontWeight weight = FontWeight.w600,
}) => TextStyle(
  fontFamily: 'Lora',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.19,
);
Widget glyph(String kind, [double size = 32]) =>
    SizedBox.square(dimension: size, child: CustomPaint(painter: Emblem(kind)));

class Emblem extends CustomPainter {
  const Emblem(this.kind);
  final String kind;
  @override
  bool shouldRepaint(Emblem old) => old.kind != kind;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    const outline = Color(0xff18272e);
    final p =
        Paint()
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round;
    void fill(
      Path path,
      Color color, [
      double width = 0,
      Color line = outline,
    ]) {
      p
        ..style = PaintingStyle.fill
        ..color = color;
      canvas.drawPath(path, p);
      if (width > 0) {
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = line;
        canvas.drawPath(path, p);
      }
    }

    Path shape(List<double> pts) {
      final path = Path()..moveTo(pts[0], pts[1]);
      for (int i = 2; i < pts.length; i += 2) {
        path.lineTo(pts[i], pts[i + 1]);
      }
      return path..close();
    }

    void poly(
      List<double> pts,
      Color color, [
      double stroke = 0,
      Color edge = outline,
    ]) => fill(shape(pts), color, stroke, edge);
    void circle(
      double x,
      double y,
      double r,
      Color color, [
      double stroke = 0,
      Color edge = outline,
    ]) => fill(
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      color,
      stroke,
      edge,
    );
    void box(
      double x,
      double y,
      double w,
      double h,
      double r,
      Color color, [
      double stroke = 0,
      Color edge = outline,
    ]) => fill(
      Path()..addRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      ),
      color,
      stroke,
      edge,
    );
    void line(
      double x,
      double y,
      double u,
      double v,
      double width,
      Color color,
    ) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color;
      canvas.drawLine(Offset(x, y), Offset(u, v), p);
    }

    switch (kind) {
      case 'rose':
      case 'logo':
        final rose = kind == 'rose';
        if (rose) circle(24, 24, 18, const Color(0xafefdeb2), 1, deep);
        circle(24, 24, 16, Colors.transparent, .9, rose ? deep : gold);
        circle(24, 24, 13, Colors.transparent, .45, rose ? deep : gold);
        canvas.save();
        canvas.translate(24, 24);
        for (var i = 0; i < 32; i++) {
          line(0, 16, 0, i.isEven ? 18 : 17, .5, rose ? deep : gold);
          canvas.rotate(math.pi / 16);
        }
        canvas.rotate(math.pi / 4);
        for (var i = 0; i < 4; i++) {
          poly([0, -19, 3, 0, -3, 0], rose ? deep : gold);
          canvas.rotate(math.pi / 2);
        }
        canvas.rotate(-math.pi / 4);
        for (var i = 0; i < 4; i++) {
          poly(
            [0, -23, 5, 0, -5, 0],
            rose ? deep : gold,
            .8,
            rose ? deep : gold,
          );
          poly([
            0,
            -21,
            0,
            0,
            -4,
            0,
          ], rose ? (i == 0 ? const Color(0xffc85634) : pale) : deep);
          canvas.rotate(math.pi / 2);
        }
        canvas.restore();
        circle(24, 24, 4, deep, 1.2, gold);
        poly([24, 21, 26, 24, 24, 27, 22, 24], gold);
      case 'c':
        const ochre = Color(0xffa9571d),
            sun = Color(0xffffc849),
            dark = Color(0xff522e20);
        box(4, 10, 40, 30, 5, ochre, 3);
        box(6, 12, 36, 10, 3, Color(0xffd9842d));
        line(8, 16, 40, 16, 2, const Color(0xfff6a338));
        box(5, 24, 38, 13, 1, ochre);
        box(5, 34, 38, 5, 1, sun, 1.7, dark);
        for (double x in [9, 34]) {
          box(x, 11, 5, 26, 1, sun, 1.7, dark);
          line(x + 1, 13, x + 1, 19, 1, pale);
        }
        box(4, 21, 40, 5, 1, sun, 2, dark);
        box(19, 20, 10, 11, 1, Color(0xffffdb65), 2, dark);
        circle(24, 24, 1.65, outline);
        line(24, 24, 24, 27, 1.9, outline);
        line(10, 12, 38, 12, 1.5, pale);
      case 's':
        const cyan = Color(0xff49eaff), blue = Color(0xff157ba1);
        poly(
          [
            3,
            39,
            7,
            33,
            9,
            21,
            14,
            16,
            16,
            9,
            21,
            10,
            24,
            4,
            27,
            10,
            32,
            9,
            34,
            16,
            39,
            21,
            41,
            33,
            45,
            39,
          ],
          blue,
          3,
        );
        poly([
          8,
          35,
          13,
          22,
          17,
          19,
          18,
          32,
          30,
          32,
          31,
          19,
          35,
          22,
          40,
          35,
        ], cyan);
        poly([14, 38, 16, 26, 24, 19, 32, 26, 34, 38], outline, 1.6, cyan);
        poly([20, 37, 20, 28, 24, 24, 28, 28, 28, 37], cyan);
        poly([24, 9, 29, 14, 24, 19, 19, 14], pale, 2, outline);
        line(7, 38, 41, 38, 2.4, cyan);
        line(9, 42, 39, 42, 2.3, outline);

      case 'scarf':
        poly(
          [12, 22, 8, 31, 2, 40, 11, 37, 12, 45, 20, 27],
          const Color(0xffda664d),
          2,
        );
        fill(
          Path()
            ..moveTo(5, 29)
            ..quadraticBezierTo(8, 4, 26, 7)
            ..quadraticBezierTo(41, 9, 43, 28)
            ..close(),
          const Color(0xff9cd2c3),
          2.5,
        );
        poly(
          [5, 24, 17, 20, 30, 20, 43, 24, 43, 33, 31, 30, 16, 30, 5, 33],
          const Color(0xff4e9d9b),
          2.5,
        );
        line(10, 26, 20, 24, 2, pale);
        line(38, 26, 28, 24, 2, pale);
        poly([24, 19, 30, 25, 24, 31, 18, 25], gold, 1);
        circle(24, 25, 2, deep);
      case 'hood':
        poly(
          [4, 37, 10, 29, 10, 18, 16, 9, 27, 4, 39, 14, 39, 29, 44, 38, 24, 44],
          const Color(0xff7d95b1),
          2.5,
        );
        poly([13, 31, 13, 20, 24, 12, 35, 20, 35, 31, 24, 37], deep, 2, gold);
        poly(
          [12, 26, 24, 30, 36, 26, 33, 34, 25, 40, 15, 35],
          const Color(0xffd57468),
          1.8,
        );
        line(20, 18, 28, 18, 1.8, pale);
        line(19, 22, 29, 22, 1.8, pale);
      case 'helmet':
        poly(
          [
            10,
            36,
            8,
            16,
            15,
            8,
            24,
            6,
            33,
            8,
            40,
            16,
            38,
            36,
            28,
            43,
            28,
            25,
            20,
            25,
            20,
            43,
          ],
          const Color(0xffacbdc8),
          2.5,
        );
        poly([
          10,
          18,
          21,
          20,
          24,
          16,
          27,
          20,
          38,
          18,
          36,
          25,
          27,
          28,
          24,
          36,
          21,
          28,
          12,
          25,
        ], outline);
        poly([21, 6, 24, 2, 27, 6, 26, 19, 24, 27, 22, 19], gold, 1);
        line(14, 29, 16, 36, 2, pale);
        line(34, 29, 32, 36, 2, pale);
        line(11, 15, 17, 11, 2, pale);
      case 'feather':
        poly(
          [
            8,
            37,
            7,
            26,
            13,
            17,
            15,
            22,
            16,
            14,
            26,
            8,
            40,
            4,
            39,
            16,
            33,
            19,
            38,
            19,
            33,
            28,
            23,
            35,
          ],
          pale,
          2,
        );
        poly([9, 36, 28, 24, 23, 31, 28, 31, 23, 35], const Color(0xff51afb1));
        line(6, 43, 33, 12, 2.4, deep);
        line(12, 39, 6, 34, 3, gold);
      case 'mask':
        poly(
          [5, 11, 18, 14, 24, 19, 31, 14, 43, 11, 40, 28, 24, 42, 8, 28],
          const Color(0xffd38891),
          2.2,
        );
        poly([11, 20, 21, 24, 18, 29, 11, 26], deep);
        poly([37, 20, 27, 24, 30, 29, 37, 26], deep);
        poly([24, 23, 27, 31, 24, 35, 21, 31], gold);
      case 'circlet':
        poly(
          [4, 12, 15, 18, 24, 15, 33, 18, 44, 12, 40, 25, 24, 34, 8, 25],
          gold,
          2,
        );
        poly([24, 13, 32, 24, 24, 37, 16, 24], const Color(0xff7fe7ef), 2);
        poly([24, 17, 21, 24, 24, 30, 26, 22], pale);
      case 'azure':
      case 'forest':
      case 'a':
        final violet =
            kind == 'a'
                ? const Color(0xffb482ec)
                : kind == 'azure'
                ? const Color(0xff58bce1)
                : const Color(0xff82be77);
        const light = Color(0xfff8efdd);
        poly(
          [
            16,
            7,
            20,
            8,
            24,
            11,
            28,
            8,
            32,
            7,
            39,
            11,
            45,
            20,
            37,
            25,
            34,
            21,
            35,
            31,
            39,
            39,
            31,
            42,
            24,
            39,
            17,
            42,
            9,
            39,
            13,
            31,
            14,
            21,
            11,
            25,
            3,
            20,
            9,
            11,
          ],
          violet,
          3,
        );
        poly([16, 7, 24, 11, 32, 7, 29, 14, 24, 19, 19, 14], light, 2);
        poly([16, 37, 21, 31, 29, 31, 34, 39, 24, 36], const Color(0x660c2932));
        line(14, 29, 34, 29, 4, outline);
        box(21, 27, 6, 5, .5, gold, 1.3);
        line(13, 11, 7, 19, 2, light);
        line(35, 11, 41, 19, 2, light);
        poly([24, 18, 27, 22, 24, 26, 21, 22], pale);
      case 'k':
        poly(
          [
            24,
            42,
            9,
            35,
            5,
            20,
            19,
            23,
            13,
            12,
            25,
            5,
            36,
            13,
            30,
            22,
            43,
            19,
            39,
            34,
          ],
          const Color(0xffb6db55),
          3,
        );
        circle(17, 29, 2.4, deep);
        circle(31, 29, 2.4, deep);
        poly([24, 24, 29, 34, 19, 34], const Color(0xff688b33), 1.5);
      case 't':
        poly(
          [
            13,
            43,
            19,
            34,
            18,
            18,
            12,
            13,
            11,
            6,
            18,
            9,
            24,
            5,
            30,
            9,
            37,
            6,
            36,
            13,
            30,
            18,
            29,
            34,
            35,
            43,
          ],
          gold,
          3,
        );
        line(24, 38, 24, 19, 3, deep);
        circle(24, 12, 4, teal);
      case 'castle':
        final path = shape([
          2,
          42,
          4,
          29,
          2,
          29,
          7,
          19,
          12,
          29,
          10,
          29,
          10,
          33,
          14,
          30,
          14,
          19,
          12,
          19,
          16,
          9,
          20,
          19,
          18,
          19,
          18,
          22,
          21,
          20,
          21,
          12,
          19,
          12,
          24,
          1,
          29,
          12,
          27,
          12,
          27,
          20,
          31,
          23,
          31,
          17,
          29,
          17,
          34,
          8,
          39,
          17,
          37,
          17,
          37,
          32,
          39,
          32,
          39,
          27,
          37,
          27,
          42,
          18,
          47,
          27,
          45,
          27,
          46,
          42,
        ]);
        fill(path, pale, 2.8, pale);
        fill(path, deep, 1);
        for (double x in [7, 16, 24, 34, 42]) {
          line(x, 35, x, 32, 1.2, gold);
        }
        line(24, 15, 24, 18, 1.5, gold);
        line(24, 42, 24, 37, 4, pale);
      case 'l':
        poly([8, 24, 8, 41, 40, 41, 40, 24, 24, 10], pale, 3);
        poly([2, 25, 24, 5, 46, 25, 39, 26, 24, 14, 9, 26], gold, 2);
        box(20, 29, 8, 12, 1, deep);
      case 'map':
        poly(
          [4, 10, 17, 5, 31, 10, 44, 5, 44, 37, 31, 43, 17, 37, 4, 43],
          gold,
          2,
        );
        line(17, 6, 17, 36, 2, deep);
        line(31, 10, 31, 41, 2, deep);
        circle(25, 23, 4, teal);
    }
  }
}
