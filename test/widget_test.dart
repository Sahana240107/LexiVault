import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexivault/app/shell.dart';
import 'package:lexivault/core/theme/theme.dart';

void main() {
  testWidgets('tabs navigate and capture sheet closes', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: lexiTheme(), home: const AppShell()));
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('My word journal'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Capture a word'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close without saving'));
    await tester.pumpAndSettle();
    expect(find.text('Create my word card'), findsNothing);
  });
}
