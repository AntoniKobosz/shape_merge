import 'package:equatable/equatable.dart';

import 'package:shape_merge/domain/models/shape_level.dart';

/// Pojedyncza figura w arenie (pozycja i prędkość w jednostkach świata).
/// Obrót jest czysto wizualny, więc nie jest tu przechowywany.
class ShapeEntity extends Equatable {
  const ShapeEntity({
    required this.id,
    required this.level,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
  });

  factory ShapeEntity.fromJson(Map<String, dynamic> json) => ShapeEntity(
        id: json['id'] as int,
        level: ShapeLevel(json['level'] as int),
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        vx: (json['vx'] as num).toDouble(),
        vy: (json['vy'] as num).toDouble(),
      );

  final int id;
  final ShapeLevel level;
  final double x;
  final double y;
  final double vx;
  final double vy;

  ShapeEntity copyWith({
    ShapeLevel? level,
    double? x,
    double? y,
    double? vx,
    double? vy,
  }) =>
      ShapeEntity(
        id: id,
        level: level ?? this.level,
        x: x ?? this.x,
        y: y ?? this.y,
        vx: vx ?? this.vx,
        vy: vy ?? this.vy,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'level': level.value,
        'x': x,
        'y': y,
        'vx': vx,
        'vy': vy,
      };

  @override
  List<Object?> get props => [id, level, x, y, vx, vy];
}
