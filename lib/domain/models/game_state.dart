import 'package:equatable/equatable.dart';

import 'shape_entity.dart';
import 'shape_level.dart';

/// Cały zapisywalny stan gry.
class GameState extends Equatable {
  const GameState({
    this.money = 0,
    this.shapes = const [],
    this.nextId = 1,
  });

  /// Stan startowy do oglądania wyglądu figur (poziomy 1-21 w różnych
  /// fazach zagnieżdżenia). Do wymiany na pusty stan, gdy powstanie sklep.
  factory GameState.demo() {
    const levels = [1, 2, 4, 6, 9, 10, 11, 15, 20, 21];
    return GameState(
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

  factory GameState.fromJson(Map<String, dynamic> json) => GameState(
        money: (json['money'] as num).toDouble(),
        nextId: json['nextId'] as int,
        shapes: (json['shapes'] as List<dynamic>)
            .map((e) => ShapeEntity.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final double money;
  final List<ShapeEntity> shapes;
  final int nextId;

  GameState copyWith({
    double? money,
    List<ShapeEntity>? shapes,
    int? nextId,
  }) =>
      GameState(
        money: money ?? this.money,
        shapes: shapes ?? this.shapes,
        nextId: nextId ?? this.nextId,
      );

  Map<String, dynamic> toJson() => {
        'money': money,
        'nextId': nextId,
        'shapes': shapes.map((s) => s.toJson()).toList(),
      };

  @override
  List<Object?> get props => [money, shapes, nextId];
}
