// 중사1-04 산지 개념(ms1-04-s1): 원인 사슬 + 판 충돌 · 침식 움직임.
// 생각 열기 · 문답에서는 답을 숨기고(그림 그대로), 풀이 마디마다 사슬 칸이 열리며 예시까지 남는다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_concept_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Widget> _app(Widget home, {double scale = 1, bool reduce = false}) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      midSocialProgressProvider.overrideWithValue(MidSocialProgressStore(prefs: prefs)),
    ],
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reduce),
        child: child!,
      ),
      home: home,
    ),
  );
}

Future<void> _settle(WidgetTester t, [int ms = 2400]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _settle(t);
}

String _count(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('causal-chain-count'))).data!;

void main() {
  final u = MidSocialCourses.unitById('ms1-04')!;
  final s = u.steps.first;

  test('ms1-04-s1 데이터: 사슬 5칸(원인 → 과정 → 결과 → 과정 → 결과), 움직임 2개, 나머지 개념은 사슬 없음', () {
    expect(s.chain, isNotNull);
    expect(s.chain!.nodes.map((n) => n.role).toList(),
        [CausalRole.cause, CausalRole.process, CausalRole.result, CausalRole.process, CausalRole.result]);
    expect(s.motions.map((m) => m.kind).toList(), [CausalMotionKind.plateCollision, CausalMotionKind.erosion]);
    final parts = midSocChunks(s.point).length;
    for (final n in s.chain!.nodes) {
      expect(n.at, lessThan(parts), reason: '${n.label}: 풀이 마디 안에서 열려야 해요');
    }
    // 칸은 그 내용을 말하는 풀이 마디에서 열린다(먼저 보여 주지 않기)
    final chunks = midSocChunks(s.point);
    expect(chunks[s.chain!.nodes[0].at!], contains('부딪치'));
    expect(chunks[s.chain!.nodes[1].at!], contains('솟아올라'));
    expect(chunks[s.chain!.nodes[2].at!], contains('신기 습곡 산지'));
    expect(chunks[s.chain!.nodes[3].at!], contains('비바람에 깎여'));
    expect(chunks[s.chain!.nodes[4].at!], contains('고기 습곡 산지'));
    for (final st in u.steps.skip(1)) {
      expect(st.chain, isNull);
    }
  });

  for (final (size, scale) in [(const Size(800, 360), 1.0), (const Size(800, 360), 1.3), (const Size(915, 412), 1.3), (const Size(1280, 800), 1.3)]) {
    testWidgets('문답 전에는 답을 숨기고, 풀이 마디마다 칸이 열리며 예시까지 남는다 · ${size.width.toInt()}×${size.height.toInt()} × $scale', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(await _app(MidSocialConceptScreen(unit: u), scale: scale));
      await _settle(t);
      // 생각 열기: 그림 + 사슬은 모두 「?」
      expect(find.byKey(ValueKey('mid-soc-concept-art-${s.id}')), findsOneWidget);
      expect(find.byKey(const ValueKey('causal-motion')), findsNothing);
      expect(_count(t), '0/5');
      await _tap(t, 'mid-soc-concept-next');
      // 문답: 아직 숨김
      expect(_count(t), '0/5');
      expect(find.byKey(const ValueKey('causal-motion')), findsNothing);
      await _tap(t, 'mid-soc-check-${s.check!.answer}');
      await _tap(t, 'mid-soc-concept-next');
      // 풀이 1: 충돌 움직임 + 원인 · 과정 2칸(결과 칸은 아직 「?」)
      expect(_count(t), '2/5');
      expect(find.byKey(const ValueKey('causal-motion-paint-plateCollision')), findsOneWidget);
      final parts = midSocChunks(s.point).length;
      final seen = <String>[_count(t)];
      for (var p = 1; p < parts; p++) {
        await _tap(t, 'mid-soc-concept-next');
        seen.add(_count(t));
      }
      expect(seen, ['2/5', '3/5', '3/5', '5/5', '5/5', '5/5'].take(parts).toList());
      expect(find.byKey(const ValueKey('causal-motion-paint-erosion')), findsOneWidget);
      // 예시 마디에서도 사슬이 남는다
      await _tap(t, 'mid-soc-concept-next');
      expect(_count(t), '5/5');
      expect(t.takeException(), isNull);
      // 다음 개념(하천)에는 사슬이 없다
      await _tap(t, 'mid-soc-concept-next');
      expect(find.byKey(const ValueKey('causal-chain-card')), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('움직임 줄이기: 풀이 1 마디로 넘어가자마자 산이 다 솟은 모습 · 열린 칸도 바로 다 보임', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(await _app(MidSocialConceptScreen(unit: u), reduce: true));
    await _settle(t, 400);
    await _tap(t, 'mid-soc-concept-next');
    await _tap(t, 'mid-soc-check-${s.check!.answer}');
    final f = find.byKey(const ValueKey('mid-soc-concept-next'));
    await t.tap(f);
    await t.pump();
    final p = t.widget<CustomPaint>(find.byKey(const ValueKey('causal-motion-paint-plateCollision'))).painter! as CausalMotionPainter;
    expect(p.t, 1);
    for (var i = 0; i < 2; i++) {
      final o = t.widget<Opacity>(find.ancestor(of: find.byKey(ValueKey('causal-node-$i')), matching: find.byType(Opacity)).first);
      expect(o.opacity, 1);
    }
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });
}
