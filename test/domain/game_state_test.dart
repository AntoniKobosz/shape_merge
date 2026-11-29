import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shape_merge/domain/models/game_state.dart';

void main() {
  test('GameState przechodzi przez JSON bez zmian', () {
    final original = GameState.demo().copyWith(money: 123.5);

    final json = jsonDecode(jsonEncode(original.toJson()))
        as Map<String, dynamic>;
    final restored = GameState.fromJson(json);

    expect(restored, original);
  });
}
