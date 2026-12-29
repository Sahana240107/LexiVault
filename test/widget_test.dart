import 'package:flutter_test/flutter_test.dart';
import 'package:lexivault/app/app.dart';

void main() {
  testWidgets('tabs navigate and capture sheet closes', (tester) async {
    await tester.pumpWidget(const LexiVaultApp());
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('My word journal'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Capture a word'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close without saving'));
    await tester.pumpAndSettle();
    expect(find.text('The capture form is built in Phase 1.'), findsNothing);
  });
}
