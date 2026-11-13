import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';

void main() {
  testWidgets('hides badge when count is 0', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LobbyMessageBadge(count: 0))),
    );
    expect(find.byType(LobbyMessageBadge), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('99+'), findsNothing);
  });

  testWidgets('shows the unread count in white on a red badge', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LobbyMessageBadge(count: 7))),
    );
    expect(find.text('7'), findsOneWidget);
    final text = tester.widget<Text>(find.text('7'));
    expect(text.style?.color, Colors.white);
    final box = tester.widget<Container>(find.byType(Container).first);
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFE53935));
  });

  testWidgets('shows 99+ when the count exceeds 99', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LobbyMessageBadge(count: 120))),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('120'), findsNothing);
  });
}
