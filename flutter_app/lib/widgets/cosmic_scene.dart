import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../scene/math3d.dart';

const kBg = Color(0xFF080B12);
const kCyan = Color(0xFF00E5FF);
const kPurple = Color(0xFF8B5CF6);
const kWhite = Color(0xFFFFFFFF);

/// Simplified coastline outlines as [longitude, latitude] degrees.
const List<List<Offset>> kContinents = [
  [
    Offset(-168, 65), Offset(-155, 71), Offset(-140, 70), Offset(-125, 70),
    Offset(-110, 68), Offset(-95, 68), Offset(-82, 63), Offset(-78, 55),
    Offset(-65, 50), Offset(-55, 47), Offset(-60, 43), Offset(-70, 41),
    Offset(-75, 35), Offset(-81, 25), Offset(-83, 29), Offset(-90, 29),
    Offset(-97, 26), Offset(-97, 18), Offset(-88, 16), Offset(-83, 10),
    Offset(-78, 8), Offset(-82, 15), Offset(-92, 15), Offset(-105, 20),
    Offset(-110, 24), Offset(-117, 32), Offset(-124, 40), Offset(-125, 49),
    Offset(-135, 57), Offset(-150, 60), Offset(-165, 60),
  ],
  [
    Offset(-78, 9), Offset(-70, 12), Offset(-60, 10), Offset(-50, 2),
    Offset(-35, -6), Offset(-38, -15), Offset(-43, -23), Offset(-48, -28),
    Offset(-55, -35), Offset(-63, -42), Offset(-68, -55), Offset(-74, -52),
    Offset(-73, -40), Offset(-71, -30), Offset(-70, -18), Offset(-76, -14),
    Offset(-81, -5), Offset(-80, 3),
  ],
  [
    Offset(-17, 15), Offset(-10, 30), Offset(0, 35), Offset(10, 37),
    Offset(20, 32), Offset(32, 31), Offset(35, 25), Offset(43, 12),
    Offset(51, 11), Offset(41, -2), Offset(40, -15), Offset(35, -24),
    Offset(25, -34), Offset(18, -34), Offset(12, -18), Offset(9, -2),
    Offset(3, 5), Offset(-8, 5), Offset(-16, 12),
  ],
  [
    Offset(-10, 36), Offset(-9, 43), Offset(-2, 43), Offset(-5, 48),
    Offset(2, 51), Offset(8, 54), Offset(10, 57), Offset(5, 60),
    Offset(12, 65), Offset(20, 70), Offset(30, 70), Offset(40, 65),
    Offset(45, 55), Offset(40, 45), Offset(30, 41), Offset(24, 38),
    Offset(16, 40), Offset(12, 44), Offset(5, 43), Offset(-2, 37),
  ],
  [
    Offset(40, 65), Offset(55, 70), Offset(75, 73), Offset(95, 75),
    Offset(115, 73), Offset(140, 70), Offset(165, 68), Offset(175, 65),
    Offset(160, 60), Offset(142, 54), Offset(135, 43), Offset(128, 38),
    Offset(122, 31), Offset(120, 22), Offset(110, 20), Offset(105, 10),
    Offset(100, 5), Offset(95, 15), Offset(88, 22), Offset(80, 8),
    Offset(72, 20), Offset(65, 25), Offset(58, 25), Offset(50, 30),
    Offset(45, 38), Offset(40, 45), Offset(45, 55),
  ],
  [
    Offset(113, -22), Offset(122, -17), Offset(131, -12), Offset(142, -11),
    Offset(153, -25), Offset(150, -37), Offset(140, -38), Offset(130, -32),
    Offset(115, -34),
  ],
  [
    Offset(-52, 60), Offset(-42, 60), Offset(-20, 70), Offset(-22, 82),
    Offset(-45, 83), Offset(-60, 76), Offset(-55, 66),
  ],
];

const List<Offset> kCities = [
  Offset(-74, 40.7), Offset(-118, 34), Offset(-87, 41.8), Offset(-99, 19.4),
  Offset(-46.6, -23.5), Offset(-0.1, 51.5), Offset(2.3, 48.8),
  Offset(13.4, 52.5), Offset(37.6, 55.7), Offset(31.2, 30), Offset(3.4, 6.5),
  Offset(55.3, 25.2), Offset(77.2, 28.6), Offset(103.8, 1.3),
  Offset(116.4, 39.9), Offset(121.5, 31.2), Offset(139.7, 35.7),
  Offset(151.2, -33.8), Offset(18.4, -33.9),
];

