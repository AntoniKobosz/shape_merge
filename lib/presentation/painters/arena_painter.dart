import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/presentation/painters/shape_renderer.dart';
import 'package:shape_merge/domain/simulations/shape_simulation.dart';

/// Rysuje arenę w jednostkach świata, skalując do rozmiaru widgetu.
/// Odświeża się przy każdej zmianie [time] (przez `repaint`), bez
/// przebudowywania drzewa widgetów.
class ArenaPainter extends CustomPainter {
  ArenaPainter({required this.simulation, required this.time})
    : super(repaint: time);

  final ShapeSimulation simulation;
  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / GameConstants.worldWidth,
      size.height / GameConstants.worldHeight,
    );

    final arena = Rect.fromLTWH(
      0,
      0,
      GameConstants.worldWidth,
      GameConstants.worldHeight,
    );
    canvas.drawRect(arena, Paint()..color = const Color(0xFF12141A));
    canvas.drawRect(
      arena,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF2A2F3A),
    );

    final t = time.value;
    for (final shape in simulation.shapes) {
      ShapeRenderer.paint(canvas, shape, t);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(ArenaPainter oldDelegate) =>
      !identical(oldDelegate.simulation, simulation);
}
