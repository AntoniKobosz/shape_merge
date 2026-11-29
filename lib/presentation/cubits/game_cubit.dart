import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/game_state.dart';
import 'package:shape_merge/domain/models/shape_entity.dart';
import 'package:shape_merge/domain/models/shape_level.dart';
import 'package:shape_merge/domain/simulations/shape_stepper.dart';

/// Stan gry widoczny dla UI. Silnik symulacji (kolizje, scalanie, zarobek)
/// dojdzie w następnym kroku i będzie wołany z tick(dt).
class GameCubit extends Cubit<GameState> {
  GameCubit({math.Random? random})
      : _random = random ?? math.Random(),
        super(GameState.demo());

  final math.Random _random;

  /// Dodaje trójkąt w losowym miejscu areny.
  void spawnShape() {
    const margin = 80.0;
    final angle = _random.nextDouble() * 2 * math.pi;
    final shape = ShapeEntity(
      id: state.nextId,
      level: const ShapeLevel(1),
      x: margin + _random.nextDouble() * (GameConstants.worldWidth - 2 * margin),
      y: margin + _random.nextDouble() * (GameConstants.worldHeight - 2 * margin),
      vx: 150 * math.cos(angle),
      vy: 150 * math.sin(angle),
    );
    emit(
      state.copyWith(
        shapes: [...state.shapes, shape],
        nextId: state.nextId + 1,
      ),
    );
  }
  void tick(double dt){
    final step = dt.clamp(0.0, 0.5).toDouble();
    emit(state.copyWith(shapes: stepShapes(state.shapes, step)));
  }

  /// DEBUG: podnosi poziom wszystkich figur o 1, żeby obejrzeć zagnieżdżanie.
  void debugLevelUpAll() {
    emit(
      state.copyWith(
        shapes: [
          for (final s in state.shapes) s.copyWith(level: s.level.next),
        ],
      ),
    );
  }
}
