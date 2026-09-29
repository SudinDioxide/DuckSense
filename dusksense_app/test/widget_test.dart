import 'package:flutter_test/flutter_test.dart';
import 'package:dusksense_app/main.dart';

void main() {
  testWidgets('DuskSense App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DuskSenseApp());
    expect(find.textContaining('DuskSense'), findsWidgets);
  });
}
