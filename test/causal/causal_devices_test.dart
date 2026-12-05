// 공용 인과 장치 시험: 사슬 칸 나타나는 순서 · 마디가 넘어가도 사슬 유지 · 예상 먼저(설명 잠금) · 조작 먼저 · 대비 · 움직임 줄이기.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const _chain = CausalChainSpec(title: '시험 사슬', nodes: [
  CausalNode(CausalRole.cause, '원인 A', detail: 'A 풀이'),
  CausalNode(CausalRole.process, '과정 B', detail: 'B 풀이'),
  CausalNode(CausalRole.result, '결과 C', detail: 'C 풀이'),
]);

const _predict = CausalPredictSpec(
  ask: '어떻게 될까요?',
  choices: ['늘어요', '줄어요', '그대로예요'],
  answer: 1,
  reactions: ['늘어난다고 봤군요. 다시 골라 봐요.', '', '그대로라고 봤군요. 다시 골라 봐요.'],
  right: '맞아요, 줄어요.',
);

final _whatIf = CausalWhatIfSpec(
  title: '스위치',
  knobs: const [CausalKnob(label: '켜기 1', toggle: true), CausalKnob(label: '켜기 2', toggle: true)],
  gauges: [CausalGauge(label: '켠 수', value: (v) => v.where((x) => x >= .5).length.toDouble(), max: 2)],
  caption: (v) => '켠 수 ${v.where((x) => x >= .5).length}',
  goal: (v) => v.every((x) => x >= .5),
);

final _lesson = CausalLessonSpec(badge: '시험', title: '시험 단원', blocks: [
  CausalBlock(title: '블록 1', chain: _chain, beats: [
    const CausalBeat.talk('핵심 먼저예요.', tag: '핵심 먼저'),
    const CausalBeat.predict('먼저 골라 봐요.', _predict),
    const CausalBeat.talk('설명 1이에요. 그래서 A가 생겨요.', reveal: 1),
    const CausalBeat.talk('설명 2예요.'),
    const CausalBeat.talk('설명 3이에요.', reveal: 3),
    CausalBeat.interact('직접 켜 봐요.', _whatIf),
    const CausalBeat.summary('정리예요.'),
  ]),
  CausalBlock(title: '블록 2', beats: [const CausalBeat.talk('두 번째 블록이에요.')]),
]);

Widget _app(Widget child, {bool reduce = false, Size size = const Size(1280, 800), double scale = 1}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: reduce, textScaler: TextScaler.linear(scale)),
        child: child,
      ),
    );

double _opacityOf(WidgetTester t, String key) {
  final o = t.widget<Opacity>(find.ancestor(of: find.byKey(ValueKey(key)), matching: find.byType(Opacity)).first);
  return o.opacity;
}

String _bubble(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('causal-bubble'))).data!;
String _counter(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('causal-beat-counter'))).data!;
String _chainCount(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('causal-chain-count'))).data!;

Future<void> _next(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('causal-next')));
  await t.pumpAndSettle();
}

