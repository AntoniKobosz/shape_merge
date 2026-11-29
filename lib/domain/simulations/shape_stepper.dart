import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/shape_entity.dart';

/// Jeden krok symulacji: przesuwa figury o prędkość * dt i odbija je od ścian.
List<ShapeEntity> stepShapes(List<ShapeEntity> shapes, double dt) => [
      for (final shape in shapes) _stepOne(shape, dt),
    ];

ShapeEntity _stepOne(ShapeEntity s, double dt) {
  final r = s.level.radius;
  var x = s.x + s.vx * dt;
  var y = s.y + s.vy * dt;
  var vx = s.vx;
  var vy = s.vy;

  if (x < r) {
    x = r;
    vx = vx.abs();
  } else if (x > GameConstants.worldWidth - r) {
    x = GameConstants.worldWidth - r;
    vx = -vx.abs();
  }

  if (y < r) {
    y = r;
    vy = vy.abs();
  } else if (y > GameConstants.worldHeight - r) {
    y = GameConstants.worldHeight - r;
    vy = -vy.abs();
  }

  return s.copyWith(x: x, y: y, vx: vx, vy: vy);
}
