import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_problem_generator.dart';

void main() {
  group('M-DIVM-02 소인수분해', () {
    final gen = MiddleDivisorProblemGenerator();

    test('생성 문항이 비어 있지 않고 정답·해설이 있음', () {
      final problems = gen.generate('M-DIVM-02', 40);
      expect(problems.length, 40);
      for (final p in problems) {
        expect(p.answer, isNotEmpty, reason: p.question);
        expect(p.explanation, isNotEmpty, reason: p.question);
      }
    });

    test('객관식 문항은 보기 범위·해설 일치', () {
      final problems = gen.generate('M-DIVM-02', 80);
      final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
      var mcCount = 0;
      for (final p in problems) {
        final opts = optionLine.allMatches(p.question).toList();
        if (opts.isEmpty) continue; // 주관식 소인수분해
        mcCount++;
        expect(opts.length, anyOf(2, 4), reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull, reason: p.question);
        expect(ans!, inInclusiveRange(1, opts.length), reason: p.question);
        final chosen = opts[ans - 1].group(2)!.trim();
        expect(
          p.explanation,
          contains(chosen),
          reason: '해설에 정답 보기가 있어야 함\n${p.question}\n${p.explanation}',
        );
      }
      expect(mcCount, greaterThan(20));
    });

    test('소인수분해 주관식 답은 × 와 숫자만으로 구성', () {
      final problems = gen.generate('M-DIVM-02', 80);
      final re = RegExp(r'(\d+)을 소인수분해하세요');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        expect(p.answer, contains(RegExp(r'\d')), reason: p.question);
        expect(p.answer, isNot(contains(' ')), reason: p.question);
      }
      expect(found, greaterThan(3));
    });
  });

  group('M-DIVM-03 약수의 뜻', () {
    final gen = MiddleDivisorProblemGenerator();

    test('생성 문항의 정답 번호가 보기 범위 안이고 해설·정답 일치', () {
      final problems = gen.generate('M-DIVM-03', 40);
      expect(problems.length, 40);

      final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
      for (final p in problems) {
        final opts = optionLine.allMatches(p.question).toList();
        // 참/거짓은 2보기, 그 외 4보기
        expect(opts.length, anyOf(2, 4), reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull, reason: p.question);
        expect(ans!, inInclusiveRange(1, opts.length), reason: p.question);

        final chosen = opts[ans - 1].group(2)!.trim();
        expect(
          p.explanation,
          contains(chosen),
          reason: '해설에 정답 보기가 있어야 함\n${p.question}\n${p.explanation}',
        );
      }
    });

    test('「약수가 아닌 것」 문항의 정답은 실제로 약수가 아님', () {
      final problems = gen.generate('M-DIVM-03', 80);
      final re = RegExp(r'(\d+)의 약수가 아닌 것은\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final n = int.parse(m.group(1)!);
        final optRe = RegExp(r'^(\d+)\.\s+(\d+)\s*$', multiLine: true);
        final opts = optRe.allMatches(p.question).toList();
        final ans = int.parse(p.answer);
        final value = int.parse(opts[ans - 1].group(2)!);
        expect(n % value, isNot(0), reason: p.question);
      }
      expect(found, greaterThan(5));
    });

    test('「약수의 뜻」 정의 문항 정답에 나누어떨어짐 포함', () {
      final problems = gen.generate('M-DIVM-03', 60);
      final defQs = problems.where((p) => p.question.contains('약수의 뜻'));
      expect(defQs, isNotEmpty);
      for (final p in defQs) {
        final optRe = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
        final opts = optRe.allMatches(p.question).toList();
        final ans = int.parse(p.answer);
        final text = opts[ans - 1].group(2)!;
        expect(
          text.contains('나누어떨어') || text.contains('나머지'),
          isTrue,
          reason: p.question,
        );
      }
    });
  });

  group('M-DIVM-04 배수의 뜻', () {
    final gen = MiddleDivisorProblemGenerator();

    test('생성 문항의 정답 번호가 보기 범위 안이고 해설·정답 일치', () {
      final problems = gen.generate('M-DIVM-04', 40);
      expect(problems.length, 40);

      final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
      for (final p in problems) {
        final opts = optionLine.allMatches(p.question).toList();
        expect(opts.length, anyOf(2, 4), reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull, reason: p.question);
        expect(ans!, inInclusiveRange(1, opts.length), reason: p.question);

        final chosen = opts[ans - 1].group(2)!.trim();
        expect(
          p.explanation,
          contains(chosen),
          reason: '해설에 정답 보기가 있어야 함\n${p.question}\n${p.explanation}',
        );
      }
    });

    test('「배수가 아닌 것」 문항의 정답은 실제로 배수가 아님', () {
      final problems = gen.generate('M-DIVM-04', 100);
      final re = RegExp(r'(\d+)의 배수가 아닌 것은\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final base = int.parse(m.group(1)!);
        final optRe = RegExp(r'^(\d+)\.\s+(\d+)\s*$', multiLine: true);
        final opts = optRe.allMatches(p.question).toList();
        final ans = int.parse(p.answer);
        final value = int.parse(opts[ans - 1].group(2)!);
        expect(value % base, isNot(0), reason: p.question);
        // 나머지 보기는 실제 배수
        for (var i = 0; i < opts.length; i++) {
          if (i == ans - 1) continue;
          final v = int.parse(opts[i].group(2)!);
          expect(v % base, 0, reason: '오답 보기는 배수여야 함\n${p.question}');
        }
      }
      expect(found, greaterThan(5));
    });

    test('「배수의 뜻」 정의 문항 정답에 곱 개념 포함, 약수 혼동 오답 제외', () {
      final problems = gen.generate('M-DIVM-04', 80);
      final defQs = problems.where((p) => p.question.contains('배수의 뜻'));
      expect(defQs, isNotEmpty);
      for (final p in defQs) {
        final optRe = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
        final opts = optRe.allMatches(p.question).toList();
        final ans = int.parse(p.answer);
        final text = opts[ans - 1].group(2)!;
        expect(
          text.contains('곱') || text.contains('×'),
          isTrue,
          reason: p.question,
        );
        // 정답이 「약수」 정의(나누어떨어지게 하는)가 아니어야 함
        expect(
          text.contains('나누어떨어지게 하는'),
          isFalse,
          reason: '정답이 약수 정의이면 안 됨\n${p.question}',
        );
      }
    });

    test('「다음 중 n의 배수는」 문항 정답은 실제 배수', () {
      final problems = gen.generate('M-DIVM-04', 100);
      final re = RegExp(r'다음 중 (\d+)의 배수는\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final base = int.parse(m.group(1)!);
        final optRe = RegExp(r'^(\d+)\.\s+(\d+)\s*$', multiLine: true);
        final opts = optRe.allMatches(p.question).toList();
        final ans = int.parse(p.answer);
        final value = int.parse(opts[ans - 1].group(2)!);
        expect(value % base, 0, reason: p.question);
      }
      expect(found, greaterThan(3));
    });
  });

  group('M-DIVM-01 자연수의 구분', () {
    final gen = MiddleDivisorProblemGenerator();

    test('객관식 보기에 중복이 없고 정답 번호가 유효', () {
      final problems = gen.generate('M-DIVM-01', 60);
      expect(problems.length, 60);

      final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
      for (final p in problems) {
        final opts = optionLine
            .allMatches(p.question)
            .map((m) => m.group(2)!.trim())
            .toList();
        if (opts.isEmpty) continue;

        expect(opts.length, anyOf(2, 4), reason: p.question);
        expect(
          opts.toSet().length,
          opts.length,
          reason: '중복 보기\n${p.question}',
        );

        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull, reason: p.question);
        expect(ans!, inInclusiveRange(1, opts.length), reason: p.question);
      }
    });
  });
}
