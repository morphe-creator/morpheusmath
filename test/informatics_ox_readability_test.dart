import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

const _q = (
  id: 'OX-NARROW',
  stage: InformaticsPracticeStage.ox,
  sourceId: null,
  prompt: '광섬유는 지하 또는 바다 밑에 설치할 수 있고, 구리선을 따라 전기 신호만 보내며, 여러 지역을 연결하기도 한다.',
  options: <String>[
    '지하 또는 바다 밑에 설치할 수 있고',
    '구리선을 따라 전기 신호만 보내며',
    '여러 지역을 연결하기도 한다',
  ],
  answer: 'X',
  errorClause: 2,
  correction: '유리나 플라스틱 섬유를 따라 빛 신호를 보내며',
  explanation: '광섬유는 빛 신호를 전송하는 매체예요.',
);

Finder key(String name) => find.byKey(ValueKey(name));

Future<void> reveal(WidgetTester t, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      finder,
      115,
      scrollable: find
          .descendant(
            of: key('assessment-scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await Scrollable.ensureVisible(t.element(finder), alignment: .55);
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String name) async {
  final finder = key(name);
  await reveal(t, finder);
  expect(finder.hitTestable(), findsOneWidget);
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'info OX respects paper contrast and readable X actions at 320 px with larger text',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 650);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.55)),
            child: child!,
          ),
          home: const InformaticsPracticeScreen(
            practice: InformaticsPractice('INF-01', {}, {}, [_q]),
            stage: InformaticsPracticeStage.ox,
          ),
        ),
      );
      await t.pumpAndSettle();
      final promptFinder = find.text(_q.prompt);
      final painted =
          t.renderObject<RenderParagraph>(promptFinder).text.style!.color!;
      expect(
        PaperTokens.contrast(painted, PaperTokens.card),
        greaterThan(4.5),
      );
      expect(t.widget<Text>(promptFinder).maxLines, isNull);
      expect(key('assessment-phrase-1'), findsNothing);
      await tap(t, 'assessment-choice-1');
      await tap(t, 'assessment-choice-1');
      final phrase = key('assessment-phrase-1');
      await reveal(t, phrase);
      expect(t.getRect(phrase).height, greaterThanOrEqualTo(48));
      expect(
        find.descendant(of: phrase, matching: find.text(_q.options[1])),
        findsOneWidget,
      );
      const disabled = <WidgetState>{WidgetState.disabled};
      final stateStyle = t.widget<FilledButton>(key('assessment-next')).style!;
      expect(
        PaperTokens.contrast(
          stateStyle.foregroundColor!.resolve(disabled)!,
          stateStyle.backgroundColor!.resolve(disabled)!,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(t.widget<FilledButton>(key('assessment-next')).onPressed, isNull);
      // X, but the wrong phrase was picked.
      await tap(t, 'assessment-phrase-0');
      expect(find.textContaining('바르게 고치면:'), findsNothing);
      await tap(t, 'assessment-phrase-0');
      final feedback = key('assessment-feedback');
      await reveal(t, feedback);
      expect(find.text('오답이에요 ✕'), findsOneWidget);
      expect(find.textContaining('내 답: X'), findsOneWidget);
      expect(find.textContaining('판정: X'), findsOneWidget);
      expect(find.textContaining(_q.correction), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.ensureVisible(key('assessment-next'));
      await t.pumpAndSettle();
      await t.tap(key('assessment-next'));
      await t.pumpAndSettle();
      expect(key('assessment-result'), findsOneWidget);
      expect(find.text('0 / 1'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
