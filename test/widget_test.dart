import 'package:flutter_test/flutter_test.dart';
import 'package:shape_merge/app.dart';

void main() {
  testWidgets('aplikacja startuje na ekranie gry', (tester) async {
    await tester.pumpWidget(const ShapeMergeApp());
    // Ticker działa bez końca, więc nie używamy pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Shape Merge'), findsOneWidget);
    expect(find.text('Figura'), findsOneWidget);
  });
}
