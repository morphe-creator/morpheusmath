// 초등 연산 1단계: 오답·모순 문항이 다시 생기지 않는지.
// 레벨마다 generate(id, 400)을 한 번만 호출한다.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

const _n = 400;

final _intTok = RegExp(r'\d+');
final _decTok = RegExp(r'(?<![\d])\d+\.\d+');

int _maxInt(String s) {
  var max = 0;
  for (final m in _intTok.allMatches(s)) {
    final v = int.tryParse(m[0]!);
    if (v != null && v > max) max = v;
  }
  return max;
}

bool _hasTrailingZeroDecimal(String s) {
  for (final m in _decTok.allMatches(s)) {
    if (m[0]!.endsWith('0')) return true;
  }
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final g = MathProblemGenerator();

  test('E-ADD-21 답은 1 이상', () {
    for (final p in g.generate('E-ADD-21', _n)) {
      final n = int.tryParse(p.answer.trim());
      expect(n, isNotNull, reason: p.question);
      expect(n!, greaterThanOrEqualTo(1), reason: '${p.question} → ${p.answer}');
    }
  });

  test('sub_18에 약분 전 문구가 없다', () {
    for (final p in g.generate('sub_18', _n)) {
      expect(p.question.contains('약분 전'), isFalse, reason: p.question);
    }
  });

  test('E-DM-02에 단위×단위·분자끼리 문항이 없다', () {
    for (final p in g.generate('E-DM-02', _n)) {
      expect(p.question.contains('kg ×'), isFalse, reason: p.question);
      expect(p.question.contains('L ×'), isFalse, reason: p.question);
      expect(p.question.contains('m ×'), isFalse, reason: p.question);
      expect(p.question.contains('분자끼리'), isFalse, reason: p.question);
    }
  });

  test('E-ADD-20은 네 자리 이상이고 무의미한 괄호가 없다', () {
    for (final p in g.generate('E-ADD-20', _n)) {
      expect(p.question.contains('괄호 없이 같은 값'), isFalse, reason: p.question);
      expect(
        _maxInt(p.question),
        greaterThanOrEqualTo(1000),
        reason: p.question,
      );
    }
  });

  test('E-NUM-02에 끝자리 0 소수가 없다', () {
    for (final p in g.generate('E-NUM-02', _n)) {
      expect(
        _hasTrailingZeroDecimal('${p.question} ${p.answer} ${p.explanation}'),
        isFalse,
        reason: p.question,
      );
    }
  });

  test('E-DIV-10에 예/아니오 코드가 없고 검산 나머지는 0이 아니다', () {
    var quot = 0;
    for (final p in g.generate('E-DIV-10', _n)) {
      expect(p.question.contains('1=예'), isFalse, reason: p.question);
      if (p.question.contains('검산')) {
        expect(p.answer.trim(), isNot('0'), reason: p.question);
      }
      expect(p.question.contains('나눗셈의 나머지'), isFalse, reason: p.question);
      if (p.question.contains('몫') || p.question.contains('묶음')) quot++;
    }
    expect(quot, inInclusiveRange(100, 220));
  });

  test('구구단 곱셈·나눗셈은 한 바퀴 안에서 배수를 고르게 낸다', () {
    for (final id in ['mul_07', 'mul_12', 'div_07', 'div_12']) {
      final questions = g.generate(id, 20).map((p) => p.question).toList();
      expect(questions.length, 20, reason: id);
      for (var i = 0; i < questions.length - 1; i++) {
        expect(questions[i], isNot(questions[i + 1]), reason: id);
      }
      final firstRound = questions.take(id.endsWith('07') ? 9 : 10).toSet();
      expect(firstRound.length, id.endsWith('07') ? 9 : 10, reason: id);
    }
  });

  test('문장제는 완결 문장이고 숫자-조사 띄어쓰기가 없다', () {
    final josaGap = RegExp(r'\d [에의을를이가은는와과인로](?![가-힣])');
    final ids = [
      'E-ADD-24',
      'E-SUB-20',
      'sub_13',
      'sub_15',
      'add_14',
      'sub_14',
      'E-DIV-10',
      'E-NUM-06',
      'E-RND-02',
      'E-RND-03',
      'E-RND-04',
      'E-RND-05',
      'add_13',
      'add_17',
      'sub_17',
      'E-DM-01',
      'E-DM-03',
      'E-DD-02',
      'E-ADD-22',
    ];
    for (final id in ids) {
      for (final p in g.generate(id, _n)) {
        final blob = '${p.question}\n${p.explanation}';
        expect(josaGap.hasMatch(blob), isFalse, reason: '$id $blob');
        expect(blob.contains('남은 개는'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('썼다.'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('나눠줌'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('문장을 식으로'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('을에서'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('를에서'), isFalse, reason: '$id ${p.question}');
        expect(blob.contains('을에 '), isFalse, reason: '$id ${p.question}');
      }
    }
  });

  test('자료·그래프 문제에 불필요한 이중 줄바꿈이 없다', () {
    for (final id in ['E-DATA-02', 'E-DATA-03', 'E-DATA-04']) {
      for (final p in g.generate(id, 80)) {
        expect(
          p.question.contains('\n\n'),
          isFalse,
          reason: '$id ${p.question}',
        );
      }
    }
  });

  test('비율·백분율 심화 유형이 고정 문항만 반복하지 않는다', () {
    for (final id in [
      'E-PCT-05',
      'E-RT-06',
      'E-RT-07',
      'E-RT-09',
      'E-PCT-07',
      'E-PCT-08',
      'E-PCT-11',
    ]) {
      final questions = g.generate(id, 30).map((p) => p.question).toSet();
      expect(questions.length, greaterThan(2), reason: id);
    }
  });

  bool isPlainOpsLevel(String id) =>
      id.startsWith('add_') ||
      id.startsWith('sub_') ||
      id.startsWith('mul_') ||
      id.startsWith('div_') ||
      id.startsWith('E-FM-') ||
      id.startsWith('E-FD-') ||
      id.startsWith('E-ADD-') ||
      id.startsWith('E-SUB-') ||
      id.startsWith('E-MUL-') ||
      id.startsWith('E-DIV-') ||
      id.startsWith('E-NUM-') ||
      id.startsWith('E-DM-') ||
      id.startsWith('E-DD-') ||
      id.startsWith('E-RND-') ||
      id.startsWith('E-MIX-');

  test(
    '초등 연산 풀이는 1–3줄이고 상용구가 없다',
    () {
      final ids = allSkillLevels
          .where(
            (l) =>
                l.gradeBand == GradeBand.elementary && isPlainOpsLevel(l.id),
          )
          .map((l) => l.id)
          .toList();
      expect(ids, isNotEmpty);
      for (final id in ids) {
        for (final p in g.generate(id, _n)) {
          final expl = p.explanation;
          expect(expl.contains('쉽게 따라하기'), isFalse, reason: '$id ${p.question}');
          expect(expl.contains('【적용공식】'), isFalse, reason: '$id ${p.question}');
          expect(expl.contains('<<<LEFT>>>'), isFalse, reason: '$id ${p.question}');
          final lines = expl
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();
          expect(lines, isNotEmpty, reason: '$id ${p.question}');
          expect(
            lines.length,
            lessThanOrEqualTo(3),
            reason: '$id ${p.question} expl=$expl',
          );
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test('중등 레벨 풀이 틀은 그대로다', () {
    final ps = g.generate('M-DIVM-14', 8);
    expect(ps, isNotEmpty);
    final blob = ps.map((p) => p.explanation).join('\n');
    expect(
      blob.contains('【적용공식】') || blob.contains('<<<LEFT>>>'),
      isTrue,
      reason: ps.first.explanation,
    );
  });
}
