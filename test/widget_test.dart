import 'package:flutter_test/flutter_test.dart';
import 'package:apple_strudel/app.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const AppleStrudelApp());

    // Verify the app title is shown
    expect(find.text('APPLE STRUDEL'), findsOneWidget);
  });
}
