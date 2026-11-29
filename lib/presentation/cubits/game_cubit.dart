import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shape_merge/domain/models/game_state.dart';
import 'package:shape_merge/domain/models/shape_level.dart';
import 'package:shape_merge/domain/simulations/shape_simulation.dart';

/// Stan gry widoczny dla UI. Pozycje figur żyją w [simulation], a cubit
/// emituje tylko wtedy, gdy zmienia się coś, co UI musi pokazać (pieniądze).
class GameCubit extends Cubit<GameState> {
  GameCubit({ShapeSimulation? simulation, math.Random? random})
    : simulation = simulation ?? ShapeSimulation.demo(random: random),
      super(const GameState());

  final ShapeSimulation simulation;

  void tick(double dt) {
    final step = dt.clamp(0.0, 0.5).toDouble();
    final result = simulation.step(step);
    final earned = _earnedFrom(result.wallHits);
    if (earned > 0) {
      emit(state.copyWith(money: state.money + earned));
    }
  }

  void spawnShape(int n) => simulation.spawnRandom(n);

  /// DEBUG: podnosi poziom wszystkich figur o 1.
  void debugLevelUpAll() => simulation.levelUpAll();

  // TYMCZASOWE: docelowa ekonomia dojdzie razem ze sklepem.
  static double _earnedFrom(List<ShapeLevel> hits) =>
      hits.fold(0.0, (sum, level) => sum + level.value);
}
