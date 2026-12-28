import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

/// A 3D point after perspective projection onto the 2D canvas.
class Projected {
  final Offset point;
  /// Positive depth means closer to the viewer.
  final double depth;
  /// Perspective scale factor in pixels per world unit.
  final double scale;

  const Projected(this.point, this.depth, this.scale);
}

/// Applies world rotation and perspective projection using vector_math matrices.
class SceneCamera {
  final Size size;
  final double distance;
  final double focal;
  final double centerY;
  final Matrix4 view;

  SceneCamera(
    this.size, {
    required double yaw,
    required double pitch,
    required double time,
  })  : distance = size.width / size.height < 0.72 ? 8.35 : 7.05,
        focal = math.min(size.width, size.height) *
            (size.width / size.height < 0.72 ? 1.65 : 1.3),
        centerY = size.height * 0.505,
        view = Matrix4.identity()
          ..rotateX(pitch * 0.38)
          ..rotateY(yaw + math.sin(time * 0.18) * 0.05);

  Projected project(Vector3 world) {
    final rotated = view.transform3(world);
    final viewZ = math.max(distance - rotated.z, 0.4);
    final scale = focal / viewZ;
    return Projected(
      Offset(size.width / 2 + rotated.x * scale, centerY - rotated.y * scale),
      rotated.z,
      scale,
    );
  }

  double radiusAt(double z) =>
      (focal / math.max(distance - z, 0.4)) * 1.6;
}

/// Returns a rotated copy of [vector] using a vector_math rotation matrix.
Vector3 rotateVector(
  Vector3 vector, {
  double rx = 0,
  double ry = 0,
  double rz = 0,
}) {
  final matrix = Matrix4.identity()
    ..rotateX(rx)
    ..rotateY(ry)
    ..rotateZ(rz);
  return matrix.transform3(vector);
}

/// Converts equirectangular longitude / latitude (degrees) into a 3D point.
Vector3 geoPoint(double lon, double lat, double radius) {
  final la = lat * math.pi / 180;
  final lo = lon * math.pi / 180;
  return Vector3(
    radius * math.cos(la) * math.cos(lo),
    radius * math.sin(la),
    radius * math.cos(la) * math.sin(lo),
  );
}
