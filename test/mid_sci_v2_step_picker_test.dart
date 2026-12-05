// 과학 v2 개념 틀: 아래 단계 칩 줄 대신 상단 바 「2/4 단계 이름 ▾」 칩 하나(t3232u · 2026-12-05).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'mid_sci_v2_test_helpers.dart';

void main() {
  for (final size in const [Size(1280, 800), Size(800, 360), Size(915, 412)]) {
    for (final sc in const [1.0, 1.3]) {
      testWidgets('상단 단계 칩 · 목록 팝업 · 고르면 이동 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (t) async {
        ElemPageMotion.enabled = false;
        final node = g3u17.mathStyle!.nodes.first;
        final plan = node.lesson!();
        await pumpMidSciV2(t, MathConceptNodeScreen(unit: g3u17, node: node), size, sc);
        // 아래 칩 줄은 없고, 상단 칩이 지금 단계를 보여요.
        expect(find.byKey(const ValueKey('elem-step-bar')), findsNothing);
        expect(find.byKey(const ValueKey('elem-step-picker')), findsOneWidget);
        expect(t.widget<Text>(find.byKey(const ValueKey('elem-step-current'))).data, '시작');
        await t.tap(find.byKey(const ValueKey('elem-step-picker')));
        for (var i = 0; i < 10; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        final r = t.getRect(find.byKey(const ValueKey('elem-step-chip-2')));
        expect(r.left >= 0 && r.right <= size.width && r.bottom <= size.height, isTrue, reason: '목록이 화면 안: $r');
        for (var i = 0; i < plan.steps.length; i++) {
          expect(find.byKey(ValueKey('elem-step-chip-$i')), findsOneWidget, reason: 'item $i');
        }
        await t.tap(find.byKey(const ValueKey('elem-step-chip-2')));
        await t.pump(const Duration(milliseconds: 600));
        final label = t.widget<Text>(find.byKey(const ValueKey('elem-step-current'))).data!;
        expect(label, startsWith('2/'));
        expect(t.takeException(), isNull);
        t.view.resetPhysicalSize();
      });
    }
  }
}
