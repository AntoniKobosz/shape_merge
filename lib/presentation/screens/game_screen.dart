import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:shape_merge/core/constants/game_constants.dart';
import 'package:shape_merge/domain/models/game_state.dart';
import 'package:shape_merge/presentation/cubits/game_cubit.dart';
import 'package:shape_merge/presentation/painters/arena_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  /// Czas w sekundach, napędzany przez Ticker. Painter słucha go przez
  /// `repaint`, więc obrót nie przebudowuje widgetów.
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;

  // @override
  // void initState() {
  //   super.initState();
  //   _ticker = createTicker((elapsed) {
  //     _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  //   })..start();
  // }

late final GameCubit _cubit;
Duration _last = Duration.zero;

@override
void initState() {
  super.initState();
  _cubit = context.read<GameCubit>();
  _ticker = createTicker((elapsed) {
    final dt =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _cubit.tick(dt);
  })..start();
}

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GameCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shape Merge'),
        actions: [
          BlocSelector<GameCubit, GameState, double>(
            selector: (state) => state.money,
            builder: (context, money) => Center(
              child: Text('\$${money.toStringAsFixed(0)}'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.trending_up),
            tooltip: 'DEBUG: podnieś poziomy',
            onPressed: cubit.debugLevelUpAll,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Ustawienia',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: AspectRatio(
            aspectRatio: GameConstants.worldWidth / GameConstants.worldHeight,
            child: BlocBuilder<GameCubit, GameState>(
              buildWhen: (previous, current) =>
                  previous.shapes != current.shapes,
              builder: (context, state) => RepaintBoundary(
                child: CustomPaint(
                  painter: ArenaPainter(shapes: state.shapes, time: _time),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: cubit.spawnShape,
        icon: const Icon(Icons.add),
        label: const Text('Figura'),
      ),
    );
  }
}
