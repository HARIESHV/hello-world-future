import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Compact 3D vector + perspective projection helpers for the Flutter scene.
class Vec3 {
  final double x;
  final double y;
  final double z;

  const Vec3(this.x, this.y, this.z);

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);

  Vec3 rotateX(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return Vec3(x, y * c - z * s, y * s + z * c);
  }

  Vec3 rotateY(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return Vec3(x * c + z * s, y, -x * s + z * c);
  }

  Vec3 rotateZ(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return Vec3(x * c - y * s, x * s + y * c, z);
  }

  Vec3 rotate(double rx, double ry, double rz) =>
      rotateX(rx).rotateY(ry).rotateZ(rz);
}

class Projected {
  final double x;
  final double y;
  final double z;
  final double scale;

  const Projected(this.x, this.y, this.z, this.scale);
}

class Camera3D {
  final Size size;
  final double distance;
  final double focal;

  Camera3D(Size size)
      : size = size,
        distance = size.width < size.height ? 7.4 : 6.4,
        focal = math.min(size.width, size.height) * 1.15;

  Projected project(Vec3 p) {
    final viewZ = math.max(distance - p.z, 0.4);
    final scale = focal / viewZ;
    return Projected(
      size.width / 2 + p.x * scale,
      size.height / 2 - p.y * scale - size.height * 0.02,
      p.z,
      scale,
    );
  }

  double radiusAt(double z) => (focal / math.max(distance - z, 0.4)) * 1.62;
}
