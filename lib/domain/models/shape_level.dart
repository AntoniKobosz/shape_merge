import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Poziom figury. Czysta logika, bez zależności od Fluttera.
///
/// Pierścienie działają jak licznik o podstawie [tiersPerRing]: zewnętrzny
/// pierścień to najstarsza cyfra, najbardziej wewnętrzny to najmłodsza.
/// Każdy pierścień ma od [minSides] do [maxSides] boków.
///
/// Scalanie podnosi najbardziej wewnętrzny pierścień. Gdy ten ma już
/// [maxSides] boków, wraca do trójkąta, a o 1 rośnie pierścień nad nim.
/// Gdy wszystkie pierścienie mają [maxSides] boków, wszystkie wracają do
/// trójkąta, a w środku pojawia się nowy pierścień.
///
/// Przykład (zewnętrzny, ..., wewnętrzny), dla boków 3-8:
///   poziom 1  -> (3)
///   poziom 6  -> (8)
///   poziom 7  -> (3, 3)
///   poziom 12 -> (3, 8)
///   poziom 13 -> (4, 3)
///   poziom 43 -> (3, 3, 3)
class ShapeLevel extends Equatable {
  const ShapeLevel(this.value) : assert(value >= 1, 'Poziom zaczyna się od 1');

  static const int minSides = 3;
  static const int maxSides = 8;
  static const int tiersPerRing = maxSides - minSides + 1;

  final int value;

  /// Liczba boków każdego pierścienia, od zewnętrznego (0) do wewnętrznego.
  List<int> get ringSides {
    var offset = value - 1;
    var rings = 1;
    var block = tiersPerRing; // tyle poziomów mieści się przy `rings` pierścieniach
    while (offset >= block) {
      offset -= block;
      rings++;
      block *= tiersPerRing;
    }

    // `offset` zapisany w systemie o podstawie tiersPerRing na `rings` cyfrach.
    final sides = List<int>.filled(rings, minSides);
    for (var i = rings - 1; i >= 0; i--) {
      sides[i] = minSides + offset % tiersPerRing;
      offset ~/= tiersPerRing;
    }
    return sides;
  }

  int get ringCount => ringSides.length;

  /// Liczba boków pierścienia [index] (0 = najbardziej zewnętrzny).
  int sidesOfRing(int index) {
    final sides = ringSides;
    assert(index >= 0 && index < sides.length, 'Zły indeks pierścienia');
    return sides[index];
  }

  /// Promień kolizji w jednostkach świata. Rośnie logarytmicznie, bo
  /// poziomy rosną teraz wykładniczo (sqrt(value) rozrósłby się za bardzo).
  /// Wartość tymczasowa, do strojenia razem z silnikiem.
  double get radius => 18 + 12 * math.log(value);

  ShapeLevel get next => ShapeLevel(value + 1);

  @override
  List<Object?> get props => [value];
}
