import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_annex_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_entrance_exam_button.dart';

void main() {
  test('진단평가 버튼 자리는 별관 버튼 바로 위에 있으며 겹치지 않는다', () {
    const viewport = Size(1280, 800);
    const safe = EdgeInsets.fromLTRB(12, 16, 20, 24);
    final annex = lobbyAnnexButtonRect(viewport: viewport, safePadding: safe);
    final rect = lobbyEntranceExamButtonRect(
      viewport: viewport,
      safePadding: safe,
    );

    expect(rect.left, annex.left);
    expect(rect.width, annex.width);
    expect(rect.height, annex.height);
    expect(rect.bottom, annex.top - 8);
    expect(rect.center.dx, lessThan(viewport.width / 2));
    expect(rect.top, greaterThan(safe.top));
  });

  testWidgets('진단평가 버튼은 보이고 누를 수 있다', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                LobbyEntranceExamButton(
                  viewport: constraints.biggest,
                  safePadding: MediaQuery.paddingOf(context),
                  onTap: () => tapped = true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final button = find.byKey(const ValueKey('lobby-entrance-exam-button'));
    expect(button, findsOneWidget);
    expect(find.text('진단평가'), findsOneWidget);
    await tester.tap(button);
    expect(tapped, isTrue);
  });
}
