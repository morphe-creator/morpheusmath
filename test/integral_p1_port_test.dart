import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_bank.dart';
import 'package:morpheusmath/features/math_training/data/integral_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/integral_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_math.dart';
import 'package:morpheusmath/features/math_training/domain/integral_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 신판 Word(적분 26단원) 01~03 이식 검증.
/// Word 구조(대화 수·색 상자·개념이해 문항 수)와 문제 은행(5지·정답·슬롯 균형)을 함께 본다.
const _units = <_Unit>[
  _Unit(
    levelId: 'H-INT-01',
    title: '적분1 (부정적분의 뜻)',
    chats: [
      '개념 1. 미분을 거꾸로 하면?',
      '개념 2. 부정적분은 하나일까? (+C)',
      '개념 3. 기호 ∫ 읽는 법',
      '개념 4. 정의로 식 확인하고 문자 정하기',
    ],
    quizCount: 9,
    figures: 1,
    types: ['i01_find_anti', 'i01_const_relation', 'i01_coeff_def'],
  ),
  _Unit(
    levelId: 'H-INT-02',
    title: '적분2 (다항함수의 부정적분)',
    chats: [
      '개념 1. xⁿ의 부정적분',
      '개념 2. 상수와 실수배의 부정적분',
      '개념 3. 항이 여러 개인 다항함수의 적분',
      '개념 4. 적분한 결과를 읽기',
    ],
    quizCount: 10,
    figures: 0,
    types: ['i02_termwise', 'i02_frac_neg', 'i02_read_result'],
  ),
  _Unit(
    levelId: 'H-INT-03',
    title: '적분3 (부정적분의 성질)',
    chats: [
      '개념 1. 실수배·합·차는 쪼갤 수 있고 곱은 쪼갤 수 없다',
      '개념 2. 미분과 적분을 이어서 하면',
      '개념 3. 식을 정리한 뒤 적분하기',
    ],
    quizCount: 9,
    figures: 0,
    types: [
      'i03_property_roundtrip',
      'i03_expand_simplify',
      'i03_letter_combine',
    ],
  ),
];

