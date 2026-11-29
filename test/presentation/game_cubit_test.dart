import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shape_merge/presentation/cubits/game_cubit.dart';

void main() {
  test('spawnShape dodaje jedną figurę poziomu 1', () async {
    final cubit = GameCubit(random: Random(1));
    final before = cubit.state;

    cubit.spawnShape();

    expect(cubit.state.shapes.length, before.shapes.length + 1);
    expect(cubit.state.nextId, before.nextId + 1);
    expect(cubit.state.shapes.last.level.value, 1);
    await cubit.close();
  });

  test('debugLevelUpAll podnosi poziom każdej figury o 1', () async {
    final cubit = GameCubit();
    final before = cubit.state.shapes.map((s) => s.level.value).toList();

    cubit.debugLevelUpAll();

    final after = cubit.state.shapes.map((s) => s.level.value).toList();
    expect(after, [for (final v in before) v + 1]);
    await cubit.close();
  });
}
