import 'package:flutter_test/flutter_test.dart';
import 'package:planinar_ba/main.dart';

void main() {
  testWidgets('početni ekran prikazuje module', (tester) async {
    await tester.pumpWidget(const PlaninarApp());
    expect(find.text('Ture i izazovi'), findsOneWidget);
    expect(find.text('Moj dnevnik'), findsOneWidget);
  });
}
