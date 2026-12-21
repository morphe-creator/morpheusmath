import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder k(String id) => find.byKey(ValueKey(id));

const _practice = AssessmentItem(
  id: 'P1',
  prompt: '자료를 보고 옳은 설명을 고르세요.',
  explanation: '속력은 이동 거리를 걸린 시간으로 나눈 값이에요.',
  options: ['가', '나', '다', '라', '마'],
  correctOption: 1,
  hint: '단위를 먼저 보세요.',
);

Future<void> pump(
  WidgetTester t,
  Widget home, {
  Size size = const Size(1280, 800),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: home));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String id) async {
  await t.ensureVisible(k(id));
  await t.pumpAndSettle();
  await t.tap(k(id));
  await t.pumpAndSettle();
}

Color? paintedColor(WidgetTester t, Finder text) =>
    (t.renderObject<RenderParagraph>(text).text as TextSpan).style?.color ??
    t.renderObject<RenderParagraph>(text).text.style?.color;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dark root theme: paper screen is light with dark ink text', (
    t,
  ) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '단원',
        heading: '실전문제 1',
        mode: AssessmentMode.practice1,
        items: [_practice],
      ),
    );
    final ctx = t.element(k('assessment-question'));
    expect(Theme.of(ctx).brightness, Brightness.light);
    expect(DefaultTextStyle.of(ctx).style.color, PaperTokens.ink);
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('실전문제 1'),
    );
    expect(paintedColor(t, title), PaperTokens.ink);
    expect(paintedColor(t, find.text(_practice.prompt)), PaperTokens.ink);
    expect(paintedColor(t, find.text('힌트 보기')), PaperTokens.ink);
    expect(
      PaperTokens.contrast(PaperTokens.ink, PaperTokens.card),
      greaterThanOrEqualTo(4.5),
    );
    for (final pair in [
      (PaperTokens.selectedInk, PaperTokens.selectedBg),
      (PaperTokens.correctInk, PaperTokens.correctBg),
      (PaperTokens.wrongInk, PaperTokens.wrongBg),
      (PaperTokens.inkMuted, PaperTokens.tableHeader),
      (PaperTokens.scienceAccent, PaperTokens.bg),
      (PaperTokens.socialAccent, PaperTokens.bg),
      (PaperTokens.informaticsAccent, PaperTokens.bg),
    ]) {
      expect(PaperTokens.contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('landscape practice keeps navigation above full-height panes', (
    t,
  ) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '한옥과 다른 주거문화를 같은 기준으로 읽기',
        heading: '실전 1 · 적용하기',
        mode: AssessmentMode.practice1,
        subjectBadge: '기술·가정',
        items: [_practice, _practice],
      ),
      size: const Size(920, 430),
    );
    final header = k('assessment-top-navigation');
    final prev = k('assessment-prev');
    final next = k('assessment-next');
    final pane = k('assessment-question-pane');
    expect(find.descendant(of: header, matching: prev), findsOneWidget);
    expect(find.descendant(of: header, matching: next), findsOneWidget);
    expect(t.getTopRight(next).dx, greaterThan(850));
    expect(t.getBottomRight(next).dy, lessThan(t.getTopLeft(pane).dy));
    expect(t.getBottomLeft(pane).dy, closeTo(430, 1));
    expect(find.text('같은 보기를 한 번 더 누르면 확정돼요.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('narrow timed practice keeps timer and navigation usable', (
    t,
  ) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '작은 화면에서도 시간이 잘 보여야 하는 단원 이름',
        mode: AssessmentMode.practice2,
        timeLimit: const Duration(minutes: 5),
        items: [_practice, _practice],
      ),
      size: const Size(320, 660),
    );
    final next = k('assessment-next');
    final timer = k('assessment-timer');
    expect(t.getBottomRight(timer).dy, lessThanOrEqualTo(t.getCenter(next).dy));
    expect(t.getTopRight(next).dx, lessThanOrEqualTo(320));
    expect(t.widget<FilledButton>(next).onPressed, isNull);
    await tap(t, 'assessment-choice-1');
    await tap(t, 'assessment-choice-1');
    await tap(t, 'assessment-next');
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('결과 보기'), findsOneWidget);
    await tap(t, 'assessment-prev');
    expect(find.text('1 / 2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('double tap confirms and the right pane switches to 해설', (
    t,
  ) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '단원',
        mode: AssessmentMode.practice1,
        items: [_practice, _practice],
      ),
    );
    expect(
      t.getTopLeft(k('assessment-question')).dx,
      lessThan(t.getTopLeft(k('assessment-choice-0')).dx),
    );
    await tap(t, 'assessment-choice-0');
    expect(find.text('선택'), findsOneWidget);
    expect(find.text('한 번 더 누르면 확정돼요'), findsOneWidget);
    expect(t.widget<FilledButton>(k('assessment-next')).onPressed, isNull);
    // 다른 보기를 누르면 선택만 옮긴다.
    await tap(t, 'assessment-choice-1');
    expect(find.text('선택'), findsOneWidget);
    expect(t.widget<FilledButton>(k('assessment-next')).onPressed, isNull);

    await t.tap(k('assessment-choice-1'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(k('assessment-feedback'), findsNothing);
    expect(t.widget<FilledButton>(k('assessment-next')).onPressed, isNotNull);
    await t.pumpAndSettle();
    expect(k('assessment-feedback'), findsOneWidget);
    expect(find.text('정답이에요 ✓'), findsOneWidget);
    expect(find.textContaining('정답: 2. 나'), findsOneWidget);
    // 왼쪽 문제는 그대로 보인다.
    expect(k('assessment-question'), findsOneWidget);
    expect(
      t.getTopLeft(k('assessment-question')).dx,
      lessThan(t.getTopLeft(k('assessment-feedback')).dx),
    );

    await tap(t, 'assessment-tab-choices');
    expect(k('assessment-feedback'), findsNothing);
    expect(find.text('✓ 정답'), findsOneWidget);
    await tap(t, 'assessment-tab-explain');
    expect(k('assessment-feedback'), findsOneWidget);

    await tap(t, 'assessment-next');
    expect(t.widget<OutlinedButton>(k('assessment-prev')).onPressed, isNotNull);
    expect(k('assessment-feedback'), findsNothing);
    await tap(t, 'assessment-tab-explain'); // 잠긴 탭은 눌러도 그대로
    expect(k('assessment-feedback'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('timed mode keeps 해설 locked until final submission', (t) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '모의시험',
        mode: AssessmentMode.practice2,
        timeLimit: const Duration(minutes: 5),
        items: [_practice],
      ),
    );
    expect(find.textContaining('남은 시간'), findsOneWidget);
    expect(find.text('해설 · 제출 후'), findsOneWidget);
    expect(find.text('힌트 보기'), findsNothing);
    await tap(t, 'assessment-choice-3');
    await tap(t, 'assessment-choice-3');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(k('assessment-feedback'), findsNothing);
    expect(find.text('내 답'), findsOneWidget);
    expect(find.text('✓ 정답'), findsNothing);
    await tap(t, 'assessment-tab-explain');
    expect(k('assessment-feedback'), findsNothing);
    await tap(t, 'assessment-next');
    expect(k('assessment-result'), findsOneWidget);
    expect(find.text('0 / 1'), findsOneWidget);
    await tap(t, 'assessment-review-0');
    expect(k('assessment-feedback'), findsOneWidget);
    expect(find.textContaining('내 답: 라'), findsOneWidget);
  });

  testWidgets('가+ / 가− change the paper text scale', (t) async {
    await pump(
      t,
      AssessmentScreen(
        unit: '단원',
        mode: AssessmentMode.practice1,
        items: [_practice],
      ),
    );
    double scale() =>
        MediaQuery.textScalerOf(t.element(k('assessment-question'))).scale(10);
    expect(scale(), closeTo(10, .001));
    expect(find.text('100%'), findsOneWidget);
    await tap(t, 'paper-scale-up');
    expect(scale(), closeTo(11.5, .001));
    expect(find.text('115%'), findsOneWidget);
    await tap(t, 'paper-scale-down');
    await tap(t, 'paper-scale-down');
    expect(scale(), closeTo(9, .001));
    expect(find.text('90%'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(PaperTextScale.prefsKey), .9);
    expect(t.takeException(), isNull);
  });

  testWidgets('informatics delegates to the shared paper screen', (t) async {
    const practice = InformaticsPractice(
      'INF-01',
      {},
      {
        'T1': (
          id: 'T1',
          title: '자료 1 · 전송 속도',
          body: ['세 기기의 전송 속도를 비교했다.'],
          rows: [
            ['기기', '속도'],
            ['A', '3'],
            ['B', '5'],
          ],
          image: null,
          graph: '막대',
        ),
      },
      [
        (
          id: 'E1',
          stage: InformaticsPracticeStage.evidence,
          sourceId: 'T1',
          prompt: '가장 빠른 기기는?',
          options: ['A', 'B'],
          answer: '2',
          errorClause: null,
          correction: null,
          explanation: 'B가 5로 가장 빠르다.',
        ),
      ],
    );
    String? saved;
    await pump(
      t,
      InformaticsPracticeScreen(
        practice: practice,
        stage: InformaticsPracticeStage.evidence,
        onSubmitted: (score) async {
          saved = '${score.correct}/${score.total}';
          return '호롱의 구슬 +1';
        },
      ),
    );
    expect(find.byType(AssessmentScreen), findsOneWidget);
    final ctx = t.element(k('informatics-source-T1'));
    expect(Theme.of(ctx).brightness, Brightness.light);
    expect(k('informatics-chart-T1'), findsOneWidget);
    expect(k('informatics-table-T1'), findsOneWidget);
    for (final text in ['자료 1 · 전송 속도', '세 기기의 전송 속도를 비교했다.', '기기', 'A · 3']) {
      final color = paintedColor(t, find.text(text).first);
      expect(color, PaperTokens.ink, reason: text);
      expect(PaperTokens.contrast(color!, PaperTokens.card), greaterThan(4.5));
    }
    expect(find.text('정보'), findsOneWidget);
    await tap(t, 'assessment-choice-1');
    await tap(t, 'assessment-choice-1');
    expect(k('assessment-feedback'), findsOneWidget);
    await tap(t, 'assessment-next');
    expect(saved, '1/1');
    expect(find.text('호롱의 구슬 +1'), findsOneWidget);
    expect(k('assessment-exit'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('informatics OX: X asks for the wrong phrase, then explains', (
    t,
  ) async {
    const practice = InformaticsPractice('INF-01', {}, {}, [
      (
        id: 'O1',
        stage: InformaticsPracticeStage.ox,
        sourceId: null,
        prompt: '광섬유는 바다 밑에 설치할 수 있고, 구리선을 따라 전기 신호만 보낸다.',
        options: ['구리선을 따라 전기 신호만 보낸다', '바다 밑에 설치할 수 있고'],
        answer: 'X',
        errorClause: 1,
        correction: '빛 신호를 보낸다',
        explanation: '광섬유는 빛 신호를 전송해요.',
      ),
    ]);
    await pump(
      t,
      const InformaticsPracticeScreen(
        practice: practice,
        stage: InformaticsPracticeStage.ox,
      ),
    );
    expect(
      t.getSize(k('assessment-choice-0')).height,
      greaterThanOrEqualTo(120),
    );
    await tap(t, 'assessment-choice-1');
    expect(k('assessment-phrase-0'), findsNothing);
    await tap(t, 'assessment-choice-1');
    // 구절은 문장 속 순서대로: 0 = 바다 밑…, 1 = 구리선…
    expect(
      find.descendant(
        of: k('assessment-phrase-1'),
        matching: find.text('구리선을 따라 전기 신호만 보낸다'),
      ),
      findsOneWidget,
    );
    await tap(t, 'assessment-phrase-1');
    expect(k('assessment-feedback'), findsNothing);
    await tap(t, 'assessment-phrase-1');
    expect(k('assessment-feedback'), findsOneWidget);
    expect(find.text('정답이에요 ✓'), findsOneWidget);
    expect(find.textContaining('고칠 부분: 구리선을 따라'), findsOneWidget);
    expect(find.textContaining('바르게 고치면: 빛 신호를 보낸다'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
