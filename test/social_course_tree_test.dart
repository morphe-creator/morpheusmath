import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/social/presentation/social_course_tree.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';

void main() {
  testWidgets('사회 단원 지도는 어두운 앱 테마에서도 수학의 종이색과 어두운 제목을 유지한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) => Theme(
            data: socialCourseTreeTheme(context),
            child: Scaffold(appBar: AppBar(title: const Text('통합사회 학습소'))),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(AppBar));
    final bar = Theme.of(context).appBarTheme;
    expect(bar.backgroundColor, EyChrome.paper);
    expect(bar.titleTextStyle?.color, EyChrome.ink);
    expect(bar.iconTheme?.color, EyChrome.ink);
    expect(
      PaperTokens.contrast(EyChrome.paper, EyChrome.ink),
      greaterThan(4.5),
    );
  });
  testWidgets('사회 단원 줄은 수학 노드를 사용하고 좁은 화면에서도 마지막 단계에 도달한다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(380, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var activationCount = 0;
    final last = find.byKey(const ValueKey('social-tree-last'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              SocialCourseTreeRow(
                keyPrefix: 'test-unit',
                id: 'INT2-01',
                title: '인권을 보장하는 길',
                index: 1,
                open: () => activationCount += 1,
                stages: [
                  for (final title in ['개념 대화', '개념 확인 OX', '자료 해석', '실전 1'])
                    SocialCourseStage(ValueKey(title), title, null),
                  SocialCourseStage(
                    const ValueKey('social-tree-last'),
                    '실전 2',
                    () => activationCount += 1,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ElemUnitMapNode), findsOneWidget);
    expect(find.byType(ElemSubunitNode), findsNWidgets(5));
    expect(last.hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('test-unit-INT2-01')));
    final scroll = find.byType(SingleChildScrollView);
    await tester.drag(scroll, const Offset(-620, 0));
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    await tester.tap(last);
    expect(activationCount, 2);
    expect(tester.takeException(), isNull);
  });
}
