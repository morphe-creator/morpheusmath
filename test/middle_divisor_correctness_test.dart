import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_problem_generator.dart';

/// 약수·배수 문제·정답 수학적 정합성 검증
/// (01 자연수의 구분, 02 소인수분해, 03 약수 뜻, 04 배수 뜻)
void main() {
  final gen = MiddleDivisorProblemGenerator();
  final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);

  List<String> optionsOf(String q) => optionLine
      .allMatches(q)
      .map((m) => m.group(2)!.trim())
      .toList();

  group('M-DIVM-02 소인수분해', () {
    test('소인수분해 객관식·주관식 생성 및 정답 비어 있지 않음', () {
      final problems = gen.generate('M-DIVM-02', 60);
      expect(problems.length, 60);
      for (final p in problems) {
        expect(p.answer.trim(), isNotEmpty, reason: p.question);
      }
    });

    test('「소인수분해한 것은」 문항 보기에 중복 없음', () {
      final problems = gen.generate('M-DIVM-02', 80);
      final re = RegExp(r'(\d+)을 소인수분해한 것은\?');
      var found = 0;
      for (final p in problems) {
        if (re.firstMatch(p.question) == null) continue;
        found++;
        final opts = optionsOf(p.question);
        expect(opts.toSet().length, opts.length, reason: p.question);
        final ans = int.parse(p.answer);
        expect(ans, inInclusiveRange(1, opts.length));
      }
      expect(found, greaterThan(3));
    });
  });

  group('M-DIVM-03 약수의 뜻(고르기 포함)', () {
    test('「약수는」 정답은 실제 약수, 오답은 약수 아님', () {
      final problems = gen.generate('M-DIVM-03', 120);
      final re = RegExp(r'^(\d+)의 약수는 어느 것인가요\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final n = int.parse(m.group(1)!);
        final opts = optionsOf(p.question);
        final ans = int.parse(p.answer);
        final values = opts.map(int.parse).toList();
        expect(values.toSet().length, values.length, reason: p.question);
        final chosen = values[ans - 1];
        expect(n % chosen, 0, reason: '정답이 약수여야 함\n${p.question}');
        for (var i = 0; i < values.length; i++) {
          if (i == ans - 1) continue;
          expect(
            n % values[i],
            isNot(0),
            reason: '오답이 약수면 안 됨\n${p.question}',
          );
        }
      }
      expect(found, greaterThan(5));
    });

    test('「약수가 아닌 것」 정답은 약수 아님, 오답은 약수', () {
      final problems = gen.generate('M-DIVM-03', 120);
      final re = RegExp(r'(\d+)의 약수가 아닌 것은\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final n = int.parse(m.group(1)!);
        final opts = optionsOf(p.question);
        final ans = int.parse(p.answer);
        final values = opts.map(int.parse).toList();
        expect(n % values[ans - 1], isNot(0), reason: p.question);
        for (var i = 0; i < values.length; i++) {
          if (i == ans - 1) continue;
          expect(n % values[i], 0, reason: '오답은 약수여야 함\n${p.question}');
        }
      }
      expect(found, greaterThan(5));
    });
  });

  group('M-DIVM-04 배수의 뜻(고르기 포함)', () {
    test('「배수는」 정답은 실제 배수, 오답은 배수 아님', () {
      final problems = gen.generate('M-DIVM-04', 120);
      final re = RegExp(r'^(\d+)의 배수는 어느 것인가요\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final base = int.parse(m.group(1)!);
        final opts = optionsOf(p.question);
        final ans = int.parse(p.answer);
        final values = opts.map(int.parse).toList();
        expect(values.toSet().length, values.length, reason: p.question);
        expect(values[ans - 1] % base, 0, reason: p.question);
        for (var i = 0; i < values.length; i++) {
          if (i == ans - 1) continue;
          expect(values[i] % base, isNot(0), reason: p.question);
        }
      }
      expect(found, greaterThan(5));
    });

    test('「공통 배수」 문항: 정답만 공통 배수 (오답은 공통 배수 아님)', () {
      final problems = gen.generate('M-DIVM-04', 100);
      final re = RegExp(r'(\d+)와 (\d+)의 공통 배수는');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final a = int.parse(m.group(1)!);
        final b = int.parse(m.group(2)!);
        final opts = optionsOf(p.question);
        final ans = int.parse(p.answer);
        final values = opts.map(int.parse).toList();
        final chosen = values[ans - 1];
        expect(chosen % a, 0, reason: p.question);
        expect(chosen % b, 0, reason: p.question);
        for (var i = 0; i < values.length; i++) {
          if (i == ans - 1) continue;
          final v = values[i];
          final isCommon = v % a == 0 && v % b == 0;
          expect(isCommon, isFalse, reason: '오답이 공통 배수\n${p.question}');
        }
      }
      expect(found, greaterThan(3));
    });
  });

  group('M-DIVM-06 약수의 개수', () {
    int divCount(int n) {
      var c = 0;
      for (var i = 1; i <= n; i++) {
        if (n % i == 0) c++;
      }
      return c;
    }

    test('「약수는 모두 몇 개」 정답 = 실제 약수 개수, 해설에 소인수분해', () {
      final problems = gen.generate('M-DIVM-06', 80);
      final re = RegExp(r'^(\d+)의 약수는 모두 몇 개인가요\?');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final n = int.parse(m.group(1)!);
        expect(int.parse(p.answer), divCount(n), reason: p.question);
        expect(
          p.explanation.contains('소인수') || p.explanation.contains('지수'),
          isTrue,
          reason: p.explanation,
        );
      }
      expect(found, greaterThan(10));
    });

    test('「가장 많은」 정답은 실제로 개수 최대·유일', () {
      final problems = gen.generate('M-DIVM-06', 80);
      final re = RegExp(r'약수의 개수가 가장 많은 수는\?');
      var found = 0;
      for (final p in problems) {
        if (!re.hasMatch(p.question)) continue;
        found++;
        final opts = optionsOf(p.question).map(int.parse).toList();
        final ans = int.parse(p.answer);
        final winner = opts[ans - 1];
        final counts = [for (final o in opts) divCount(o)];
        final maxC = counts.reduce((a, b) => a > b ? a : b);
        expect(divCount(winner), maxC, reason: p.question);
        expect(
          counts.where((c) => c == maxC).length,
          1,
          reason: '최다가 유일해야 함\n${p.question}',
        );
      }
      expect(found, greaterThan(5));
    });

    test('「가장 적은」 정답은 실제로 개수 최소·유일', () {
      final problems = gen.generate('M-DIVM-06', 80);
      final re = RegExp(r'약수의 개수가 가장 적은 수는\?');
      var found = 0;
      for (final p in problems) {
        if (!re.hasMatch(p.question)) continue;
        found++;
        final opts = optionsOf(p.question).map(int.parse).toList();
        final ans = int.parse(p.answer);
        final winner = opts[ans - 1];
        final counts = [for (final o in opts) divCount(o)];
        final minC = counts.reduce((a, b) => a < b ? a : b);
        expect(divCount(winner), minC, reason: p.question);
        expect(
          counts.where((c) => c == minC).length,
          1,
          reason: '최소가 유일해야 함\n${p.question}',
        );
      }
      expect(found, greaterThan(5));
    });
  });

  group('M-DIVM-08 약수·배수 구분', () {
    test('객관식 보기 중복 없음·정답 번호 유효', () {
      final problems = gen.generate('M-DIVM-08', 60);
      for (final p in problems) {
        final opts = optionsOf(p.question);
        if (opts.isEmpty) continue;
        expect(opts.toSet().length, opts.length, reason: p.question);
        final ans = int.parse(p.answer);
        expect(ans, inInclusiveRange(1, opts.length), reason: p.question);
      }
    });
  });

  group('M-DIVM-07 배수의 개수 (A~B에서 C의 배수)', () {
    int countMultiples(int a, int b, int c) {
      final startK = a % c == 0 ? a ~/ c : a ~/ c + 1;
      final endK = b ~/ c;
      if (startK > endK || startK < 1) return 0;
      return endK - startK + 1;
    }

    test('「A 이상 B 이하에서 C의 배수」 정답 일치', () {
      final problems = gen.generate('M-DIVM-07', 100);
      final re = RegExp(r'^(\d+) 이상 (\d+) 이하에서 (\d+)의 배수는');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final a = int.parse(m.group(1)!);
        final b = int.parse(m.group(2)!);
        final c = int.parse(m.group(3)!);
        expect(int.parse(p.answer), countMultiples(a, b, c), reason: p.question);
      }
      expect(found, greaterThan(10));
    });

    test('「A부터 B까지 C의 배수」 정답 일치', () {
      final problems = gen.generate('M-DIVM-07', 100);
      final re = RegExp(r'^(\d+)부터 (\d+)까지 (\d+)의 배수는');
      var found = 0;
      for (final p in problems) {
        final m = re.firstMatch(p.question);
        if (m == null) continue;
        found++;
        final a = int.parse(m.group(1)!);
        final b = int.parse(m.group(2)!);
        final c = int.parse(m.group(3)!);
        expect(int.parse(p.answer), countMultiples(a, b, c), reason: p.question);
      }
      expect(found, greaterThan(5));
    });

    test('모든 문항이 A~B·C 개수 형식', () {
      final problems = gen.generate('M-DIVM-07', 40);
      for (final p in problems) {
        final ok = RegExp(r'배수는 모두 몇 개').hasMatch(p.question);
        expect(ok, isTrue, reason: p.question);
        expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
      }
    });
  });

  group('M-DIVM-01 자연수의 구분', () {
    test('객관식·1/소수/합성수 관련 문항 생성', () {
      final problems = gen.generate('M-DIVM-01', 40);
      expect(problems.length, 40);
      for (final p in problems) {
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.question.contains('1.'), isTrue);
        expect(p.explanation, isNotEmpty);
      }
    });

    test('「소수인 것은」 정답은 소수, 오답은 소수 아님', () {
      final problems = gen.generate('M-DIVM-01', 80);
      final re = RegExp(r'소수인 것은\?');
      var found = 0;
      for (final p in problems) {
        if (!re.hasMatch(p.question)) continue;
        found++;
        final opts = optionsOf(p.question).map(int.parse).toList();
        final ans = int.parse(p.answer);
        final chosen = opts[ans - 1];
        expect(_isPrimeTest(chosen), isTrue, reason: p.question);
        for (var i = 0; i < opts.length; i++) {
          if (i == ans - 1) continue;
          expect(_isPrimeTest(opts[i]), isFalse, reason: p.question);
        }
      }
      expect(found, greaterThan(3));
    });
  });

  group('M-DIVM-09 약수·배수 응용 — 정답 역산(나머지 0)', () {
    test('책 칸 / 사과 그룹 / 타일 문장: total % part == 0 이고 몫 = 정답', () {
      final problems = gen.generate('M-DIVM-09', 80);
      final bookRe = RegExp(r'책 (\d+)권을 한 칸에 (\d+)권씩');
      final appleRe = RegExp(r'사과 (\d+)개를 각 그룹에 (\d+)개씩');
      final tileRe = RegExp(r'가로 (\d+) cm 벽에 (\d+) cm 타일');
      var checked = 0;
      for (final p in problems) {
        final m = bookRe.firstMatch(p.question) ??
            appleRe.firstMatch(p.question) ??
            tileRe.firstMatch(p.question);
        if (m == null) continue;
        checked++;
        final total = int.parse(m.group(1)!);
        final part = int.parse(m.group(2)!);
        final ans = int.parse(p.answer);
        expect(part, greaterThan(0), reason: p.question);
        expect(total % part, 0, reason: '나머지가 있으면 안 됨\n${p.question}');
        expect(total ~/ part, ans, reason: p.question);
      }
      expect(checked, greaterThan(20));
    });
  });
}

bool _isPrimeTest(int n) {
  if (n < 2) return false;
  if (n == 2) return true;
  if (n.isEven) return false;
  for (var d = 3; d * d <= n; d += 2) {
    if (n % d == 0) return false;
  }
  return true;
}
