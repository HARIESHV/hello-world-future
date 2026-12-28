import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;
import '../theme/app_colors.dart';
import 'earth_data.dart';
import 'math3d.dart';

class _Star {
  final Vector3 pos;
  final double phase;
  final double size;
  final bool cyan;
  const _Star(this.pos, this.phase, this.size, this.cyan);
}

class _Floater {
  final Vector3 base;
  final double phase;
  final double speed;
  final double scale;
  final int kind; // 0 = cube, 1 = octahedron, 2 = glowing sphere
  final Color color;
  const _Floater(this.base, this.phase, this.speed, this.scale, this.kind, this.color);
}

/// Interactive 3D Hello World scene rendered with Flutter CustomPainter
/// and vector_math 3D transforms (no WebView, OpenGL plugin, or web tech).
class CosmicPainter extends CustomPainter {
  final double time;
  final double yaw;
  final double pitch;
  final double pulse;
  final double entrance;

  CosmicPainter({
    required this.time,
    required this.yaw,
    required this.pitch,
    required this.pulse,
    required this.entrance,
  });

  static const double _axialTilt = 0.408; // 23.4 deg

  static final List<Vector3> _cubeVertices = <Vector3>[
    Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1),
    Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1),
  ];
  static const List<List<int>> _cubeEdges = <List<int>>[
    <int>[0, 1], <int>[1, 2], <int>[2, 3], <int>[3, 0],
    <int>[4, 5], <int>[5, 6], <int>[6, 7], <int>[7, 4],
    <int>[0, 4], <int>[1, 5], <int>[2, 6], <int>[3, 7],
  ];
  static const List<List<int>> _cubeFaces = <List<int>>[
    <int>[0, 1, 2, 3], <int>[4, 5, 6, 7], <int>[0, 1, 5, 4],
    <int>[2, 3, 7, 6], <int>[1, 2, 6, 5], <int>[0, 3, 7, 4],
  ];
  static final List<Vector3> _octaVertices = <Vector3>[
    Vector3(1.15, 0, 0), Vector3(-1.15, 0, 0),
    Vector3(0, 1.15, 0), Vector3(0, -1.15, 0),
    Vector3(0, 0, 1.15), Vector3(0, 0, -1.15),
  ];
  static const List<List<int>> _octaFaces = <List<int>>[
    <int>[0, 2, 4], <int>[2, 1, 4], <int>[1, 3, 4], <int>[3, 0, 4],
    <int>[2, 0, 5], <int>[1, 2, 5], <int>[3, 1, 5], <int>[0, 3, 5],
  ];

  final List<_Star> _stars = _buildStars();
  final List<_Star> _dust = _buildDust();
  final List<_Floater> _floaters = _buildFloaters();

  static List<_Star> _buildStars() {
    final rand = math.Random(42);
    return List.generate(190, (_) {
      final r = 10.0 + rand.nextDouble() * 14.0;
      final theta = rand.nextDouble() * math.pi * 2;
      final phi = math.acos(2 * rand.nextDouble() - 1);
      return _Star(
        Vector3(
          r * math.sin(phi) * math.cos(theta),
          r * math.sin(phi) * math.sin(theta),
          r * math.cos(phi),
        ),
        rand.nextDouble() * math.pi * 2,
        0.7 + rand.nextDouble() * 2.0,
        rand.nextBool(),
      );
    });
  }

  static List<_Star> _buildDust() {
    final rand = math.Random(137);
    return List.generate(70, (_) {
      final r = 3.0 + rand.nextDouble() * 4.5;
      final theta = rand.nextDouble() * math.pi * 2;
      return _Star(
        Vector3(r * math.cos(theta), (rand.nextDouble() - 0.5) * 5.5, r * math.sin(theta)),
        rand.nextDouble() * math.pi * 2,
        0.8 + rand.nextDouble() * 1.4,
        rand.nextBool(),
      );
    });
  }

  static List<_Floater> _buildFloaters() {
    final positions = <Vector3>[
      Vector3(-3.6, 1.75, 0.5), Vector3(3.5, 1.55, -0.4),
      Vector3(-4.0, -0.8, -0.7), Vector3(3.9, -1.15, 0.6),
      Vector3(-2.35, 2.55, -1.3), Vector3(2.5, -2.25, -0.6),
      Vector3(-2.9, -2.0, 1.0), Vector3(3.1, 2.3, 0.9),
      Vector3(-4.4, 0.25, -1.8), Vector3(4.4, 0.15, -1.6),
    ];
    return List.generate(positions.length, (i) {
      return _Floater(
        positions[i],
        i * 0.9,
        0.35 + (i % 5) * 0.09,
        0.5 + (i % 4) * 0.14,
        i % 3,
        i.isEven ? AppColors.cyan : AppColors.purple,
      );
    });
  }

  Vector3 _toWorld(Vector3 p) =>
      rotateVector(p, rx: pitch * 0.35, ry: yaw + math.sin(time * 0.18) * 0.05);

  Vector3 _earthPoint(double lon, double lat, double radius) {
    final p = rotateVector(
      geoPoint(lon, lat, radius),
      rz: _axialTilt,
      ry: time * 0.16,
    );
    return _toWorld(p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cam = SceneCamera(size, yaw: yaw, pitch: pitch, time: time);
    final center = Offset(size.width / 2, cam.centerY);
    final earthR = cam.radiusAt(0) * (0.55 + entrance * 0.45);

    _paintBackground(canvas, size, center, earthR);
    _paintStars(canvas, cam, _stars, baseRotation: time * 0.008, isDust: false);
    _paintStars(canvas, cam, _dust, baseRotation: -time * 0.025, isDust: true);
    _paintRings(canvas, cam, front: false);
    _paintEarth(canvas, cam, center, earthR);
    _paintRings(canvas, cam, front: true);
    _paintFloaters(canvas, cam);
    _paintOrbitingText(canvas, cam);
  }

  void _paintBackground(Canvas canvas, Size size, Offset center, double earthR) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);

    // Smooth neon gradient backdrop (no panels or borders)
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.45, -0.15),
          radius: 0.85,
          colors: <Color>[
            AppColors.cyan.withOpacity(0.11 + pulse * 0.09),
            AppColors.cyan.withOpacity(0),
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.55, 0.35),
          radius: 0.9,
          colors: <Color>[
            AppColors.purple.withOpacity(0.14 + pulse * 0.06),
            AppColors.purple.withOpacity(0),
          ],
        ).createShader(rect),
    );

    // Atmospheric neon aura around the planet
    canvas.drawCircle(
      center,
      earthR * 1.8,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            AppColors.cyan.withOpacity(0),
            AppColors.cyan.withOpacity(0.025),
            AppColors.cyan.withOpacity(0.14 + pulse * 0.18),
            AppColors.purple.withOpacity(0.08),
            AppColors.purple.withOpacity(0),
          ],
          stops: const <double>[0.0, 0.52, 0.72, 0.88, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: earthR * 1.8)),
    );
  }

  void _paintStars(Canvas canvas, SceneCamera cam, List<_Star> stars,
      {required double baseRotation, required bool isDust}) {
    for (final star in stars) {
      final world = _toWorld(rotateVector(star.pos, ry: baseRotation));
      final pr = cam.project(world);
      if (pr.point.dx < -8 ||
          pr.point.dx > cam.size.width + 8 ||
          pr.point.dy < -8 ||
          pr.point.dy > cam.size.height + 8) {
        continue;
      }
      final twinkle = 0.45 + 0.55 * math.sin(time * (isDust ? 2.2 : 1.5) + star.phase);
      final radius = (star.size * pr.scale / (isDust ? 150 : 190))
          .clamp(0.45, isDust ? 3.0 : 2.8)
          .toDouble();
      final color = star.cyan ? AppColors.cyan : AppColors.white;
      canvas.drawCircle(
        pr.point,
        radius,
        Paint()..color = color.withOpacity((0.3 + twinkle * 0.62).clamp(0, 1).toDouble()),
      );
      if (isDust && twinkle > 0.75) {
        canvas.drawCircle(
          pr.point,
          radius * 3.2,
          Paint()
            ..color = (star.cyan ? AppColors.cyan : AppColors.purple)
                .withOpacity(0.12 * twinkle)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0),
        );
      }
    }
  }

  void _paintEarth(Canvas canvas, SceneCamera cam, Offset center, double earthR) {
    // Planet sphere with neon-lit shading
    canvas.drawCircle(
      center,
      earthR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 0.95,
          colors: <Color>[
            const Color(0xFF166C99),
            const Color(0xFF0A3557),
            const Color(0xFF071B30),
            const Color(0xFF050F1C),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: earthR)),
    );

    // Latitude / longitude wireframe
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = AppColors.cyan.withOpacity(0.17);
    for (int lat = -75; lat <= 75; lat += 15) {
      _drawSurfaceCurve(canvas, cam, gridPaint,
          (lon) => _earthPoint(lon, lat.toDouble(), 1.624), 8);
    }
    for (int lon = -180; lon < 180; lon += 15) {
      _drawSurfaceCurve(canvas, cam, gridPaint,
          (lat) => _earthPoint(lon.toDouble(), lat, 1.624), 8);
    }

    // Glowing continents
    for (final poly in kContinents) {
      final visible = <Offset>[];
      double zSum = 0;
      for (final coord in poly) {
        final p = _earthPoint(coord.dx, coord.dy, 1.638);
        if (p.z > -0.12) {
          visible.add(cam.project(p).point);
          zSum += p.z;
        }
      }
      if (visible.length < 3 || zSum / visible.length < 0.05) continue;
      final path = Path()..addPolygon(visible, true);
      canvas.drawPath(path, Paint()..color = AppColors.cyan.withOpacity(0.26));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = AppColors.cyan.withOpacity(0.78)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }

    // City lights
    for (final city in kCityLights) {
      final p = _earthPoint(city.dx, city.dy, 1.65);
      if (p.z <= 0.06) continue;
      final pr = cam.project(p);
      final r = (2.3 * pr.scale / 100).clamp(1.2, 3.8).toDouble();
      canvas.drawCircle(
        pr.point,
        r,
        Paint()
          ..color = AppColors.white.withOpacity(0.92)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Fresnel neon rim + outer purple halo
    canvas.drawCircle(
      center,
      earthR + 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3 + pulse * 2.6
        ..color = AppColors.cyan.withOpacity(0.62 + pulse * 0.32)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 + pulse * 8),
    );
    canvas.drawCircle(
      center,
      earthR * 1.13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.purple.withOpacity(0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  void _drawSurfaceCurve(Canvas canvas, SceneCamera cam, Paint paint,
      Vector3 Function(double) pointAt, int steps) {
    for (int i = 0; i < steps; i++) {
      final a = pointAt(-180 + i * (360 / steps));
      final b = pointAt(-180 + (i + 1) * (360 / steps));
      if (a.z < 0 || b.z < 0) continue;
      final pa = cam.project(a);
      final pb = cam.project(b);
      canvas.drawLine(pa.point, pb.point, paint);
    }
  }

  void _paintRings(Canvas canvas, SceneCamera cam, {required bool front}) {
    const specs = <(double, double, double, double, double, Color)>[
      (2.32, 1.18, 0.22, 0.28, 0.16, AppColors.cyan),
      (2.74, 1.42, -0.30, -0.45, -0.11, AppColors.purple),
      (3.12, 0.82, 0.48, 0.12, 0.08, AppColors.cyan),
    ];
    const segments = 108;

    for (int s = 0; s < specs.length; s++) {
      final (radius, rx, ry, rz, speed, color) = specs[s];
      Vector3 point(double a) => _toWorld(
            rotateVector(
              Vector3(radius * math.cos(a), 0, radius * math.sin(a)),
              rx: rx + math.sin(time * 0.3) * 0.05,
              ry: ry,
              rz: rz + time * speed,
            ),
          );

      for (int i = 0; i < segments; i++) {
        final p1 = point((i / segments) * math.pi * 2);
        final p2 = point(((i + 1) / segments) * math.pi * 2);
        final isFront = (p1.z + p2.z) * 0.5 >= 0;
        if (isFront != front) continue;
        final q1 = cam.project(p1);
        final q2 = cam.project(p2);
        canvas.drawLine(
          q1.point,
          q2.point,
          Paint()
            ..color = color.withOpacity(front ? 0.84 : 0.28)
            ..strokeWidth = front ? 1.8 : 1.1
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
        );
      }

      // Travelling glowing satellite
      if (front && s < 2) {
        final sat = point(time * speed * 4.2);
        if (sat.z >= 0) {
          final q = cam.project(sat);
          canvas.drawCircle(
            q.point,
            3.4,
            Paint()
              ..color = AppColors.white
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
        }
      }
    }
  }

  void _paintFloaters(Canvas canvas, SceneCamera cam) {
    final entries = <(double, _Floater)>[];
    for (final item in _floaters) {
      final pos = Vector3(
        item.base.x + math.cos(time * item.speed * 0.7 + item.phase) * 0.1,
        item.base.y + math.sin(time * item.speed + item.phase) * 0.24,
        item.base.z,
      );
      entries.add((_toWorld(pos).z, item));
    }
    entries.sort((a, b) => a.$1.compareTo(b.$1));

    for (final (_, item) in entries) {
      final pos = Vector3(
        item.base.x + math.cos(time * item.speed * 0.7 + item.phase) * 0.1,
        item.base.y + math.sin(time * item.speed + item.phase) * 0.24,
        item.base.z,
      );
      final center = cam.project(_toWorld(pos));
      final radius = (item.scale * center.scale * 0.24)
          .clamp(7, 42)
          .toDouble();

      if (item.kind == 2) {
        canvas.drawCircle(
          center.point,
          radius * 1.4,
          Paint()
            ..color = item.color.withOpacity(0.14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
        canvas.drawCircle(
          center.point,
          radius,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.3, -0.3),
              radius: 0.85,
              colors: <Color>[
                AppColors.white.withOpacity(0.95),
                item.color.withOpacity(0.85),
                const Color(0xFF1A1140).withOpacity(0.92),
              ],
            ).createShader(Rect.fromCircle(center: center.point, radius: radius)),
        );
        continue;
      }

      final rx = time * (0.25 + item.phase * 0.02);
      final ry = time * (0.32 + item.speed * 0.2);
      final rz = time * 0.12;
      final half = item.scale * 0.24;

      if (item.kind == 0) {
        final verts = _cubeVertices.map((v) {
          final p = _toWorld(rotateVector(v, rx: rx, ry: ry, rz: rz) * half + pos);
          return cam.project(p);
        }).toList();
        final faces = <(double, List<int>)>[];
        for (final face in _cubeFaces) {
          final z = face.map((i) => verts[i].depth).reduce((a, b) => a + b) / 4;
          faces.add((z, face));
        }
        faces.sort((a, b) => a.$1.compareTo(b.$1));
        for (final (_, face) in faces) {
          final path = Path()
            ..addPolygon(
              face.map((i) => verts[i].point).toList(growable: false),
              true,
            );
          canvas.drawPath(path, Paint()..color = item.color.withOpacity(0.17));
        }
        final edges = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = item.color.withOpacity(0.92)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
        for (final edge in _cubeEdges) {
          canvas.drawLine(verts[edge[0]].point, verts[edge[1]].point, edges);
        }
      } else {
        final verts = _octaVertices.map((v) {
          final p = _toWorld(rotateVector(v, rx: rx, ry: ry, rz: rz) * half + pos);
          return cam.project(p);
        }).toList();
        final faces = <(double, List<int>)>[];
        for (final face in _octaFaces) {
          final z = face.map((i) => verts[i].depth).reduce((a, b) => a + b) / 3;
          faces.add((z, face));
        }
        faces.sort((a, b) => a.$1.compareTo(b.$1));
        for (final (_, face) in faces) {
          final path = Path()
            ..addPolygon(
              face.map((i) => verts[i].point).toList(growable: false),
              true,
            );
          canvas.drawPath(path, Paint()..color = item.color.withOpacity(0.16));
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3
              ..color = item.color.withOpacity(0.85)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
          );
        }
      }
    }
  }

  /// Perspective-projected 3D "HELLO WORLD" orbiting below the Earth.
  void _paintOrbitingText(Canvas canvas, SceneCamera cam) {
    const text = 'HELLO WORLD';
    final sway = math.sin(time * 0.45) * 0.14;
    for (int i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == ' ') continue;
      final angle = (i - (text.length - 1) / 2) * 0.19 + sway;
      final point = _toWorld(
        Vector3(
          math.sin(angle) * 2.65,
          -2.15 + math.cos(angle) * 0.1 + math.sin(time * 0.9) * 0.05,
          math.cos(angle) * 2.65 - 1.1,
        ),
      );
      final pr = cam.project(point);
      final fontSize = (pr.scale * 0.27)
          .clamp(11, 42)
          .toDouble();
      final alpha = (0.35 + ((pr.depth + 3.4) / 6.8).clamp(0, 0.65).toDouble())
          .clamp(0.2, 1.0)
          .toDouble();
      final color = i < 5 ? AppColors.cyan : AppColors.purple;

      final painter = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: color.withOpacity((alpha * entrance).clamp(0.0, 1.0).toDouble()),
            shadows: <Shadow>[
              Shadow(
                color: color.withOpacity((0.85 * alpha).clamp(0.0, 1.0).toDouble()),
                blurRadius: 14,
              ),
              Shadow(
                color: AppColors.white
                    .withOpacity((0.35 * alpha).clamp(0.0, 1.0).toDouble()),
                blurRadius: 5,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(pr.point.dx - painter.width / 2, pr.point.dy - painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
