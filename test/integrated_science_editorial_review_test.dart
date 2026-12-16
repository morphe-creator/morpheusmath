import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/stars_assessment.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/planet_assessment.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/spectrum_assessment.dart';

void main() {
  test('단원별 평가 JSON 19개, 문항 342개와 개념 대화 19개를 읽는다', () {
    var count = 0;
    final ids = <String>{};
    for (var n = 1; n <= 19; n++) {
      final id = 'SCI2-${n.toString().padLeft(2, '0')}';
      final plan = parseScienceTxt(
        File('$science2FinalDirectory$id.txt').readAsStringSync(),
        id,
      );
      expect(plan.steps, isNotEmpty);
      final assessment = parseScience2Assessment(
        File('$science2FinalDirectory${id}_assessment.json').readAsStringSync(),
        id,
      );
      final questions = [
        ...assessment.ox,
        ...assessment.evidence,
        ...assessment.first,
        ...assessment.second,
      ];
      expect(questions, hasLength(18));
      for (final q in questions) {
        expect(ids.add(q.id), isTrue, reason: q.id);
        expect(q.explanation.trim(), isNotEmpty, reason: q.id);
        if (q.correctOption != null) {
          expect(q.optionFeedback, hasLength(5), reason: q.id);
          expect(q.options.toSet(), hasLength(5), reason: q.id);
        }
        count++;
      }
    }
    expect(count, 342);
  });

  test('중화열 문제와 보기가 농도·열손실 조건과 일치한다', () {
    const id = 'SCI2-09';
    final banks = parseScience2Assessment(
      File('$science2FinalDirectory${id}_assessment.json').readAsStringSync(),
      id,
    );
    final q = banks.second.singleWhere((q) => q.id == '$id-P2-02');
    expect(
      q.prompt,
      allOf(contains('0.40 mol/L'), contains('밀도와 비열'), contains('열 손실')),
    );
    expect(q.options[q.correctOption!], contains('중화열은 같지만'));
    expect(q.explanation, allOf(contains('0.020 mol'), contains('150 mL')));
    expect(q.optionFeedback[q.correctOption!], contains('같은 열'));
  });

  test('스펙트럼·별의 진화·태양계의 도식 전용 OX 54문항을 읽는다', () {
    final items = [...spectrumOx, ...starAssessment.ox, ...planetAssessment.ox];
    expect(items, hasLength(54));
    expect(items.map((q) => q.id).toSet(), hasLength(54));
    for (final q in items) {
      expect(q.explanation, isNotEmpty, reason: q.id);
      if (q.isTrue) continue;
      expect(q.correction, isNotEmpty, reason: q.id);
    }
    for (final id in ['S06-OX2', 'S06-OX4', 'S06-OX6']) {
      final q = spectrumOx.singleWhere((q) => q.id == id);
      expect(q.sentences, hasLength(3), reason: id);
      expect(q.falseSentence, q.falseClause, reason: id);
    }
  });
}
