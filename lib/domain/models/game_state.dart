import 'package:equatable/equatable.dart';

/// Zapisywalny stan gry widoczny dla UI. Figury są w ShapeSimulation.
class GameState extends Equatable {
  const GameState({this.money = 0});

  factory GameState.fromJson(Map<String, dynamic> json) =>
      GameState(money: (json['money'] as num).toDouble());

  final double money;

  GameState copyWith({double? money}) => GameState(money: money ?? this.money);

  Map<String, dynamic> toJson() => {'money': money};

  @override
  List<Object?> get props => [money];
}