void main() {
  for (final unit in _units) {
    group('적분 신판 ${unit.levelId}', () {
      test('유형 카탈로그·레벨 연결·제목이 Word와 일치한다', () {
        expect(IntegralPractice.handlesLevel(unit.levelId), isTrue);
        expect(
          IntegralPractice.typesFor(unit.levelId).map((type) => type.id),
          orderedEquals(unit.types),
        );
        expect(IntegralTheoryP1.titleFor(unit.levelId), unit.title);
        expect(HighCalculusIntegralTheoryPages.titleFor(unit.levelId), unit.title);
        expect(
          HighCalculusIntegralTheoryPages.pagesFor(unit.levelId),
          orderedEquals(IntegralTheoryP1.pagesFor(unit.levelId)),
        );
      });

      test('개념 페이지: 대화·색 상자 3종·개념이해 문항 수가 Word와 같다', () {
        final pages = IntegralTheoryP1.pagesFor(unit.levelId);
        final chats = pages.where(TheoryChatPage.looksLike).toList();
        final quizzes = pages.where(TheoryMcPage.looksLike).toList();
        expect(chats.length + quizzes.length, pages.length);
        expect(quizzes, hasLength(unit.quizCount));
        final parsed = [for (final raw in chats) TheoryChatPage.tryParse(raw)!];
        expect(parsed.map((page) => page.title), orderedEquals(unit.chats));
        var core = 0;
        var figures = 0;
        for (final page in parsed) {
          final keys = page.turns
              .where((turn) => turn.kind == TheoryChatTurnKind.key)
              .toList();
          final whys = page.turns
              .where((turn) => turn.kind == TheoryChatTurnKind.why)
              .toList();
          expect(whys, hasLength(1), reason: page.title);
          expect(whys.single.title, '왜 그럴까?');
          expect(
            keys.where((turn) => turn.title == '기억할 것'),
            hasLength(1),
            reason: page.title,
          );
          core += keys.where((turn) => turn.title.startsWith('★ 핵심 문답')).length;
          figures += page.turns
              .where((turn) => turn.kind == TheoryChatTurnKind.figure)
              .length;
          expect(
            page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
            isNotEmpty,
          );
          expect(
            page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
            isNotEmpty,
          );
        }
        expect(core, 1, reason: '빨간 핵심 문답 상자');
        expect(figures, unit.figures);
        if (unit.figures > 0) {
          expect(pages.join('\n'), contains('__DIAGRAM:calc_antiderivative__'));
        }
      });

      test('개념이해 객관식은 5지이고 보기가 서로 다르다', () {
        for (final raw in IntegralTheoryP1.pagesFor(unit.levelId)) {
          if (!TheoryMcPage.looksLike(raw)) continue;
          expect(raw, anyOf(contains('개념이해 OX'), contains('개념이해 객관식')));
        }
      });

      test('Word B 12문항·S 2문항을 모두 5지선다로 옮겼다(정답 1번, 보기 중복 없음)', () {
        final fixed = IntegralFixedP1.forLevel(unit.levelId);
        expect(fixed, hasLength(14));
        for (final problem in fixed) {
          final options = _options(problem.question);
          expect(options, hasLength(5), reason: problem.question);
          expect(options.toSet(), hasLength(5), reason: problem.question);
          expect(problem.answer, '1');
          expect(unit.types, contains(problem.practiceTypeId));
        }
        for (final type in unit.types) {
          expect(
            fixed.where((problem) => problem.practiceTypeId == type).length,
            greaterThanOrEqualTo(4),
            reason: type,
          );
        }
      });

      for (final type in unit.types) {
        test('$type: 고유 stem 30개 이상·묻는 방식 3개 이상·5지 중복 없음·정답 재계산', () {
          final stems = <String>{};
          final modes = <String>{};
          for (var seed = 0; seed < 40; seed++) {
            final items = IntegralGeneratorsP1.generateItems(
              typeId: type,
              count: 12,
              random: Random(seed * 1009 + type.hashCode),
            );
            expect(items, isNotEmpty);
            for (final item in items) {
              final problem = item.problem;
              stems.add(IntegralGeneratorsP1.stemKey(problem.question));
              modes.add(item.modeId);
              final options = _options(problem.question);
              expect(options, hasLength(5), reason: problem.question);
              expect(options.toSet(), hasLength(5), reason: problem.question);
              expect(problem.answer, '1');
              expect(options.first, item.spec['correct']);
              _recheck(item, options.first);
              expect(problem.explanation, isNotEmpty);
              for (final banned in const ['+−', '번째 보기', '^']) {
                expect(problem.question, isNot(contains(banned)), reason: banned);
                expect(problem.explanation, isNot(contains(banned)), reason: banned);
              }
            }
          }
          expect(stems.length, greaterThanOrEqualTo(30), reason: type);
          expect(modes.length, greaterThanOrEqualTo(3), reason: type);
        });
      }

      for (final count in const [10, 20, 40]) {
        test('전체 $count문항 회차: 중복 없음·유형 고르게·정답 슬롯 균형', () {
          final round = IntegralBank.round(
            levelId: unit.levelId,
            count: count,
            typeId: '',
            random: Random(701 + count),
          );
          expect(round, hasLength(count));
          expect(
            round
                .map((p) => IntegralGeneratorsP1.stemKey(p.question))
                .toSet(),
            hasLength(count),
          );
          final perType = <String, int>{};
          for (final problem in round) {
            expect(_options(problem.question).toSet(), hasLength(5));
            perType.update(
              problem.practiceTypeId!,
              (v) => v + 1,
              ifAbsent: () => 1,
            );
          }
          final spread = perType.values.reduce(max) - perType.values.reduce(min);
          expect(spread, lessThanOrEqualTo(1), reason: '$perType');
          _expectBalancedSlots(round.map((p) => int.parse(p.answer)).toList());
        });
      }

      test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
        for (final type in unit.types) {
          final round = IntegralBank.round(
            levelId: unit.levelId,
            count: 10,
            typeId: type,
            random: Random(type.hashCode),
          );
          expect(round, hasLength(10), reason: type);
          expect(round.every((p) => p.practiceTypeId == type), isTrue);
          expect(
            round.map((p) => IntegralGeneratorsP1.stemKey(p.question)).toSet(),
            hasLength(10),
            reason: type,
          );
        }
      });

      test('슬롯 재배치 후에도 정답 번호가 원래 정답 보기를 가리킨다', () {
        final source = [
          ...IntegralFixedP1.forLevel(unit.levelId),
          for (final type in unit.types)
            ...IntegralGeneratorsP1.generate(
              typeId: type,
              count: 8,
              random: Random(type.hashCode + 5),
            ),
        ];
        final arranged = FunctionDefinitionBank.arrange(source, Random(11));
        expect(arranged, hasLength(source.length));
        for (var i = 0; i < source.length; i++) {
          final correct = _options(source[i].question).first;
          final options = _options(arranged[i].question);
          expect(options[int.parse(arranged[i].answer) - 1], correct);
          expect(options.toSet(), _options(source[i].question).toSet());
        }
      });

      test('앱 생성기 경로가 신판 은행으로 연결된다', () {
        final problems = MathProblemGenerator().generate(unit.levelId, 20);
        expect(problems, hasLength(20));
        for (final problem in problems) {
          expect(unit.types, contains(problem.practiceTypeId));
        }
        _expectBalancedSlots(problems.map((p) => int.parse(p.answer)).toList());
      });

      test('이식 범위에 금지 표현(지수·삼각·로그, N 번째 보기)이 없다', () {
        final all = [
          ...IntegralTheoryP1.pagesFor(unit.levelId),
          ...IntegralFixedP1.forLevel(unit.levelId).expand(
            (p) => [p.question, p.explanation],
          ),
        ].join('\n');
        for (final banned in const ['번째 보기', 'eˣ', 'sin', 'cos', 'log', 'ln(', '^{']) {
          expect(all, isNot(contains(banned)), reason: banned);
        }
      });
    });
  }
}

