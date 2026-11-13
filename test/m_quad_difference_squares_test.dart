import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

int? _isqrt(int n) {
  if (n < 0) return null;
  var x = 0;
  while (x * x < n) {
    x++;
  }
  return x * x == n ? x : null;
}

void main() {
  group('M-QUAD-06 합차 (a+b)(a−b)', () {
    test('50문항 생성 · 보기 중복 없음 · 정답 번호 유효', () {
      final gen = MiddleEquationGenerator();
      final ps = gen.generate('M-QUAD-06', 50);
      expect(ps.length, 50);
      for (final p in ps) {
        expect(multipleChoiceOptionCount(p), 4, reason: p.question);
        final opts = p.question
            .split('\n')
            .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
            .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
            .toList();
        expect(opts.length, 4, reason: p.question);
        expect(opts.toSet().length, 4, reason: '중복 보기: $opts\n${p.question}');
        final ans = int.parse(p.answer);
        expect(ans, inInclusiveRange(1, 4));
        expect(p.explanation, isNotEmpty);
      }
    });

    test('9x²-9=0 유형은 답이 x=±1 이고 ±3/3 이 아님', () {
      final gen = MiddleEquationGenerator();
      // 충분히 뽑아 a=b=3 케이스 확보
      final all = <dynamic>[];
      for (var t = 0; t < 8; t++) {
        all.addAll(gen.generate('M-QUAD-06', 50));
      }
      final hits = all.where((p) {
        final stem = (p.question as String).split('\n').first.replaceAll(' ', '').replaceAll('−', '-');
        // 정확히 9x²-9=0 (49x²-9 등과 구분)
        return stem.startsWith('9x²-9=0') || stem == '9x²-9=0의 해는?';
      }).toList();

      // a=b=3 이 확률적으로 안 나와도, 같은 버그 패턴(미약분) 검사
      if (hits.isEmpty) {
        // a=b 인 경우 답이 항상 기약 ±1 인지 확인 (9x²-9, 4x²-4, 25x²-25 …)
        final sameRoot = all.where((p) {
          final stem =
              (p.question as String).split('\n').first.replaceAll(' ', '').replaceAll('−', '-');
          final m = RegExp(r'^(\d+)x²-(\d+)=0').firstMatch(stem);
          if (m == null) return false;
          final aa = int.parse(m.group(1)!);
          final bb = int.parse(m.group(2)!);
          // a²=b² → a=b → 근 ±1
          final a = _isqrt(aa);
          final b = _isqrt(bb);
          return a != null && b != null && a == b && a > 1;
        }).toList();
        expect(sameRoot, isNotEmpty, reason: 'a²x²−a²=0 유형이 있어야 함');
        for (final p in sameRoot) {
          final opts = (p.question as String)
              .split('\n')
              .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
              .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
              .toList();
          final correct = opts[int.parse(p.answer as String) - 1];
          expect(correct, 'x=±1', reason: '${p.question}\n$correct');
          expect(RegExp(r'±\d+/\d+').hasMatch(correct), isFalse);
        }
        return;
      }

      for (final p in hits) {
        final opts = (p.question as String)
            .split('\n')
            .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
            .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
            .toList();
        final ans = int.parse(p.answer as String);
        final correct = opts[ans - 1];
        expect(
          correct,
          'x=±1',
          reason: '정답 보기=$correct\n${p.question}\n${p.explanation}',
        );
        expect(correct.contains('3/3'), isFalse);
        expect(
          (p.explanation as String).contains('±1') ||
              (p.explanation as String).contains('x=1'),
          isTrue,
        );
      }
    });

    test('10번 이후 일부는 분수 계수(완전제곱 분수) 가능', () {
      final gen = MiddleEquationGenerator();
      var fracAfter10 = 0;
      for (var t = 0; t < 5; t++) {
        final ps = gen.generate('M-QUAD-06', 50);
        for (var i = 10; i < ps.length; i++) {
          final stem = ps[i].question.split('\n').first.replaceAll('−', '-');
          // x²-p/q 또는 (a/b)x² 형태
          if (RegExp(r'x²-\(\d+/\d+\)').hasMatch(stem) ||
              RegExp(r'\(\d+/\d+\)x²').hasMatch(stem) ||
              RegExp(r'x²-\d+/\d+').hasMatch(stem)) {
            fracAfter10++;
          }
        }
      }
      expect(fracAfter10, greaterThan(0),
          reason: '10번 이후 분수 계수 문항이 나와야 함');
    });

    test('정수 계수 답은 항상 기약 ± 표기', () {
      final gen = MiddleEquationGenerator();
      final ps = gen.generate('M-QUAD-06', 50);
      for (final p in ps.take(10)) {
        final opts = p.question
            .split('\n')
            .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
            .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
            .toList();
        final correct = opts[int.parse(p.answer) - 1];
        // 비약분 n/n 형태가 정답이면 안 됨
        final m = RegExp(r'x=±(\d+)/(\d+)').firstMatch(correct);
        if (m != null) {
          final a = int.parse(m.group(1)!);
          final b = int.parse(m.group(2)!);
          expect(a.gcd(b), 1, reason: '기약 아님: $correct');
          expect(b, greaterThan(1));
        }
      }
    });

    test('보기에 ~만·해 없음 없고 수치 x=± 형태만', () {
      final gen = MiddleEquationGenerator();
      for (var t = 0; t < 3; t++) {
        final ps = gen.generate('M-QUAD-06', 50);
        for (final p in ps) {
          final opts = p.question
              .split('\n')
              .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
              .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
              .toList();
          expect(opts.length, 4, reason: p.question);
          for (final o in opts) {
            expect(
              o.contains('만') ||
                  o.contains('해 없음') ||
                  o.contains('없음'),
              isFalse,
              reason: '비수치 보기: $o\n${p.question}',
            );
            expect(
              o.startsWith('x=±') || RegExp(r'^x=±').hasMatch(o),
              isTrue,
              reason: '수치 ± 보기여야 함: $o\n${p.question}',
            );
          }
        }
      }
    });
  });
}