class _Star {
  final Vec3 pos;
  final double phase;
  final double size;
  const _Star(this.pos, this.phase, this.size);
}

class _Floater {
  final Vec3 base;
  final double phase;
  final double speed;
  final double scale;
  final bool isCube;
  final Color color;
  const _Floater(this.base, this.phase, this.speed, this.scale, this.isCube, this.color);
}

/// Interactive 3D Hello World scene rendered entirely in Dart (works on all platforms).
class CosmicScenePainter extends CustomPainter {
  final double time;
  final double yaw;
  final double pitch;
  final double pulse;

  CosmicScenePainter({
    required this.time,
    required this.yaw,
    required this.pitch,
    required this.pulse,
  });

  static const double _tilt = 0.408; // 23.4 deg axial tilt
  static const _cubeVertices = [
    Vec3(-1, -1, -1), Vec3(1, -1, -1), Vec3(1, 1, -1), Vec3(-1, 1, -1),
    Vec3(-1, -1, 1), Vec3(1, -1, 1), Vec3(1, 1, 1), Vec3(-1, 1, 1),
  ];
  static const _cubeEdges = [
    [0, 1], [1, 2], [2, 3], [3, 0],
    [4, 5], [5, 6], [6, 7], [7, 4],
    [0, 4], [1, 5], [2, 6], [3, 7],
  ];
  static const _cubeFaces = [
    [0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4],
    [2, 3, 7, 6], [1, 2, 6, 5], [0, 3, 7, 4],
  ];

  final List<_Star> _stars = _buildStars();
  final List<_Floater> _floaters = _buildFloaters();

  static List<_Star> _buildStars() {
    final rand = math.Random(42);
    return List.generate(170, (_) {
      final r = 7.0 + rand.nextDouble() * 14.0;
      final theta = rand.nextDouble() * math.pi * 2;
      final phi = math.acos(2 * rand.nextDouble() - 1);
      return _Star(
        Vec3(
          r * math.sin(phi) * math.cos(theta),
          r * math.sin(phi) * math.sin(theta),
          r * math.cos(phi),
        ),
        rand.nextDouble() * math.pi * 2,
        0.7 + rand.nextDouble() * 1.9,
      );
    });
  }

  static List<_Floater> _buildFloaters() {
    const positions = [
      Vec3(-3.9, 1.9, 0.4), Vec3(3.8, 1.6, -0.5), Vec3(-4.4, -0.9, -0.8),
      Vec3(4.2, -1.3, 0.7), Vec3(-2.6, 2.8, -1.5), Vec3(2.9, -2.5, -0.8),
      Vec3(-3.2, -2.2, 1.2), Vec3(3.5, 2.5, 1.0), Vec3(-5.0, 0.3, -2.0),
      Vec3(5.0, 0.1, -1.8), Vec3(-1.6, -3.1, -1.9), Vec3(1.8, 3.2, -2.1),
    ];
    return List.generate(positions.length, (i) {
      return _Floater(
        positions[i],
        i * 0.9,
        0.35 + (i % 5) * 0.09,
        0.55 + (i % 4) * 0.16,
        i % 3 == 0,
        i % 2 == 0 ? kCyan : kPurple,
      );
    });
  }

  Vec3 _world(Vec3 p) => p.rotateX(pitch * 0.35).rotateY(yaw + math.sin(time * 0.18) * 0.06);