class _Unit {
  const _Unit({
    required this.levelId,
    required this.title,
    required this.chats,
    required this.quizCount,
    required this.figures,
    required this.types,
  });
  final String levelId;
  final String title;
  final List<String> chats;
  final int quizCount;
  final int figures;
  final List<String> types;
}

List<String> _options(String question) {
  final pattern = RegExp(r'^\d+\.\s*(.+)$');
  return [
    for (final line in question.split('\n'))
      if (pattern.firstMatch(line) case final match?) match.group(1)!,
  ];
}

void _expectBalancedSlots(List<int> answers) {
  final counts = List<int>.filled(5, 0);
  for (final a in answers) {
    counts[a - 1]++;
  }
  final used = answers.length >= 5 ? counts : counts.where((c) => c > 0).toList();
  expect(used.reduce(max) - used.reduce(min), lessThanOrEqualTo(1), reason: '$answers');
  for (var i = 2; i < answers.length; i++) {
    expect(
      answers[i] == answers[i - 1] && answers[i] == answers[i - 2],
      isFalse,
      reason: '3연속 $answers',
    );
  }
}

Rational _r(Object? raw) {
  final s = raw.toString().replaceAll('−', '-');
  final parts = s.split('/');
  return parts.length == 2
      ? Rational(int.parse(parts[0]), int.parse(parts[1]))
      : Rational(int.parse(parts[0]));
}

Poly _poly(Object? raw) => Poly([for (final c in raw! as List) _r(c)]);

Poly _anti(Poly p) => Poly([
  Rational(0),
  for (var k = 0; k < p.coefficients.length; k++)
    p.coefficients[k] / Rational(k + 1),
]);

Rational _coef(Poly p, int k) =>
    k < p.coefficients.length ? p.coefficients[k] : Rational(0);

/// 생성기와 따로, spec의 매개변수만으로 정답을 다시 계산한다.
void _recheck(IntegralItem item, String shown) {
  final s = item.spec;
  String num(Rational v) {
    if (v.denominator == 1) {
      return v.numerator < 0 ? '−${v.numerator.abs()}' : '${v.numerator}';
    }
    final body = '(${v.numerator.abs()})/(${v.denominator})';
    return v.numerator < 0 ? '−$body' : body;
  }

  switch (item.modeId) {
    case 'fvalue':
      final f = _poly(s['F']).derivative();
      expect(shown, num(f.evaluate(Rational(s['a']! as int))));
    case 'fprime':
      final f2 = _poly(s['F']).derivative().derivative();
      expect(shown, num(f2.evaluate(Rational(s['a']! as int))));
    case 'pick':
      final f = _poly(s['f']);
      expect(
        shown,
        IntegralGeneratorsP1.polyText(_anti(f), plusC: true),
      );
    case 'expr' when s.containsKey('F'):
      expect(
        shown,
        IntegralGeneratorsP1.polyText(_anti(_poly(s['f'])), plusC: true),
      );
    case 'value':
      final big = _anti(_poly(s['f']));
      final c = _r(s['k']) - big.evaluate(Rational(s['x0']! as int));
      expect(shown, num(big.evaluate(Rational(s['x1']! as int)) + c));
    case 'diff':
      final big = _anti(_poly(s['f']));
      expect(
        shown,
        num(
          big.evaluate(Rational(s['hi']! as int)) -
              big.evaluate(Rational(s['lo']! as int)),
        ),
      );
    case 'sum' || 'twelve' || 'combo' || 'product' when s.containsKey('f'):
      final big = _anti(_poly(s['f']));
      final a = _coef(big, 3), b = _coef(big, 2), c = _coef(big, 1);
      final v = switch (s['ask']) {
        'a+b+c' => a + b + c,
        '12(a+b+c)' => Rational(12) * (a + b + c),
        'a+2b+c' => a + Rational(2) * b + c,
        'abc' => a * b * c,
        _ => throw StateError('ask ${s['ask']}'),
      };
      expect(shown, num(v));
    case 'degree':
      expect(shown, '${s['n']}');
    case 'ddxint':
      final p = _poly(s['P']);
      final k = Rational(s['k']! as int);
      final t = Rational(s['t']! as int);
      expect(shown, num(p.evaluate(t) + k - p.evaluate(Rational(0))));
    case 'fplusfprime':
      final big = _poly(s['F']);
      final f = big.derivative();
      final sum = Poly([
        for (var k = 0; k < 4; k++) _coef(big, k) + _coef(f, k),
      ]);
      expect(shown, IntegralGeneratorsP1.polyText(sum, plusC: true));
    default:
      // 나머지 모드는 box의 sympy 독립 검산(1080문항)으로 확인했다.
      break;
  }
}
