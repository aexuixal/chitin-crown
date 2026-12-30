import 'package:flutter_test/flutter_test.dart';
import 'package:chitin_crown/main.dart';

void main() {
  testWidgets('ChitinCrownApp smoke test renders Gate 1 build screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ChitinCrownApp());
    expect(find.text('CHITIN CROWN'), findsOneWidget);
    expect(find.text('TEMPUR'), findsOneWidget);
  });
}
