// 인과 흐름판(CausalLessonPlayer)을 테스트에서 끝까지 넘기는 도우미.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

/// 흐름판을 끝까지 넘긴다(예상 질문은 차례로 눌러 정답 찾기, 조작은 스위치 켜기 · 슬라이더 끝까지).
Future<int> playCausal(WidgetTester t) async {
  var beats = 0;
  for (var guard = 0; guard < 80; guard++) {
    final st = t.state<CausalLessonPlayerState>(find.byType(CausalLessonPlayer));
    if (!st.canAdvance) {
      for (var i = 0; i < 5 && !st.canAdvance; i++) {
        final c = find.byKey(ValueKey('causal-choice-$i'));
        if (c.evaluate().isEmpty) break;
        await t.ensureVisible(c);
        await t.pumpAndSettle();
        await t.tap(c, warnIfMissed: false);
        await t.pumpAndSettle();
      }
      for (var k = 0; k < 4 && !st.canAdvance; k++) {
        final knob = find.byKey(ValueKey('causal-knob-$k'));
        if (knob.evaluate().isEmpty) break;
        if (t.widget(knob) is Slider) {
          await t.ensureVisible(knob);
          await t.pumpAndSettle();
          await t.drag(knob, const Offset(800, 0));
        } else {
          await t.ensureVisible(knob);
          await t.pumpAndSettle();
          await t.tap(knob);
        }
        await t.pumpAndSettle();
      }
      expect(st.canAdvance, isTrue, reason: '블록 ${st.block} 마디 ${st.beat}에서 잠김이 풀리지 않음');
    }
    expect(t.takeException(), isNull);
    final last = find.textContaining('개념 끝!').evaluate().isNotEmpty;
    await t.tap(find.byKey(const ValueKey('causal-next')));
    await t.pumpAndSettle();
    beats++;
    if (last) return beats;
  }
  fail('흐름판을 끝내지 못함');
}