void main() {
  group('데이터 규칙', () {
    test('causalChunks: 결과 · 결론 문장(그래서 · 따라서 …)과 계산(=)은 앞 문장과 떼지 않는다', () {
      final long = '가' * 70;
      final c = causalChunks('$long 이에요. 그래서 값이 내려가요. ${'나' * 70} 예요. 3 × 2 = 6 이에요.', maxLen: 80);
      expect(c.length, 2);
      expect(c[0].endsWith('그래서 값이 내려가요.'), isTrue);
      expect(c[1].contains('= 6'), isTrue);
      expect(causalChunks('${'가' * 70}요. ${'나' * 70}요.', maxLen: 80).length, 2);
    });

    test('revealedAt: at이 있으면 그 마디, 없으면 고르게 · 범위 밖은 자른다', () {
      const withAt = CausalChainSpec(title: 't', nodes: [
        CausalNode(CausalRole.cause, 'a', at: 0),
        CausalNode(CausalRole.process, 'b', at: 0),
        CausalNode(CausalRole.result, 'c', at: 2),
      ]);
      expect([for (var p = 0; p < 4; p++) withAt.revealedAt(p, 4)], [2, 2, 3, 3]);
      expect([for (var p = 0; p < 3; p++) _chain.revealedAt(p, 3)], [1, 2, 3]);
      expect(_chain.revealedAt(9, 3), 3);
    });

    test('causalMotionFor: 열린 칸 수에 맞는 가장 늦은 움직임', () {
      const ms = [
        CausalMotionSpec(kind: CausalMotionKind.plateCollision, caption: 'a', atReveal: 1),
        CausalMotionSpec(kind: CausalMotionKind.erosion, caption: 'b', atReveal: 4),
      ];
      expect(causalMotionFor(ms, 0), isNull);
      expect(causalMotionFor(ms, 3)!.kind, CausalMotionKind.plateCollision);
      expect(causalMotionFor(ms, 5)!.kind, CausalMotionKind.erosion);
    });
  });

  group('원인 사슬 카드', () {
    testWidgets('칸은 순서대로 열리고(화살표 → 칸), 안 열린 칸은 「?」로 답을 숨긴다', (t) async {
      var n = 0;
      late StateSetter set;
      await t.pumpWidget(_app(StatefulBuilder(builder: (c, s) {
        set = s;
        return Scaffold(body: SizedBox(width: 600, child: CausalChainCard(spec: _chain, revealed: n)));
      })));
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('causal-node-hidden-$i')), findsOneWidget);
      }
      expect(find.text('원인 A'), findsNothing);
      set(() => n = 2);
      await t.pump(const Duration(milliseconds: 60));
      // 아주 처음에는 화살표만 그려지고 칸은 아직
      expect(_opacityOf(t, 'causal-node-0'), lessThan(.2));
      await t.pump(const Duration(milliseconds: 240));
      // 처음 칸이 먼저, 둘째 칸은 아직 덜 나타남
      expect(_opacityOf(t, 'causal-node-0'), greaterThan(.5));
      expect(_opacityOf(t, 'causal-node-1'), lessThan(.2));
      await t.pumpAndSettle();
      expect(_opacityOf(t, 'causal-node-0'), 1);
      expect(_opacityOf(t, 'causal-node-1'), 1);
      expect(find.byKey(const ValueKey('causal-node-hidden-2')), findsOneWidget);
      expect(find.text('결과 C'), findsNothing);
    });

    testWidgets('칸을 누르면 강조되고 한 줄 풀이가 보인다 · 다시 누르면 닫힌다', (t) async {
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 600, child: CausalChainCard(spec: _chain, revealed: 3)))));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('causal-node-detail')), findsNothing);
      await t.tap(find.byKey(const ValueKey('causal-node-1')));
      await t.pumpAndSettle();
      expect(find.text('B 풀이'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('causal-node-1')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('causal-node-detail')), findsNothing);
    });

    testWidgets('움직임 줄이기: 칸이 바로 다 보인다', (t) async {
      var n = 0;
      late StateSetter set;
      await t.pumpWidget(_app(StatefulBuilder(builder: (c, s) {
        set = s;
        return Scaffold(body: SizedBox(width: 600, child: CausalChainCard(spec: _chain, revealed: n)));
      }), reduce: true));
      set(() => n = 3);
      await t.pump();
      for (var i = 0; i < 3; i++) {
        expect(_opacityOf(t, 'causal-node-$i'), 1);
      }
    });

    testWidgets('좁은 칸에서는 세로로 쌓인다', (t) async {
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 220, child: CausalChainCard(spec: _chain, revealed: 3)))));
      await t.pumpAndSettle();
      final a = t.getTopLeft(find.byKey(const ValueKey('causal-node-0')));
      final b = t.getTopLeft(find.byKey(const ValueKey('causal-node-1')));
      expect(b.dy, greaterThan(a.dy));
      expect(t.takeException(), isNull);
    });
  });

  group('움직임', () {
    double paintT(WidgetTester t) =>
        (t.widget<CustomPaint>(find.byKey(const ValueKey('causal-motion-paint-plateCollision'))).painter! as CausalMotionPainter).t;

    testWidgets('판 충돌: 처음엔 벌어져 있다가 끝에는 산이 솟는다(to=1) · 다시 보기', (t) async {
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 500, child: CausalMotionView(spec: CausalMotionSpec(kind: CausalMotionKind.plateCollision, caption: '충돌'))))));
      await t.pump(const Duration(milliseconds: 100));
      expect(paintT(t), lessThan(.2));
      await t.pumpAndSettle();
      expect(paintT(t), 1);
      await t.tap(find.byKey(const ValueKey('causal-motion-replay')));
      await t.pump(const Duration(milliseconds: 50));
      expect(paintT(t), lessThan(.2));
      await t.pumpAndSettle();
    });

    testWidgets('움직임 줄이기: 끝 모습만 바로 그린다', (t) async {
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 500, child: CausalMotionView(spec: CausalMotionSpec(kind: CausalMotionKind.plateCollision, caption: '충돌')))), reduce: true));
      await t.pump();
      expect(paintT(t), 1);
    });
  });

  group('대비 · 만약', () {
    testWidgets('대비 카드: 넓으면 나란히, 좁으면 탭으로 넘겨 본다', (t) async {
      const spec = CausalContrastSpec(
        situation: '같은 상황',
        a: CausalContrastSide(title: '가 개념', rows: [('원인', '가 원인')]),
        b: CausalContrastSide(title: '나 개념', rows: [('원인', '나 원인')]),
        punch: '구별 요령',
      );
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 700, child: CausalContrastCard(spec: spec)))));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('causal-contrast-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('causal-contrast-b')), findsOneWidget);
      await t.pumpWidget(_app(const Scaffold(body: SizedBox(width: 300, child: CausalContrastCard(spec: spec)))));
      await t.pumpAndSettle();
      expect(find.textContaining('가 원인', findRichText: true), findsOneWidget);
      expect(find.textContaining('나 원인', findRichText: true), findsNothing);
      await t.tap(find.byKey(const ValueKey('causal-contrast-tab-1')));
      await t.pumpAndSettle();
      expect(find.textContaining('나 원인', findRichText: true), findsOneWidget);
      expect(find.textContaining('가 원인', findRichText: true), findsNothing);
    });

    testWidgets('만약 카드: 원인을 바꾸면 결과 글이 바뀌고, 목표를 이루면 한 번 알린다', (t) async {
      var goals = 0;
      await t.pumpWidget(_app(Scaffold(body: SizedBox(width: 500, child: CausalWhatIfCard(spec: _whatIf, onGoal: () => goals++)))));
      expect(find.text('켠 수 0'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('causal-knob-0')));
      await t.pumpAndSettle();
      expect(find.text('켠 수 1'), findsOneWidget);
      expect(goals, 0);
      await t.tap(find.byKey(const ValueKey('causal-knob-1')));
      await t.pumpAndSettle();
      expect(goals, 1);
      await t.tap(find.byKey(const ValueKey('causal-knob-1')));
      await t.tap(find.byKey(const ValueKey('causal-knob-1')));
      await t.pumpAndSettle();
      expect(goals, 1);
    });
  });

  group('재생기', () {
    testWidgets('예상 먼저: 맞히기 전에는 설명으로 못 넘어가고, 틀린 보기는 잠기며 그 보기 반응이 나온다', (t) async {
      await t.pumpWidget(_app(CausalLessonPlayer(spec: _lesson)));
      await t.pumpAndSettle();
      await _next(t);
      expect(_counter(t), '2 / 8');
      expect(find.byKey(const ValueKey('causal-predict-ask')), findsOneWidget);
      // 설명(사슬 칸)은 아직 없다
      expect(_chainCount(t), '0/3');
      await _next(t);
      expect(_counter(t), '2 / 8', reason: '예상 전에는 「다음」이 잠긴다');
      await t.tap(find.byKey(const ValueKey('causal-choice-0')));
      await t.pumpAndSettle();
      expect(_bubble(t), _predict.reactions[0]);
      await t.tap(find.byKey(const ValueKey('causal-choice-0')));
      await t.pumpAndSettle();
      expect(_bubble(t), _predict.reactions[0], reason: '잠긴 보기는 다시 눌리지 않는다');
      await _next(t);
      expect(_counter(t), '2 / 8');
      await t.tap(find.byKey(const ValueKey('causal-choice-1')));
      await t.pumpAndSettle();
      expect(_bubble(t), _predict.right);
      await _next(t);
      expect(_counter(t), '3 / 8');
      expect(_bubble(t), startsWith('설명 1'));
      expect(_chainCount(t), '1/3');
    });

    testWidgets('사슬은 마디가 넘어가도 남고 칸 수는 줄지 않는다 · 이전으로 가면 그 마디 상태로', (t) async {
      final key = GlobalKey<CausalLessonPlayerState>();
      await t.pumpWidget(_app(CausalLessonPlayer(key: key, spec: _lesson, initialBeat: 2)));
      await t.pumpAndSettle();
      final seen = <String>[];
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(const ValueKey('causal-chain-card')), findsOneWidget);
        seen.add(_chainCount(t));
        await _next(t);
      }
      expect(seen, ['1/3', '1/3', '3/3']);
      expect(find.byKey(const ValueKey('causal-chain-card')), findsOneWidget, reason: '조작 마디에서도 사슬이 남는다');
      expect(_chainCount(t), '3/3');
      await t.tap(find.byKey(const ValueKey('causal-prev')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('causal-prev')));
      await t.pumpAndSettle();
      expect(_chainCount(t), '1/3');
    });

    testWidgets('조작 먼저: 목표를 이룰 때까지 「다음」이 잠기고, 다음 블록에서는 그 블록 사슬만', (t) async {
      final key = GlobalKey<CausalLessonPlayerState>();
      await t.pumpWidget(_app(CausalLessonPlayer(key: key, spec: _lesson, initialBeat: 5)));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('causal-interact-hint')), findsOneWidget);
      expect(key.currentState!.canAdvance, isFalse);
      await t.tap(find.byKey(const ValueKey('causal-knob-0')));
      await t.tap(find.byKey(const ValueKey('causal-knob-1')));
      await t.pumpAndSettle();
      expect(key.currentState!.canAdvance, isTrue);
      await _next(t);
      await _next(t);
      expect(key.currentState!.block, 1);
      expect(find.byKey(const ValueKey('causal-chain-card')), findsNothing);
    });

    testWidgets('마지막은 「개념 끝!」 → onFinish', (t) async {
      var done = false;
      await t.pumpWidget(_app(CausalLessonPlayer(spec: _lesson, initialBlock: 1, onFinish: () => done = true)));
      await t.pumpAndSettle();
      expect(find.textContaining('개념 끝!'), findsOneWidget);
      await _next(t);
      expect(done, isTrue);
    });

    testWidgets('움직임 줄이기: 마디를 넘기자마자 새 사슬 칸이 다 보인다', (t) async {
      final key = GlobalKey<CausalLessonPlayerState>();
      await t.pumpWidget(_app(CausalLessonPlayer(key: key, spec: _lesson, initialBeat: 3), reduce: true));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('causal-next')));
      await t.pump();
      for (var i = 0; i < 3; i++) {
        expect(_opacityOf(t, 'causal-node-$i'), 1);
      }
    });

    for (final (size, scale) in [(const Size(800, 360), 1.3), (const Size(915, 412), 1.3), (const Size(1280, 800), 1.3)]) {
      testWidgets('가로 ${size.width.toInt()}×${size.height.toInt()} × $scale: 모든 마디 넘침 없음', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final key = GlobalKey<CausalLessonPlayerState>();
        await t.pumpWidget(MaterialApp(
          home: Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: CausalLessonPlayer(key: key, spec: _lesson))),
        ));
        await t.pumpAndSettle();
        for (var guard = 0; guard < 20; guard++) {
          expect(t.takeException(), isNull);
          final st = key.currentState!;
          if (!st.canAdvance) {
            if (find.byKey(const ValueKey('causal-choice-1')).evaluate().isNotEmpty) {
              await t.tap(find.byKey(const ValueKey('causal-choice-1')));
            } else {
              await t.tap(find.byKey(const ValueKey('causal-knob-0')));
              await t.tap(find.byKey(const ValueKey('causal-knob-1')));
            }
            await t.pumpAndSettle();
          }
          if (find.textContaining('개념 끝!').evaluate().isNotEmpty) break;
          await _next(t);
        }
        expect(find.textContaining('개념 끝!'), findsOneWidget);
      });
    }
  });
}
