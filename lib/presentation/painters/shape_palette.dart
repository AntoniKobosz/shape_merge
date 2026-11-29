import 'package:flutter/material.dart';

import 'package:shape_merge/domain/models/shape_level.dart';

/// Unikalny kolor dla każdej liczby boków (odcienie rozłożone równomiernie).
abstract final class ShapePalette {
  static Color forSides(int sides, {int depth = 0}) {
    final t = (sides - ShapeLevel.minSides) / ShapeLevel.tiersPerRing;
    final hue = (t * 360) % 360;
    // Lekkie przyciemnienie z głębokością, żeby sąsiednie pierścienie
    // o tej samej liczbie boków nie zlewały się w jedno.
    final value = (0.95 - 0.1 * depth).clamp(0.45, 0.95).toDouble();
    final saturation = 0.65;
    return HSVColor.fromAHSV(1, hue, saturation, value).toColor();
  }
}
