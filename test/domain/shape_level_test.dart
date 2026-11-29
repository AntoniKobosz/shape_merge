import 'package:flutter_test/flutter_test.dart';
import 'package:shape_merge/domain/models/shape_level.dart';

void main() {
  group('ShapeLevel', () {
    test('poziom 1 to pojedynczy trójkąt', () {
      const level = ShapeLevel(1);
      expect(level.ringCount, 1);
      expect(level.sidesOfRing(0), 3);
    });

    test('poziom 10 to pojedynczy 12-kąt', () {
      const level = ShapeLevel(10);
      expect(level.ringCount, 1);
      expect(level.sidesOfRing(0), 12);
    });

    test('poziom 11 to 12-kąt z trójkątem w środku', () {
      const level = ShapeLevel(11);
      expect(level.ringCount, 2);
      expect(level.sidesOfRing(0), 12);
      expect(level.sidesOfRing(1), 3);
    });

    test('poziom 20 to 12-kąt w 12-kącie', () {
      const level = ShapeLevel(20);
      expect(level.ringCount, 2);
      expect(level.sidesOfRing(0), 12);
      expect(level.sidesOfRing(1), 12);
    });

    test('poziom 21 ma trzy pierścienie, w środku trójkąt', () {
      const level = ShapeLevel(21);
      expect(level.ringCount, 3);
      expect(level.sidesOfRing(0), 12);
      expect(level.sidesOfRing(1), 12);
      expect(level.sidesOfRing(2), 3);
    });

    test('next podnosi poziom o 1, a promień rośnie', () {
      const level = ShapeLevel(5);
      expect(level.next.value, 6);
      expect(level.next.radius, greaterThan(level.radius));
    });
  });
}
