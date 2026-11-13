import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

List<String> _opts(String q) => q
    .split('\n')
    .where((l) => RegExp(r'^\d+\. ').hasMatch(l.trim()))
    .map((l) => l.replaceFirst(RegExp(r'^\s*\d+\.\s*'), '').trim())
    .toList();

(int, int)? _pairFromQuestion(String q) {
  final m = RegExp(r'\((-?\d+)\) \+ \((-?\d+)\)').firstMatch(q);
  if (m == null) return null;
  return (int.parse(m.group(1)!), int.parse(m.group(2)!));
}

void main() {
  test('M-ADD-01 개념이 수직선 이동·절댓값 규칙·다이어그램을 담는다', () {
    final pages = MiddleAddSubTheoryPages.pagesFor('M-ADD-01');
    expect(pages.length, greaterThanOrEqualTo(8));
    final j = pages.join();
    expect(j.contains('수직선'), isTrue);
    expect(j.contains('절댓값'), isTrue);
    expect(j.contains('같은 부호'), isTrue);
    expect(j.contains('다른 부호'), isTrue);
    expect(j.contains('a+(−a)=0') || j.contains('완전히 상쇄'), isTrue);
    expect(j.contains('__DIAGRAM:madd01_move__'), isTrue);
    expect(j.contains('__DIAGRAM:madd01_same__'), isTrue);
    expect(j.contains('__DIAGRAM:madd01_opp__'), isTrue);
    expect(j.contains('문제 시작'), isTrue);
    expect(
      MiddleAddSubTheoryPages.headerTitle('M-ADD-01').contains('수직선'),
      isTrue,
    );
  });

  test('20문항: 앞은 개념 객관식, 뒤는 계산, 질문 고유', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 20);
    expect(ps.length, 20);
    expect(ps.map((p) => p.question).toSet().length, 20);
    expect(ps.take(6).every((p) => p.question.contains('\n1. ')), isTrue);
    expect(
      ps.take(6).every((p) => p.multipleChoiceGridLayout == false),
      isTrue,
    );
    expect(ps.skip(10).every((p) => p.question.contains('=')), isTrue);
    expect(ps.any((p) => p.question.contains('이유로')), isTrue);
    expect(ps.any((p) => p.question.contains('계산 방법')), isTrue);
    expect(ps.any((p) => p.question.contains('양수, 음수, 0')), isTrue);
  });

  test('계산 문항 정답이 a+b 이고 해설이 이동·절댓값을 쓴다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 20);
    final calc = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(calc.length, greaterThanOrEqualTo(8));
    for (final p in calc) {
      final pair = _pairFromQuestion(p.question);
      expect(pair, isNotNull, reason: p.question);
      expect(int.parse(p.answer), pair!.$1 + pair.$2, reason: p.question);
      expect(
        p.explanation.contains('절댓값') ||
            p.explanation.contains('상쇄') ||
            p.explanation.contains('이동'),
        isTrue,
        reason: p.explanation,
      );
    }
  });

  test('이유 문항: 정답만 거리 비교, 오답은 거짓', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 24);
    final reason = ps.where((p) => p.question.contains('이유로')).toList();
    expect(reason, isNotEmpty);
    for (final p in reason) {
      final opts = _opts(p.question);
      expect(opts.length, 4);
      final ans = int.parse(p.answer);
      expect(
        MiddleIntegerGenerator.add01ReasonIsCorrect(opts[ans - 1]),
        isTrue,
        reason: opts[ans - 1],
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MiddleIntegerGenerator.add01ReasonIsCorrect(opts[i]),
          isFalse,
          reason: '오답이 참이면 안 됨: ${opts[i]}',
        );
      }
    }
  });

  test('방법 문항: 정답만 실제 절차와 일치', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 24);
    final method = ps.where((p) => p.question.contains('계산 방법')).toList();
    expect(method, isNotEmpty);
    for (final p in method) {
      final pair = _pairFromQuestion(p.question);
      expect(pair, isNotNull, reason: p.question);
      final opts = _opts(p.question);
      final ans = int.parse(p.answer);
      expect(
        MiddleIntegerGenerator.add01MethodIsCorrect(
          opts[ans - 1],
          pair!.$1,
          pair.$2,
        ),
        isTrue,
        reason: '${opts[ans - 1]} for ${p.question}',
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MiddleIntegerGenerator.add01MethodIsCorrect(opts[i], pair.$1, pair.$2),
          isFalse,
          reason: '오답 절차: ${opts[i]}\n${p.question}',
        );
      }
    }
  });

  test('부호 판단 정답이 실제 합의 부호와 같다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 24);
    final sign = ps.where((p) => p.question.contains('양수, 음수, 0')).toList();
    expect(sign, isNotEmpty);
    for (final p in sign) {
      final pair = _pairFromQuestion(p.question);
      expect(pair, isNotNull);
      final sum = pair!.$1 + pair.$2;
      final expectLabel = sum > 0
          ? '양수'
          : sum < 0
              ? '음수'
              : '0';
      final opts = _opts(p.question);
      expect(opts[int.parse(p.answer) - 1], expectLabel);
    }
  });

  test('계산·개념 문항 모두 수직선으로 파싱된다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-01', 20);
    var parsed = 0;
    for (final p in ps) {
      final line = parseMiddleIntegerNumberLine(
        question: p.question,
        answer: p.answer,
        levelId: 'M-ADD-01',
      );
      expect(line, isNotNull, reason: p.question);
      final pair = _pairFromQuestion(p.question);
      if (pair != null) {
        expect(line!.start, pair.$1);
        expect(line.end, pair.$1 + pair.$2);
        expect(line.move, pair.$2.abs());
        expect(line.isRight, pair.$2 >= 0);
      }
      parsed++;
    }
    expect(parsed, 20);
  });
}
