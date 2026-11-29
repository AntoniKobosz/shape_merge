import 'dart:math' as math;

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/shape_entity.dart';
import 'package:shape_merge/domain/models/shape_level.dart';
import 'package:shape_merge/domain/simulations/shape_stepper.dart';

/// Stan i krok symulacji areny. Czysty Dart, bez Fluttera i Blocu.
class ShapeSimulation {
  ShapeSimulation({
    math.Random? random,
    List<ShapeEntity> shapes = const [],
    int nextId = 1,
  }) : _random = random ?? math.Random(),
       _shapes = List.of(shapes),
       _nextId = nextId;

  /// Największy krok fizyki. Dłuższy `dt` jest dzielony na podkroki,
  /// żeby figury nie przelatywały przez siebie.
  static const double _maxSubStep = 1 / 30;

  /// Figury do oglądania wyglądu (poziomy 1-21). Do wymiany na pustą
  /// symulację, gdy powstanie sklep.
  factory ShapeSimulation.demo({math.Random? random}) {
    // const levels = [1, 2, 4, 6, 9, 10, 11, 30, 60, 90, 180, ];
    const levels = [1];
    return ShapeSimulation(
      random: random,
      shapes: [
        for (var i = 0; i < levels.length; i++)
          ShapeEntity(
            id: i + 1,
            level: ShapeLevel(levels[i]),
            x: 270.0 + (i % 2) * 460,
            y: 200.0 + (i ~/ 2) * 300,
            vx: (i.isEven ? 1 : -1) * (90.0 + (i * 23) % 120),
            vy: (i % 3 == 0 ? -1 : 1) * (80.0 + (i * 31) % 140),
          ),
      ],
      nextId: levels.length + 1,
    );
  }

  factory ShapeSimulation.fromJson(
    Map<String, dynamic> json, {
    math.Random? random,
  }) => ShapeSimulation(
    random: random,
    nextId: json['nextId'] as int,
    shapes: (json['shapes'] as List<dynamic>)
        .map((e) => ShapeEntity.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  static const double _spawnMargin = 80;
  static const double _spawnSpeed = 150;

  final math.Random _random;
  List<ShapeEntity> _shapes;
  int _nextId;

  /// Tylko do odczytu: nie modyfikuj tej listy z zewnątrz.
  List<ShapeEntity> get shapes => _shapes;
  int get nextId => _nextId;

  // StepResult step(double dt) {
  //   final result = stepShapes(_shapes, dt);
  //   _shapes = result.shapes;
  //   return result;
  // }
  StepResult step(double dt) {
    final wallHits = <ShapeLevel>[];
    final merges = <ShapeLevel>[];
    var remaining = dt;

    // Jeśli dt jest zbyt duże to robimy krokami
    while (remaining > 0) {
      final h = math.min(remaining, _maxSubStep);
      final result = stepShapes(_shapes, h);
      _shapes = result.shapes;
      wallHits.addAll(result.wallHits);
      merges.addAll(result.merges);
      remaining -= h;
    }

    return StepResult(shapes: _shapes, wallHits: wallHits, merges: merges);
  }

  /// Dodaje trójkąt w losowym miejscu areny.
  void spawnRandom(int n) {
    for (int i = 0; i < n; ++i) {
      spawnRandom_();
    }
  }

  void spawnRandom_() {
    final angle = _random.nextDouble() * 2 * math.pi;
    _shapes = [
      ..._shapes,
      ShapeEntity(
        id: _nextId++,
        level: const ShapeLevel(1),
        x:
            _spawnMargin +
            _random.nextDouble() *
                (GameConstants.worldWidth - 2 * _spawnMargin),
        y:
            _spawnMargin +
            _random.nextDouble() *
                (GameConstants.worldHeight - 2 * _spawnMargin),
        vx: _spawnSpeed * math.cos(angle),
        vy: _spawnSpeed * math.sin(angle),
      ),
    ];
  }

  /// DEBUG: podnosi poziom wszystkich figur o 1.
  void levelUpAll() {
    _shapes = [for (final s in _shapes) s.copyWith(level: s.level.next)];
  }

  Map<String, dynamic> toJson() => {
    'nextId': _nextId,
    'shapes': _shapes.map((s) => s.toJson()).toList(),
  };
}
