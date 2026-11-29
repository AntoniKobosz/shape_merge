import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Poziom figury. Czysta logika, bez zależności od Fluttera.
///
/// Pojedynczy pierścień ma boki od [minSides] do [maxSides]. Po jego
/// zapełnieniu zostaje "zamknięty", a w środku zaczyna się nowy pierścień
/// od trójkąta.
///
///   poziom 1  -> trójkąt
///   poziom 10 -> 12-kąt
///   poziom 11 -> 12-kąt, a w środku trójkąt
///   poziom 21 -> dwa 12-kąty, a w środku trójkąt
class ShapeLevel extends Equatable {
  const ShapeLevel(this.value) : assert(value >= 1, 'Poziom zaczyna się od 1');

  static const int minSides = 3;
  static const int maxSides = 8;
  static const int tiersPerRing = maxSides - minSides + 1;

  final int value;

  /// Liczba pełnych (zamkniętych) pierścieni zewnętrznych.
  int get fullRings => (value - 1) ~/ tiersPerRing;

  /// Liczba boków najbardziej wewnętrznego, "rosnącego" pierścienia.
  int get innerSides => minSides + (value - 1) % tiersPerRing;

  int get ringCount => fullRings + 1;

  /// Liczba boków pierścienia [index] (0 = najbardziej zewnętrzny).
  int sidesOfRing(int index) {
    assert(index >= 0 && index < ringCount, 'Zły indeks pierścienia');
    return index < fullRings ? maxSides : innerSides;
  }

  /// Promień kolizji w jednostkach świata. Rośnie wolniej niż liniowo.
  /// Na razie wartość tymczasowa, do strojenia razem z silnikiem.
  double get radius => 18 + 6 * math.sqrt(value);

  ShapeLevel get next => ShapeLevel(value + 1);

  @override
  List<Object?> get props => [value];
}
