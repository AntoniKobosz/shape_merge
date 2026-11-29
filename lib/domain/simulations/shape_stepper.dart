import 'dart:math' as math;

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/shape_entity.dart';
import 'package:shape_merge/domain/models/shape_level.dart';

class StepResult {
  const StepResult({
    required this.shapes,
    required this.wallHits,
    required this.merges,
  });

  final List<ShapeEntity> shapes;

  /// Poziomy figur, które w tym kroku uderzyły w ścianę (jeden wpis na figurę).
  final List<ShapeLevel> wallHits;

  /// Poziomy figur powstałych ze scalenia w tym kroku.
  final List<ShapeLevel> merges;
}

/// Mutowalna kopia figury na czas jednego kroku.
class _Body {
  _Body(ShapeEntity s)
      : id = s.id,
        level = s.level,
        x = s.x,
        y = s.y,
        vx = s.vx,
        vy = s.vy;

  int id;
  ShapeLevel level;
  double x;
  double y;
  double vx;
  double vy;
  bool removed = false;

  double get radius => level.radius;
  double get mass => radius * radius;

  ShapeEntity toEntity() =>
      ShapeEntity(id: id, level: level, x: x, y: y, vx: vx, vy: vy);
}

/// Jeden krok symulacji: ruch, odbicia od ścian, potem kolizje figur
/// (scalanie dla tych samych poziomów, odbicie dla różnych).
StepResult stepShapes(List<ShapeEntity> shapes, double dt) {
  final bodies = [for (final s in shapes) _Body(s)];
  final wallHits = <ShapeLevel>[];
  final merges = <ShapeLevel>[];

  for (final b in bodies) {
    if (_moveAndBounce(b, dt)) wallHits.add(b.level);
  }

  for (var i = 0; i < bodies.length; i++) {
    final a = bodies[i];
    if (a.removed) continue;

    for (var j = i + 1; j < bodies.length; j++) {
      final b = bodies[j];
      if (b.removed) continue;

      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final minDist = a.radius + b.radius;
      final distSq = dx * dx + dy * dy;
      if (distSq >= minDist * minDist) continue;

      if (a.level == b.level) {
        _merge(a, b);
        merges.add(a.level);
        // `a` jest już inną figurą, w tym kroku nie zderza się z kolejnymi.
        break;
      }
      _bounce(a, b, dx, dy, distSq, minDist);
    }
  }

  return StepResult(
    shapes: [
      for (final b in bodies)
        if (!b.removed) b.toEntity(),
    ],
    wallHits: wallHits,
    merges: merges,
  );
}

/// Przesuwa figurę i odbija od ścian. Zwraca true, jeśli uderzyła w ścianę.
bool _moveAndBounce(_Body b, double dt) {
  final r = b.radius;
  var hit = false;
  b.x += b.vx * dt;
  b.y += b.vy * dt;

  if (b.x < r) {
    b.x = r;
    b.vx = b.vx.abs();
    hit = true;
  } else if (b.x > GameConstants.worldWidth - r) {
    b.x = GameConstants.worldWidth - r;
    b.vx = -b.vx.abs();
    hit = true;
  }

  if (b.y < r) {
    b.y = r;
    b.vy = b.vy.abs();
    hit = true;
  } else if (b.y > GameConstants.worldHeight - r) {
    b.y = GameConstants.worldHeight - r;
    b.vy = -b.vy.abs();
    hit = true;
  }

  return hit;
}

/// Scala [b] w [a]: [a] zostaje, o poziom wyżej, [b] znika.
void _merge(_Body a, _Body b) {
  var vx = (a.vx + b.vx) / 2;
  var vy = (a.vy + b.vy) / 2;

  // Przeciwne prędkości prawie się znoszą, więc nie pozwól figurze stanąć.
  final speed = math.sqrt(vx * vx + vy * vy);
  if (speed < GameConstants.minSpeed) {
    if (speed > 1e-6) {
      final k = GameConstants.minSpeed / speed;
      vx *= k;
      vy *= k;
    } else {
      vx = GameConstants.minSpeed;
      vy = 0;
    }
  }

  a.id = math.min(a.id, b.id);
  a.level = a.level.next;
  a.x = (a.x + b.x) / 2;
  a.y = (a.y + b.y) / 2;
  a.vx = vx;
  a.vy = vy;
  b.removed = true;
}

/// Sprężyste odbicie dwóch figur o różnych poziomach.
void _bounce(
  _Body a,
  _Body b,
  double dx,
  double dy,
  double distSq,
  double minDist,
) {
  final dist = math.sqrt(distSq);
  final nx = dist > 1e-6 ? dx / dist : 1.0;
  final ny = dist > 1e-6 ? dy / dist : 0.0;
  final ma = a.mass;
  final mb = b.mass;
  final total = ma + mb;

  // Rozsuń nakładające się figury, lżejsza przesuwa się bardziej.
  final overlap = minDist - dist;
  a.x -= nx * overlap * (mb / total);
  a.y -= ny * overlap * (mb / total);
  b.x += nx * overlap * (ma / total);
  b.y += ny * overlap * (ma / total);

  // Zmiana prędkości wzdłuż normalnej, tylko gdy figury się zbliżają.
  final approach = (b.vx - a.vx) * nx + (b.vy - a.vy) * ny;
  if (approach >= 0) return;

  final impulse = -2 * approach / (1 / ma + 1 / mb);
  a.vx -= impulse / ma * nx;
  a.vy -= impulse / ma * ny;
  b.vx += impulse / mb * nx;
  b.vy += impulse / mb * ny;
}
