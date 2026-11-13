import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';

/// 고1(공통수학1·2) 생성기 고유 문항·해설 길이 감사. 실패 조건은 너무 빡세지 않게,
/// 고유 문항이 현저히 부족한 단원만 잡는다.
void main() {
  test('고1 단원 고유 문항 비율', () {
    final gen = MathProblemGenerator();
    final ids = [
      ...CurriculumProgressTree.levelsFor(
        CurriculumProgressTab.commonMath1,
      ).map((l) => l.id),
      ...CurriculumProgressTree.levelsFor(
        CurriculumProgressTab.commonMath2,
      ).map((l) => l.id),
    ];
    expect(ids, isNotEmpty);
    final weak = <String>[];
    final empty = <String>[];
    final shortExpl = <String>[];
    final need20 = <String>[];
    for (final id in ids) {
      final ps = gen.generate(id, 24);
      if (ps.isEmpty) {
        empty.add(id);
        continue;
      }
      final unique = ps.map((p) {
        final stem = p.question.split('\n1.').first;
        // H-FN-03은 발문은 같고 보기 조합으로 유형을 다양화하므로
        // 보기 집합까지 포함해 고유성을 계산한다.
        if (id == 'H-FN-03') {
          final choices = RegExp(r'^\s*\d+\.\s*(.+)$', multiLine: true)
              .allMatches(p.question)
              .map((m) => m.group(1)!.trim())
              .toList()
            ..sort();
          return '$stem|${choices.join('|')}';
        }
        return stem;
      }).toSet().length;
      final short = ps.where((p) => p.explanation.trim().length < 12).length;
      if (unique < 20) weak.add('$id unique=$unique/24');
      if (short >= 8) shortExpl.add('$id shortExpl=$short');
      final prefix = id.split('-').take(2).join('-');
      const expand = {
        'H-FN',
        'H-POLY',
        'H-SET',
        'H-PROP',
        'H-EQ',
        'H-MAT',
        'H-CPX',
      };
      if (expand.contains(prefix) && unique < 20) {
        need20.add('$id unique=$unique');
      }
    }
    // ignore: avoid_print
    print('wrap-cycle uniqueness:\n${weak.join('\n')}');
    // ignore: avoid_print
    print('short explanations:\n${shortExpl.join('\n')}');
    // ignore: avoid_print
    print('empty: $empty');
    expect(empty, isEmpty);
    expect(need20, isEmpty, reason: need20.join('\n'));
  });

  test('H-EQ-08 은 가중 절댓값 문항이지 x>0 폴백이 아니다', () {
    final ps = MathProblemGenerator().generate('H-EQ-08', 8);
    expect(ps.length, greaterThanOrEqualTo(4));
    for (final p in ps) {
      expect(p.question.contains('|'), isTrue, reason: p.question);
      expect(p.question.contains('x > 0 의 해는?'), isFalse);
    }
  });

  test('H-PROP-04~07 고유 문항 20개 이상', () {
    final gen = MathProblemGenerator();
    for (final id in ['H-PROP-04', 'H-PROP-05', 'H-PROP-06', 'H-PROP-07']) {
      final ps = gen.generate(id, 24);
      final unique = ps.map((p) => p.question.split('\n1.').first).toSet().length;
      expect(unique, greaterThanOrEqualTo(20), reason: '$id unique=$unique');
    }
  });
}
