import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/main/data/annex_path_progress.dart';
import 'package:morpheusmath/features/main/domain/annex_hangul_trace_judge.dart';
import 'package:morpheusmath/features/main/presentation/annex_level_play_screen.dart';

const pad = Size(420, 220);

List<Offset> line(Offset a, Offset b) => [
      for (var i = 0; i <= 20; i++) Offset.lerp(a, b, i / 20)!,
    ];

List<Offset> poly(List<Offset> pts) => [
      for (var i = 1; i < pts.length; i++) ...line(pts[i - 1], pts[i]),
    ];

/// ㅏ : 세로 기둥 + 오른쪽 가지, 칸 가운데.
List<List<Offset>> goodA() => [
      line(const Offset(190, 40), const Offset(190, 185)),
      line(const Offset(190, 112), const Offset(250, 112)),
    ];

void main() {
  group('별관 한글 따라쓰기 판정', () {
    test('제대로 쓴 ㅏ는 통과하고 칭찬한다', () {
      final r = AnnexHangulTraceJudge.judge(
        target: 'ㅏ',
        strokes: goodA(),
        padSize: pad,
        attempt: 1,
      );
      expect(r.verdict, AnnexTraceVerdict.good, reason: '${r.message} c=${r.coverage} p=${r.precision}');
      expect(r.message, contains('잘'));
    });

    test('빈 칸은 다시 써 보게 한다', () {
      final r = AnnexHangulTraceJudge.judge(
        target: 'ㄱ',
        strokes: const [],
        padSize: pad,
        attempt: 1,
      );
      expect(r.verdict, AnnexTraceVerdict.retry);
      expect(r.issue, AnnexTraceIssue.empty);
    });

    test('너무 작게 찍은 점은 크게 쓰라고 알려 준다', () {
      final r = AnnexHangulTraceJudge.judge(
        target: 'ㄴ',
        strokes: [
          [const Offset(200, 100), const Offset(204, 103), const Offset(207, 101)],
        ],
        padSize: pad,
        attempt: 1,
      );
      expect(r.verdict, AnnexTraceVerdict.retry);
      expect(r.issue, AnnexTraceIssue.tooSmall);
      expect(r.message, contains('크게'));
    });

    test('ㅏ 자리에 가로줄만 그으면 빠진 곳을 짚어 준다', () {
      final r = AnnexHangulTraceJudge.judge(
        target: 'ㅏ',
        strokes: [line(const Offset(120, 110), const Offset(300, 110))],
        padSize: pad,
        attempt: 1,
      );
      expect(r.verdict, AnnexTraceVerdict.retry, reason: '${r.message} c=${r.coverage} p=${r.precision}');
      expect(r.highlight, isNotNull);
    });

    test('칸을 가득 채운 낙서는 글자 모양을 따라 쓰라고 한다', () {
      final scribble = <Offset>[];
      for (var i = 0; i <= 200; i++) {
        final t = i / 200;
        scribble.add(Offset(40 + 340 * t, 110 + 90 * math.sin(t * 40)));
      }
      final r = AnnexHangulTraceJudge.judge(
        target: 'ㅁ',
        strokes: [scribble],
        padSize: pad,
        attempt: 1,
      );
      expect(r.passed, isFalse, reason: '${r.message} c=${r.coverage} p=${r.precision}');
    });

    test('두 번 넘게 다시 썼는데 어느 정도 모양이면 격려하며 통과한다', () {
      // 세로 기둥만 쓴 ㅏ: 첫 시도는 교정, 세 번째 시도에는 격려 통과.
      final partial = [line(const Offset(190, 40), const Offset(190, 185))];
      final first = AnnexHangulTraceJudge.judge(
        target: 'ㅏ',
        strokes: partial,
        padSize: pad,
        attempt: 1,
      );
      expect(first.verdict, AnnexTraceVerdict.retry, reason: 'c=${first.coverage} p=${first.precision}');
      final third = AnnexHangulTraceJudge.judge(
        target: 'ㅏ',
        strokes: partial,
        padSize: pad,
        attempt: 3,
      );
      expect(third.verdict, AnnexTraceVerdict.encouraged, reason: 'c=${third.coverage} p=${third.precision}');
    });

    test('여러 글자 낱말과 받침 글자도 본보기가 만들어진다', () {
      for (final t in ['ㄱ', 'ㄴ', 'ㅁ', 'ㅗ', 'ㅜ', '가', '나', '모', '밥', '집', '공', '나비', '수박', '토끼', '구름', '사과']) {
        final r = AnnexHangulTraceJudge.judge(
          target: t,
          strokes: const [],
          padSize: pad,
          attempt: 1,
        );
        expect(r.issue, AnnexTraceIssue.empty, reason: t);
      }
    });
  });

  group('별관 한글 따라쓰기 화면', () {
    Future<void> open(WidgetTester tester, Size size, {AnnexPathKind path = AnnexPathKind.hangul, int level = 2}) async {
      SharedPreferences.setMockInitialValues({'left_handed': false});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: AnnexLevelPlayScreen(path: path, level: level, initialStep: 2),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> draw(WidgetTester tester, List<List<Offset>> strokes) async {
      final rect = tester.getRect(find.byKey(const Key('annex-trace-pad')));
      // 판정 좌표는 글씨판 기준이므로 판 가운데에 맞춰 옮긴다.
      final shift = rect.center - pad.center(Offset.zero);
      for (final s in strokes) {
        final g = await tester.startGesture(s.first + shift);
        for (final p in s.skip(1)) {
          await g.moveTo(p + shift);
        }
        await g.up();
        await tester.pump();
      }
    }

    testWidgets('폰 가로 840x380에서 안내가 글씨판 위에 있고 넘치지 않는다', (tester) async {
      await open(tester, const Size(840, 380));
      final guide = tester.getRect(find.byKey(const Key('annex-trace-guide-outside')));
      final padRect = tester.getRect(find.byKey(const Key('annex-trace-pad')));
      expect(guide.bottom, lessThanOrEqualTo(padRect.top + 1));
      expect(padRect.height, greaterThan(150));
      expect(find.text('① 점선 따라 써 보기'), findsOneWidget);
      expect(find.byKey(const Key('annex-trace-stickers')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('빈 칸에서 다 썼어요를 누르면 교정 힌트가 나오고 단계가 넘어가지 않는다', (tester) async {
      await open(tester, const Size(840, 380));
      await tester.tap(find.byKey(const Key('annex-trace-done-btn')));
      await tester.pump();
      expect(find.byKey(const Key('annex-trace-hint')), findsOneWidget);
      expect(find.text('① 점선 따라 써 보기'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('잘 쓰면 도장이 찍히고 다음 단계로 넘어간다', (tester) async {
      await open(tester, const Size(1280, 800));
      await draw(tester, goodA());
      await tester.tap(find.byKey(const Key('annex-trace-done-btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('annex-trace-stamp')), findsOneWidget);
      await tester.tap(find.byKey(const Key('annex-trace-next-btn')));
      await tester.pump();
      expect(find.text('② 반짝이를 따라 써 보기'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('세 단계를 모두 통과하면 낱말 카드와 스티커가 나오고 다음 글자로 간다', (tester) async {
      await open(tester, const Size(840, 380));
      for (final stage in ['① 점선 따라 써 보기', '② 반짝이를 따라 써 보기', '③ 스스로']) {
        expect(find.textContaining(stage), findsOneWidget);
        await draw(tester, goodA());
        await tester.tap(find.byKey(const Key('annex-trace-done-btn')));
        await tester.pump();
        expect(find.byKey(const Key('annex-trace-stamp')), findsOneWidget, reason: stage);
        await tester.tap(find.byKey(const Key('annex-trace-next-btn')));
        await tester.pump();
      }
      expect(find.byKey(const Key('annex-trace-word-card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('annex-trace-next-btn')));
      await tester.pump();
      expect(find.text('① 점선 따라 써 보기'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('800x360에서도 글씨판과 버튼이 넘치지 않는다', (tester) async {
      await open(tester, const Size(800, 360));
      final padRect = tester.getRect(find.byKey(const Key('annex-trace-pad')));
      final btn = tester.getRect(find.byKey(const Key('annex-trace-done-btn')));
      expect(btn.bottom, lessThanOrEqualTo(360));
      expect(padRect.height, greaterThan(120));
      expect(tester.takeException(), isNull);
    });

    testWidgets('숫자 길 따라쓰기는 기존 세 번 쓰기를 그대로 둔다', (tester) async {
      await open(tester, const Size(1280, 800), path: AnnexPathKind.number, level: 1);
      expect(find.textContaining('(1/3)'), findsNWidgets(2));
    });
  });
}
