part of 'atelier.dart';

/// The illustration and tap regions share a 400-unit square. Shapes are
/// layered back to front so the outdoor view can move behind the sash.
class RoomPainter extends CustomPainter {
  const RoomPainter(
      {this.sky = 0,
      this.light = false,
      this.awake = false,
      this.playing = false,
      this.t = 0,
      this.level = 1});
  final int sky, level;
  final bool light, awake, playing;
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 400, size.height / 400);
    final night = sky == 2;
    final sunset = sky == 1;
    final rng = math.Random(76);
    const cream = 0xfffff6df,
        ink = 0xff372f3a,
        gold = 0xffffbd56,
        wood = 0xffa85d39,
        dark = 0xff743e32,
        teal = 0xff176768,
        mint = 0xff5fb4a2,
        clay = 0xffd65a43;
    void box(double x, double y, double w, double h, int color,
        [double r = 0]) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          Paint()..color = Color(color));
    }

    void gradient(double x, double y, double w, double h, int start, int end) {
      final rect = Rect.fromLTWH(x, y, w, h);
      c.drawRect(
          rect,
          Paint()
            ..shader = LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(start), Color(end)]).createShader(rect));
    }

    void oval(double x, double y, double w, double h, int col,
        [double angle = 0]) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Paint()..color = Color(col));
      c.restore();
    }

    void poly(List<double> pts, int col) {
      c.drawPath(
          Path()
            ..addPolygon([
              for (int i = 0; i < pts.length; i += 2) Offset(pts[i], pts[i + 1])
            ], true),
          Paint()..color = Color(col));
    }

    void stroke(Path p, int color, double width) {
      c.drawPath(
          p,
          Paint()
            ..color = Color(color)
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke);
    }

    void line(double x, double y, double u, double v, int col, double w) =>
        stroke(
            Path()
              ..moveTo(x, y)
              ..lineTo(u, v),
            col,
            w);
    void curve(double x, double y, double a, double b, double u, double v,
            int col, double w) =>
        stroke(
            Path()
              ..moveTo(x, y)
              ..quadraticBezierTo(a, b, u, v),
            col,
            w);
    void star(double x, double y, double r, int color) {
      c.drawPath(
          Path()
            ..addPolygon([
              for (int i = 0; i < 10; i++)
                Offset(x, y) +
                    Offset.fromDirection(
                        math.pi * i / 5 - math.pi / 2, r * (i.isEven ? 1 : .48))
            ], true),
          Paint()..color = Color(color));
    }

    void glow(double x, double y, double r, int color) {
      c.drawCircle(
          Offset(x, y),
          r,
          Paint()
            ..shader = RadialGradient(colors: [
              Color(color),
              Color(color).withValues(alpha: 0)
            ]).createShader(Rect.fromCircle(center: Offset(x, y), radius: r)));
    }

    gradient(
        0,
        0,
        400,
        400,
        night ? 0xff59637b : 0xffffe9be,
        night
            ? 0xff27344b
            : sunset
                ? 0xffcb7861
                : 0xffdaa076);
    for (double i = 0; i < 400; i += 18) {
      box(i, 0, 1, 285, 0x1078463b);
    }
    // Window, distant hills and a lake.
    box(25, 28, 172, 187, 0x33723926, 7);
    box(19, 22, 172, 187, dark, 5);
    box(22, 24, 166, 181, cream, 3);
    c.save();
    c.clipRect(const Rect.fromLTWH(30, 32, 150, 164));
    gradient(
        30,
        32,
        150,
        164,
        night
            ? 0xff202450
            : sunset
                ? 0xffdb6577
                : 0xff70c4d6,
        night
            ? 0xffb3a3d9
            : sunset
                ? 0xffffdb8b
                : 0xfffef1bc);
    final sunY = night
        ? 63.0
        : sunset
            ? 107.0
            : 71.0;
    glow(77, sunY, 49, 0xaaffecac);
    oval(77, sunY, 32, 32, night ? cream : 0xffffed9c);
    if (night) {
      oval(83, sunY - 5, 26, 26, 0xff444574);
      for (int i = 0; i < 25; i++) {
        oval(35 + rng.nextDouble() * 140, 37 + rng.nextDouble() * 67, 1.5, 1.5,
            cream);
      }
    } else {
      for (final (x, y) in [(116.0, 77.0), (33.0, 96.0), (152.0, 48.0)]) {
        for (int j = 0; j < 3; j++) {
          oval(x + 8 * j + 14 * t, y - (j == 1 ? 4 : 0), 29, 9, 0xbffffbdb);
        }
      }
    }
    poly(
        [
          23,
          143,
          25,
          95,
          48,
          117,
          84,
          90,
          110,
          122,
          145,
          82,
          184,
          123,
          184,
          162
        ],
        night
            ? 0xff51597c
            : sunset
                ? 0xffb46167
                : 0xff71a6a2);
    poly([127, 102, 145, 82, 162, 100, 149, 94, 145, 98, 141, 94], 0xbff6f6eb);
    poly(
        [27, 107, 80, 139, 122, 108, 152, 126, 182, 109, 182, 163, 27, 163],
        night
            ? 0xff293858
            : sunset
                ? 0xff894858
                : 0xff388480);
    gradient(29, 139, 152, 58, night ? 0xff405679 : 0xff88c4b8,
        night ? 0xff1f364e : 0xff358791);
    for (int i = 0; i < 25; i++) {
      final x = 60 + rng.nextDouble() * 34;
      final y = 142 + rng.nextDouble() * 41;
      line(x + 3 * math.sin(t * 10 + i), y, x + 9, y, 0x9affefb0, 1.4);
    }
    for (int i = 0; i < 16; i++) {
      final x = i < 8 ? 26 + i * 5.0 : 185 - (i - 8) * 5.0;
      final h = 16 + rng.nextDouble() * 29;
      poly([x - 9, 169, x, 169 - h, x + 9, 169], 0xff175362);
    }
    for (final i in [0, 1]) {
      final x = 126 + 18 * t + i * 15, y = 58 + i * 8.0;
      final flap = 3 * math.cos(t * 16);
      curve(x - 5, y - flap, x - 1, y - 1, x, y, ink, 1);
      curve(x, y, x + 3, y - 2, x + 6, y - flap, ink, 1);
    }
    poly([30, 32, 63, 32, 32, 160], 0x40ffffff);
    c.restore();
    box(102, 30, 6, 168, cream);
    box(28, 109, 154, 6, cream);
    box(13, 196, 184, 11, cream, 3);
    box(16, 207, 178, 5, wood, 2);
    if (!night) poly([30, 210, 131, 210, 325, 305, 152, 310], 0x54ffebad);
    // Potted trailing plant.
    for (int i = 0; i < 9; i++) {
      final a = -1.25 + i * .31;
      final x = 62 + math.sin(a) * 39,
          y = 176 - math.cos(a) * (i.isEven ? 50 : 31);
      curve(62, 180, 62, y, x, y, 0xff28644c, 2);
      oval(x, y, 15, 30, [0xff347861, 0xff4d9860, 0xff78ad6b][i % 3], a);
      line(x, y, x + math.sin(a) * 11, y - math.cos(a) * 11, 0x7ce0d994, 1);
      if (level >= 2 && i % 3 == 1) {
        for (int j = 0; j < 5; j++) {
          oval(x + 6 * math.cos(j * 1.257), y - 10 + 6 * math.sin(j * 1.257), 8,
              8, cream);
        }
        oval(x, y - 10, 7, 7, gold);
      }
    }
    poly([38, 161, 85, 161, 78, 196, 46, 196], clay);
    box(35, 158, 53, 8, 0xfff69461, 2);
    line(44, 175, 79, 175, cream, 2);
    line(45, 180, 78, 180, cream, 1);
    // Radio, book spines and shelf.
    box(207, 106, 193, 14, 0x3474352c, 2);
    box(205, 99, 195, 10, wood, 2);
    box(206, 98, 194, 4, 0xfff6ba78, 2);
    for (final x in [223.0, 375.0]) {
      poly([x, 109, x + 12, 109, x, 126], dark);
    }
    line(232, 60, 262, 26, ink, 2);
    oval(262, 26, 5, 5, cream);
    box(219, 54, 78, 44, dark, 7);
    box(218, 51, 77, 44, 0xffd2834e, 8);
    box(222, 55, 68, 36, cream, 6);
    oval(241, 73, 30, 30, dark);
    for (double y = 64; y < 84; y += 3) {
      line(232, y, 250, y, 0xffc3845a, 1);
    }
    box(260, 61, 24, 10, ink, 2);
    box(262, 63, 20, 5, playing ? gold : mint, 1);
    box(271, 61, 1, 10, clay);
    for (final x in [266.0, 279.0]) {
      oval(x, 81, 10, 10, wood);
      oval(x, 80, 8, 8, gold);
    }
    if (playing) {
      for (final x in [230.0, 277.0]) {
        final y = 37 - 8 * math.sin(math.pi * t);
        oval(x, y, 8, 5, ink, -.3);
        line(x + 3, y, x + 3, y - 12, ink, 2);
        line(x + 3, y - 12, x + 8, y - 10, ink, 2);
      }
    }
    for (int i = 0; i < 6; i++) {
      final x = 305 + i * 13.0, h = [46.0, 54.0, 49.0, 57.0, 53.0, 39.0][i];
      box(x, 98 - h, 12, h, [teal, clay, cream, 0xff685071, gold, mint][i], 2);
      for (final d in [5.0, 8.0, h - 7]) {
        line(x + 2, 98 - h + d, x + 10, 98 - h + d, i == 2 ? wood : cream, 1);
      }
    }
    if (level >= 3) {
      curve(0, 4, 182, 35, 400, 4, ink, 1);
      for (double x = 12; x < 400; x += 34) {
        final y = 4 + x * (400 - x) * .00039;
        glow(x, y, 13, 0xeeffcb71);
        star(x, y, 5.4, cream);
      }
    }
    // Desk and easel.
    gradient(0, 273, 400, 127, 0xffefb36b, 0xffc37149);
    for (double y = 276; y < 402; y += 23) {
      box(0, y, 400, 1, 0x607e382e);
      for (int j = 0; j < 12; j++) {
        final x = rng.nextDouble() * 400, v = y + 2 + rng.nextDouble() * 19;
        curve(x, v, x + 17, v - 2, x + 34, v, 0x4baf633c, .8);
      }
    }
    oval(215, 292, 191, 21, 0x42713424);
    for (final x in [133.0, 282.0]) {
      line(208, 119, x, 291, dark, 12);
      line(207, 118, x - 1, 289, 0xffce7743, 8);
    }
    box(202, 112, 14, 172, wood, 2);
    box(205, 112, 6, 171, 0xffe79550, 2);
    box(146, 136, 131, 134, 0x6775392e, 2);
    box(143, 133, 131, 130, dark, 2);
    box(141, 130, 131, 130, cream, 2);
    box(149, 138, 119, 119, 0xfffffcf4);
    box(186, 126, 44, 10, wood, 2);
    box(187, 125, 42, 6, 0xffe79550, 2);
    box(129, 259, 155, 11, dark, 2);
    box(129, 258, 155, 6, 0xffe79550, 2);
    if (size.width < 130) {
      poly([162, 222, 192, 184, 206, 201, 231, 166, 256, 222], teal);
      oval(184, 169, 22, 22, gold);
    }
    // Angled lamp.
    oval(354, 282, 66, 12, 0x40723420);
    oval(349, 278, 58, 13, teal);
    oval(349, 275, 50, 10, mint);
    line(351, 274, 369, 201, teal, 7);
    line(369, 201, 322, 161, teal, 7);
    for (final p in [const Offset(369, 201), const Offset(322, 161)]) {
      oval(p.dx, p.dy, 14, 14, teal);
      oval(p.dx, p.dy, 6, 6, gold);
    }
    if (light) {
      poly([293, 178, 337, 198, 309, 299, 179, 287], 0x61fff3aa);
      glow(302, 210, 106, 0xbbffe291);
    }
    oval(311, 189, 19, 19, light ? cream : gold);
    poly([289, 177, 312, 156, 334, 167, 336, 199], teal);
    line(289, 177, 336, 199, light ? gold : mint, 4);
    // Cat sleeping beside the sketchbook.
    oval(78, 312, 124, 18, 0x42783627);
    final lift = awake ? 7.0 : 0.0;
    oval(66, 286, 102, 61, 0xffdf7b3d);
    for (int i = 0; i < 4; i++) {
      curve(37 + i * 11, 261, 32 + i * 11, 269, 38 + i * 11, 276, dark, 3);
    }
    curve(29, 283, 3, 321, 73, 309, dark, 15);
    curve(29, 283, 4, 318, 73, 308, 0xfff99a4a, 12);
    curve(70, 308, 92, 307, 91, 297, cream, 11);
    c.save();
    c.translate(0, -lift);
    poly([70, 277, 67, 248, 90, 262, 107, 262, 128, 248, 125, 283], 0xffe68343);
    poly([72, 266, 71, 255, 82, 264], 0xffedaf94);
    poly([113, 263, 124, 255, 122, 269], 0xffedaf94);
    oval(98, 283, 61, 46, 0xfff49c53);
    for (final x in [86.0, 110.0]) {
      if (awake) {
        oval(x, 281, 6, 8, ink);
        oval(x + 1, 279, 2, 2, cream);
      } else {
        curve(x - 5, 281, x, 286, x + 5, 281, ink, 1.8);
      }
      oval(x, 292, 23, 15, cream);
    }
    poly([94, 287, 102, 287, 98, 291], ink);
    for (final x in [93.0, 98.0, 103.0]) {
      line(x, 262, x, 270, wood, 2);
    }
    for (final s in [-1.0, 1.0]) {
      for (int j = 0; j < 2; j++) {
        line(98 + 20 * s, 289 + j * 4, 98 + 35 * s, 286 + j * 8, ink, .95);
      }
    }
    if (awake) {
      final y = 235 - 9 * math.sin(math.pi * t);
      oval(90, y, 10, 10, clay);
      oval(99, y, 10, 10, clay);
      poly([85, y, 104, y, 94, y + 12], clay);
    }
    c.restore();
    for (final x in [82.0, 112.0]) {
      oval(x, 307, 25, 13, cream);
    }
    // Sketchbook and paint pot.
    if (level >= 5) {
      box(112, 302, 192, 96, teal, 9);
      for (double x = 122; x < 298; x += 11) {
        star(x, 392, 3, gold);
      }
    }
    poly([140, 304, 264, 304, 294, 382, 115, 382], dark);
    poly([141, 300, 264, 300, 292, 378, 115, 378], teal);
    poly([145, 303, 259, 303, 285, 372, 122, 372], cream);
    line(203, 304, 203, 370, 0xffc6845b, 1);
    for (double y = 307; y < 372; y += 7) {
      line(199, y, 207, y, wood, 1.5);
    }
    for (int i = 0; i < 5; i++) {
      oval(166 + 10 * math.cos(i * 1.257), 329 + 10 * math.sin(i * 1.257), 13,
          14, 0xffe77d51);
    }
    oval(166, 329, 10, 10, gold);
    curve(166, 339, 169, 350, 162, 360, teal, 2);
    oval(175, 347, 16, 7, mint, -.3);
    line(223, 314, 258, 361, wood, 6);
    line(222, 313, 257, 360, gold, 4);
    poly([254, 361, 259, 358, 263, 368], ink);
    oval(335, 349, 80, 13, 0x40743926);
    for (int i = 0; i < 6; i++) {
      final x = 304 + i * 13.0, y = 244 + rng.nextDouble() * 33;
      line(334, 324, x, y, [clay, teal, gold, cream, wood, mint][i], 5);
      line(x, y, x + (x - 334) * .04, y - 6, cream, 5);
      oval(x + (x - 334) * .1, y - 11, 6, 12, ink, (334 - x) / 100);
    }
    poly([307, 292, 365, 292, 357, 346, 315, 346], teal);
    box(305, 288, 62, 9, mint, 3);
    oval(336, 345, 42, 8, teal);
    star(336, 320, 14, gold);
    if (night && !light) box(0, 0, 400, 400, 0x22242b74);
    c.restore();
  }

  @override
  bool shouldRepaint(RoomPainter old) =>
      old.sky != sky ||
      old.t != t ||
      old.light != light ||
      old.playing != playing ||
      old.awake != awake ||
      old.level != level;
}
