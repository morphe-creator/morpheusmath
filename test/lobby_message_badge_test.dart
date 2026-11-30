import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';

Future<void> _pump(WidgetTester tester, int count) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: LobbyMessageBadge(count: count)),
    ),
  );
}

void main() {
  testWidgets('hides badge when count is 0', (tester) async {
    await _pump(tester, 0);
    expect(find.byType(LobbyMessageBadge), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('99+'), findsNothing);
  });

  testWidgets('shows the unread count with theme error and onError colors', (
    tester,
  ) async {
    await _pump(tester, 7);
    expect(find.text('7'), findsOneWidget);
    final text = tester.widget<Text>(find.text('7'));
    final cs = Theme.of(tester.element(find.text('7'))).colorScheme;
    expect(text.style?.color, cs.onError);
    final box = tester.widget<Container>(find.byType(Container).first);
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, cs.error);
  });

  testWidgets('shows 99+ when the count exceeds 99', (tester) async {
    await _pump(tester, 120);
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('120'), findsNothing);
  });
}
