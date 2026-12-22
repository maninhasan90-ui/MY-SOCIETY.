
import 'package:flutter_test/flutter_test.dart';
import 'package:my_society/main.dart';

void main() {
  testWidgets('MY SOCIETY app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MySocietyApp());

    expect(find.text('MY SOCIETY'), findsOneWidget);
  });
}
