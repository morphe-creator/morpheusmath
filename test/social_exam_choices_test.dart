// 중등·초등 사회 시험용 객관식: 보기 5개 · 정답 1개 (O/X 예외)
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/exam_choice_pad.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/elem_social_adapter.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/mid_social_v2_adapter.dart';

void main() {
  for (final a in [MidSocialV2Adapter(), ElemSocialAdapter()]) {
    test('${a.label}: 시험용 객관식은 보기 5개 · 중복 없음 · 정답 1개 (O/X 제외)', () {
      for (final u in a.units) {
        for (final s in u.sources) {
          for (var i = 0; i < s.capacity; i++) {
            final p = s.problemAt(i);
            if (!p.isChoice || isOxChoices(p.choices) || isGaNaDaChoices(p.choices)) continue;
            final tag = '${u.id} · ${p.stem}';
            expect(p.choices.length, 5, reason: tag);
            expect(p.choices.toSet().length, 5, reason: '중복 $tag');
            expect(p.answerIndex, inInclusiveRange(0, 4), reason: tag);
          }
        }
      }
    });
  }
}