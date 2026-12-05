// 자료 카드(자료: 줄) 공통 검사 — 넣은 카드가 같은 쪽의 다른 그림에 덮여 사라지지 않았는지(2026-12-05 11:25).
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_source.dart';

import 'mid_social_math_units.dart';

void main() {
  test('원고의 자료 줄 수 + 자동 사례 카드 수 = 개념 계획 속 자료 카드 수(덮인 카드 없음)', () {
    for (final u in kMidSocMathUnitIds) {
      final ms = midSocMathStyleFor(u)!;
      var cards = 0, autos = 0;
      for (final n in ms.nodes.where((n) => n.lesson != null)) {
        final plan = n.lesson!();
        for (final st in plan.steps) {
          for (final b in st.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure && f.name == 'msoc_source') {
              expect(MidSocSources.of(f.args.first), isNotNull, reason: '$u ${n.label}');
              cards++;
            }
            if (b.speech.contains('왼쪽 사례를 먼저 읽어 봐요')) autos++;
          }
        }
      }
      expect(cards, greaterThanOrEqualTo(autos), reason: '$u: 자동 사례 카드 안내만 있고 카드가 없음');
      final manual = kMidSocManualSourceCount[u] ?? 0;
      expect(cards - autos, greaterThanOrEqualTo(manual), reason: '$u: 손으로 넣은 자료 카드가 덮임');
    }
  });
}

/// 손으로 넣은 `자료:` 줄 수(tool/src_edits/*). 바꾸면 여기도.
const kMidSocManualSourceCount = {'ms2-01': 13 + 7, 'ms2-02': 6};
