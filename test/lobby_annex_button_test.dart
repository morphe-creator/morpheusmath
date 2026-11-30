import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_annex_button.dart';

void main() {
  test('별관 버튼 자리는 화면 왼쪽 아래이며 안전 영역 안에 있다', () {
    const viewport = Size(1280, 800);
    const safe = EdgeInsets.fromLTRB(12, 16, 20, 24);
    final rect = lobbyAnnexButtonRect(viewport: viewport, safePadding: safe);

    expect(rect.left, safe.left + 8);
    expect(rect.center.dx, lessThan(viewport.width / 2));
    expect(rect.center.dy, greaterThan(viewport.height / 2));
    expect(rect.bottom, viewport.height - safe.bottom - 8);
  });

  testWidgets('별관 버튼은 보이고 누를 수 있다', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                LobbyAnnexButton(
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

    final button = find.byKey(const ValueKey('lobby-annex-button'));
    expect(button, findsOneWidget);
    expect(find.text('별관 학습소'), findsOneWidget);
    await tester.tap(button);
    expect(tapped, isTrue);
  });
}
