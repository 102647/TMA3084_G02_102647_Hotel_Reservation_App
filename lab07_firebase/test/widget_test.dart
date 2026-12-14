import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_firebase/main.dart';

void main() {
  testWidgets('Green Haven app loads successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GreenHavenApp());

    expect(find.text('Green Haven Hotel'), findsOneWidget);
  });
}
