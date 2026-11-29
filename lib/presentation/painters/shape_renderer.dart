import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/shape_entity.dart';
import 'package:shape_merge/presentation/painters/shape_palette.dart';

/// Rysuje jedną figurę: zagnieżdżone, obracające się wielokąty.
abstract final class ShapeRenderer {
  static const double _goldenAngle = 2.399963229728653;

  /// [time] to czas w sekundach. Faza początkowa zależy od id figury,
  /// więc figury nie obracają się synchronicznie.
  static void paint(Canvas canvas, ShapeEntity shape, double time) {
    final level = shape.level;
    final phase = shape.id * _goldenAngle;

    canvas.save();
    canvas.translate(shape.x, shape.y);

    for (var ring = 0; ring < level.ringCount; ring++) {
      final sides = level.sidesOfRing(ring);
      final radius =
          level.radius * math.pow(GameConstants.ringRadiusFactor, ring);
      final omega =
          GameConstants.baseAngularSpeed *
          math.pow(GameConstants.ringSpeedFactor, ring);
      final direction = (GameConstants.alternateRingDirection && ring.isOdd)
          ? -1.0
          : 1.0;
      final rotation = phase + ring * 0.5 + direction * omega * time;

      final path = _polygon(sides, radius, rotation);
      final color = ShapePalette.forSides(sides, depth: ring);
      final alpha =
          GameConstants.shapeAlpha * math.exp(-0.5 * (level.ringCount- 1 - ring));

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: alpha),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    canvas.restore();
  }

  static Path _polygon(int sides, double radius, double rotation) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final angle = rotation + 2 * math.pi * i / sides;
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}