  Vec3 _earthPoint(double lon, double lat, double radius) {
    final la = lat * math.pi / 180;
    final lo = lon * math.pi / 180;
    final p = Vec3(
      radius * math.cos(la) * math.cos(lo),
      radius * math.sin(la),
      radius * math.cos(la) * math.sin(lo),
    ).rotateZ(_tilt).rotateY(time * 0.16);
    return _world(p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cam = Camera3D(size);
    final center = Offset(size.width / 2, size.height / 2 - size.height * 0.02);
    final earthR = cam.radiusAt(0);

    _paintBackground(canvas, size, center, earthR);
    _paintStars(canvas, cam);
    _paintRings(canvas, cam, front: false);
    _paintEarth(canvas, cam, center, earthR);
    _paintRings(canvas, cam, front: true);
    _paintFloaters(canvas, cam);
    _paintText3D(canvas, cam);
  }

  void _paintBackground(Canvas canvas, Size size, Offset center, double earthR) {
    canvas.drawRect(Offset.zero & size, Paint()..color = kBg);

    // Ambient neon gradient clouds
    final cyanGlow = RadialGradient(
      center: const Alignment(-0.45, -0.1),
      radius: 0.75,
      colors: [
        kCyan.withOpacity(0.10 + pulse * 0.08),
        kCyan.withOpacity(0.0),
      ],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = cyanGlow.createShader(Offset.zero & size),
    );
    final purpleGlow = RadialGradient(
      center: const Alignment(0.5, 0.35),
      radius: 0.78,
      colors: [
        kPurple.withOpacity(0.13 + pulse * 0.05),
        kPurple.withOpacity(0.0),
      ],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = purpleGlow.createShader(Offset.zero & size),
    );

    // Outer atmospheric aura around the planet
    final aura = Paint()
      ..shader = RadialGradient(
        colors: [
          kCyan.withOpacity(0.0),
          kCyan.withOpacity(0.02),
          kCyan.withOpacity(0.14 + pulse * 0.16),
          kPurple.withOpacity(0.07),
          kPurple.withOpacity(0.0),
        ],
        stops: const [0.0, 0.55, 0.74, 0.88, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: earthR * 1.65));
    canvas.drawCircle(center, earthR * 1.65, aura);
  }

  void _paintStars(Canvas canvas, Camera3D cam) {
    for (final star in _stars) {
      final p = _world(star.pos.rotateY(time * 0.008));
      final pr = cam.project(p);
      if (pr.x < -10 || pr.x > cam.size.width + 10 || pr.y < -10 || pr.y > cam.size.height + 10) {
        continue;
      }
      final twinkle = 0.45 + 0.55 * math.sin(time * 1.6 + star.phase);
      final radius = (star.size * pr.scale / 120).clamp(0.4, 3.2).toDouble();
      canvas.drawCircle(
        Offset(pr.x, pr.y),
        radius,
        Paint()
          ..color = (star.phase % 2 > 1 ? kCyan : kWhite)
              .withOpacity((0.35 + twinkle * 0.55).clamp(0.0, 1.0).toDouble()),
      );
    }
  }

  void _paintEarth(Canvas canvas, Camera3D cam, Offset center, double earthR) {
    // Planet body
    final body = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: [
          const Color(0xFF11608A),
          const Color(0xFF0A3050),
          const Color(0xFF071A2E),
          const Color(0xFF050F1C),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: earthR));
    canvas.drawCircle(center, earthR, body);

    // Latitude / longitude wireframe
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = kCyan.withOpacity(0.16);

    for (int lat = -75; lat <= 75; lat += 15) {
      _drawSurfaceLine(canvas, cam, gridPaint, (lon) => _earthPoint(lon, lat.toDouble(), 1.625), 6);
    }
    for (int lon = -180; lon < 180; lon += 15) {
      _drawSurfaceLine(canvas, cam, gridPaint, (lat) => _earthPoint(lon.toDouble(), lat, 1.625), 6);
    }

    // Continents
    for (final poly in kContinents) {
      final projected = <Offset>[];
      double zSum = 0;
      for (final coord in poly) {
        final p = _earthPoint(coord.dx, coord.dy, 1.638);
        if (p.z > -0.12) {
          final pr = cam.project(p);
          projected.add(Offset(pr.x, pr.y));
          zSum += p.z;
        }
      }
      if (projected.length < 3 || zSum / projected.length < 0.05) continue;
      final path = Path()..addPolygon(projected, true);
      canvas.drawPath(
        path,
        Paint()..color = kCyan.withOpacity(0.24),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = kCyan.withOpacity(0.72)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // City lights
    for (final city in kCities) {
      final p = _earthPoint(city.dx, city.dy, 1.65);
      if (p.z <= 0.05) continue;
      final pr = cam.project(p);
      final r = (2.2 * pr.scale / 100).clamp(1.2, 3.6).toDouble();
      canvas.drawCircle(
        Offset(pr.x, pr.y),
        r,
        Paint()
          ..color = kWhite.withOpacity(0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Fresnel rim glow
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 + pulse * 2.5
      ..color = kCyan.withOpacity(0.55 + pulse * 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9 + pulse * 8);
    canvas.drawCircle(center, earthR + 1, rim);

    // Subtle purple outer halo
    canvas.drawCircle(
      center,
      earthR * 1.12,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = kPurple.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  void _drawSurfaceLine(
    Canvas canvas,
    Camera3D cam,
    Paint paint,
    Vec3 Function(double) pointAt,
    int steps,
  ) {
    for (int i = 0; i < steps; i++) {
      final a = pointAt(-180 + i * (360 / steps));
      final b = pointAt(-180 + (i + 1) * (360 / steps));
      if (a.z < 0 || b.z < 0) continue;
      final pa = cam.project(a);
      final pb = cam.project(b);
      canvas.drawLine(Offset(pa.x, pa.y), Offset(pb.x, pb.y), paint);
    }
  }

  void _paintRings(Canvas canvas, Camera3D cam, {required bool front}) {
    const specs = [
      (2.35, 1.18, 0.22, 0.28, 0.16, kCyan),
      (2.78, 1.42, -0.30, -0.45, -0.11, kPurple),
      (3.20, 0.82, 0.48, 0.12, 0.08, kCyan),
    ];

    for (int s = 0; s < specs.length; s++) {
      final (radius, rx, ry, rz, speed, color) = specs[s];
      const segments = 110;
      for (int i = 0; i < segments; i++) {
        final a1 = (i / segments) * math.pi * 2;
        final a2 = ((i + 1) / segments) * math.pi * 2;
        Vec3 point(double a) => _world(
              Vec3(radius * math.cos(a), 0, radius * math.sin(a)).rotate(
                rx + math.sin(time * 0.3) * 0.05,
                ry,
                rz + time * speed,
              ),
            );
        final p1 = point(a1);
        final p2 = point(a2);
        final isFront = (p1.z + p2.z) * 0.5 >= 0;
        if (isFront != front) continue;
        final q1 = cam.project(p1);
        final q2 = cam.project(p2);
        final alpha = front ? 0.82 : 0.3;
        canvas.drawLine(
          Offset(q1.x, q1.y),
          Offset(q2.x, q2.y),
          Paint()
            ..color = color.withOpacity(alpha)
            ..strokeWidth = front ? 1.7 : 1.1
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }

      // Orbiting glowing satellite
      if (front && s < 2) {
        final a = time * speed * 4.2;
        final sat = _world(
          Vec3(radius * math.cos(a), 0, radius * math.sin(a)).rotate(
            rx + math.sin(time * 0.3) * 0.05,
            ry,
            rz + time * speed,
          ),
        );
        if (sat.z >= 0) {
          final q = cam.project(sat);
          canvas.drawCircle(
            Offset(q.x, q.y),
            3.2,
            Paint()
              ..color = kWhite
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
        }
      }
    }
  }

  void _paintFloaters(Canvas canvas, Camera3D cam) {
    for (final item in _floaters) {
      final pos = Vec3(
        item.base.x + math.cos(time * item.speed * 0.7 + item.phase) * 0.09,
        item.base.y + math.sin(time * item.speed + item.phase) * 0.24,
        item.base.z,
      );
      final center = cam.project(_world(pos));
      final radius = (item.scale * center.scale * 0.24).clamp(7.0, 42.0).toDouble();

      if (!item.isCube) {
        // Glowing 3D sphere
        final orb = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            radius: 0.85,
            colors: [
              kWhite.withOpacity(0.95),
              item.color.withOpacity(0.85),
              const Color(0xFF1A1140).withOpacity(0.9),
            ],
          ).createShader(Rect.fromCircle(center: Offset(center.x, center.y), radius: radius));
        canvas.drawCircle(Offset(center.x, center.y), radius, orb);
        canvas.drawCircle(
          Offset(center.x, center.y),
          radius * 1.35,
          Paint()
            ..color = item.color.withOpacity(0.12)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
        continue;
      }

      // Rotating 3D cube with shaded faces and neon edges
      final rx = time * (0.25 + item.phase * 0.02);
      final ry = time * (0.32 + item.speed * 0.2);
      final rz = time * 0.12;
      final verts = _cubeVertices.map((v) {
        final rotated = _world(v.rotate(rx, ry, rz) * (item.scale * 0.24) + pos);
        return cam.project(rotated);
      }).toList();

      final faces = <(double, List<int>)>[];
      for (final face in _cubeFaces) {
        final z = face.map((i) => verts[i].z).reduce((a, b) => a + b) / 4;
        faces.add((z, face));
      }
      faces.sort((a, b) => a.$1.compareTo(b.$1));

      for (final (_, face) in faces) {
        final path = Path()..addPolygon(face.map((i) => Offset(verts[i].x, verts[i].y)).toList(), true);
        canvas.drawPath(
          path,
          Paint()
            ..color = item.color.withOpacity(0.16)
            ..style = PaintingStyle.fill,
        );
      }
      final edgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = item.color.withOpacity(0.92)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      for (final edge in _cubeEdges) {
        canvas.drawLine(
          Offset(verts[edge[0]].x, verts[edge[0]].y),
          Offset(verts[edge[1]].x, verts[edge[1]].y),
          edgePaint,
        );
      }
    }
  }

  void _paintText3D(Canvas canvas, Camera3D cam) {
    const text = 'HELLO WORLD';
    final sway = math.sin(time * 0.45) * 0.15;
    for (int i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == ' ') continue;
      final angle = (i - (text.length - 1) / 2) * 0.19 + sway;
      final point = Vec3(
        math.sin(angle) * 2.9,
        -2.15 + math.cos(angle) * 0.12 + math.sin(time * 0.9) * 0.06,
        math.cos(angle) * 2.9 - 1.25,
      ).rotateX(pitch * 0.3).rotateY(yaw);
      final pr = cam.project(point);
      final fontSize = (pr.scale * 0.27).clamp(10.0, 44.0).toDouble();
      final alpha = (0.35 + ((pr.z + 3.5) / 7).clamp(0.0, 0.65).toDouble()).clamp(0.2, 1.0).toDouble();
      final color = i < 5 ? kCyan : kPurple;

      final painter = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: color.withOpacity(alpha),
            shadows: [
              Shadow(color: color.withOpacity(0.85 * alpha), blurRadius: 12),
              Shadow(color: kWhite.withOpacity(0.4 * alpha), blurRadius: 4),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(pr.x - painter.width / 2, pr.y - painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

/// Interactive host widget with drag-to-rotate inertia.
class CosmicScene extends StatefulWidget {
  const CosmicScene({super.key});

  @override
  State<CosmicScene> createState() => CosmicSceneState();
}

class CosmicSceneState extends State<CosmicScene> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _yaw = 0;
  double _pitch = 0.12;
  double _velYaw = 0;
  double _velPitch = 0;
  Offset? _lastPointer;
  double _pulse = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(hours: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void triggerPulse() {
    _pulse = 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_lastPointer == null) {
          _yaw += _velYaw;
          _pitch = (_pitch + _velPitch).clamp(-0.65, 0.65).toDouble();
          _velYaw *= 0.94;
          _velPitch *= 0.94;
        }
        _pulse *= 0.95;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _lastPointer = details.globalPosition;
            _velYaw = 0;
            _velPitch = 0;
          },
          onPanUpdate: (details) {
            final delta = details.globalPosition - (_lastPointer ?? details.globalPosition);
            _lastPointer = details.globalPosition;
            _yaw += delta.dx * 0.006;
            _pitch = (_pitch + delta.dy * 0.004).clamp(-0.65, 0.65).toDouble();
            _velYaw = delta.dx * 0.0009;
            _velPitch = delta.dy * 0.0006;
          },
          onPanEnd: (_) => _lastPointer = null,
          onPanCancel: () => _lastPointer = null,
          child: CustomPaint(
            size: Size.infinite,
            painter: CosmicScenePainter(
              time: _controller.lastElapsedDuration?.inMicroseconds != null
                  ? _controller.lastElapsedDuration!.inMicroseconds / 1e6
                  : 0,
              yaw: _yaw,
              pitch: _pitch,
              pulse: _pulse,
            ),
          ),
        );
      },
    );
  }
}
