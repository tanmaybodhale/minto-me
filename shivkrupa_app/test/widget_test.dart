import 'package:flutter_test/flutter_test.dart';

import 'package:shivkrupa_app/app/app.dart';

void main() {
  testWidgets('App boots and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pump();

    expect(find.text('Shivkrupa Emporium'), findsOneWidget);
  });
}
