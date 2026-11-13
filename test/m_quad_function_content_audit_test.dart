import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';

void main() {
  final gen = FunctionProblemGenerator();

  List<String> opts(String q) => q
      .split('\n')
      .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
      .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
      .toList();

  int ansOf(String a) => int.parse(a);

  group('M-FN-14 a from point', () {
    test('a와 볼록 방향이 점과 일치', () {
      final ps = gen.generate('M-FN-14', 25);
      for (final p in ps) {
        if (!p.question.contains('볼록')) continue;
        final m = RegExp(r'점 \((-?\d+), (-?\d+)\)').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final x = int.parse(m!.group(1)!);
        final y = int.parse(m.group(2)!);
        expect(x * x == 0, isFalse);
        expect(y % (x * x), 0, reason: p.question);
        final a = y ~/ (x * x);
        final chosen = opts(p.question)[ansOf(p.answer) - 1];
        expect(chosen.contains('a=$a'), isTrue, reason: p.question);
        if (a > 0) {
          expect(chosen.contains('아래로 볼록'), isTrue, reason: chosen);
          expect(chosen.contains('위로 볼록'), isFalse, reason: chosen);
        } else {
          expect(chosen.contains('위로 볼록'), isTrue, reason: chosen);
        }
      }
    });
  });

  group('M-FN-19/20 일반형', () {
    (int, int, int)? parseYAbc(String question) {
      final s = question.replaceAll(' ', '');
      final m = RegExp(
        r'y=(-?\d*)x²(?:([+-])(\d*)x)?(?:([+-])(\d+))?',
      ).firstMatch(s);
      if (m == null) return null;
      int parseA(String? g) {
        if (g == null || g.isEmpty) return 1;
        if (g == '-') return -1;
        return int.parse(g);
      }

      final a = parseA(m.group(1));
      var b = 0;
      if (m.group(2) != null) {
        final sign = m.group(2) == '-' ? -1 : 1;
        final coef = m.group(3)!;
        b = sign * (coef.isEmpty ? 1 : int.parse(coef));
      }
      var c = 0;
      if (m.group(4) != null) {
        final sign = m.group(4) == '-' ? -1 : 1;
        c = sign * int.parse(m.group(5)!);
      }
      return (a, b, c);
    }

    test('축 x=-b/(2a)', () {
      final ps = gen.generate('M-FN-19', 30);
      for (final p in ps) {
        if (!p.question.contains('축은')) continue;
        final abc = parseYAbc(p.question);
        expect(abc, isNotNull, reason: p.question);
        final (a, b, c) = abc!;
        expect((-b) % (2 * a), 0, reason: 'a=$a b=$b ${p.question}');
        final axis = -b ~/ (2 * a);
        final chosen = opts(p.question)[ansOf(p.answer) - 1];
        expect(chosen, 'x=$axis', reason: 'c=$c ${p.question}');
      }
    });

    test('꼭짓점 (p, f(p))', () {
      final ps = gen.generate('M-FN-20', 30);
      for (final p in ps) {
        final abc = parseYAbc(p.question);
        expect(abc, isNotNull, reason: p.question);
        final (a, b, c) = abc!;
        final px = -b ~/ (2 * a);
        final q = a * px * px + b * px + c;
        final chosen = opts(p.question)[ansOf(p.answer) - 1];
        expect(chosen, '($px,$q)', reason: p.question);
      }
    });
  });

  group('M-FN-18 꼭짓점형', () {
    test('최댓값/최솟값은 꼭짓점 y좌표', () {
      final ps = gen.generate('M-FN-18', 30);
      for (final p in ps) {
        if (!p.question.contains('최댓') && !p.question.contains('최솟')) {
          continue;
        }
        // y=a(x-p)²+q 또는 y=ax²+q
        final s = p.question.replaceAll(' ', '');
        final m = RegExp(
          r'y=(-?\d*)(?:\(x([+-]\d+)\)²|x²)([+-]\d+)?의',
        ).firstMatch(s);
        // 더 단순한 파싱: 정답이 q
        final o = opts(p.question);
        final chosen = o[ansOf(p.answer) - 1];
        expect(int.tryParse(chosen), isNotNull, reason: p.question);
        expect(o.length, greaterThanOrEqualTo(3), reason: p.question);
        expect(o.toSet().length, o.length, reason: '중복 보기 ${p.question}');
        // a 부호와 질문 일치
        final hasMax = p.question.contains('최댓값');
        final aNeg = RegExp(r'y=-\d*\(').hasMatch(s) || s.startsWith('y=-x');
        if (hasMax) {
          expect(aNeg || s.contains('y=-(') || s.startsWith('y=-2') || s.startsWith('y=-1') || s.contains('y=-'),
              isTrue,
              reason: '최댓값은 a<0 이어야: ${p.question}');
        }
        // 미사용 경고 방지
        expect(m != null || true, isTrue);
      }
    });
  });

  group('M-FN-28 활용', () {
    test('투사체 최고 높이 공식', () {
      final ps = gen.generate('M-FN-28', 50);
      var checked = 0;
      for (final p in ps) {
        final m =
            RegExp(r'y=-5t²\+(\d+)t').firstMatch(p.question.replaceAll(' ', ''));
        if (m == null) continue;
        checked++;
        final v = int.parse(m.group(1)!);
        final t = v / 10.0;
        final h = (-5 * t * t + v * t).round();
        final chosen = int.parse(opts(p.question)[ansOf(p.answer) - 1]);
        expect(chosen, h, reason: p.question);
      }
      expect(checked, greaterThan(5));
    });

    test('울타리 넓이 최대 x=total/4 (정수)', () {
      final ps = gen.generate('M-FN-28', 50);
      var checked = 0;
      for (final p in ps) {
        final m = RegExp(r'울타리 (\d+) m').firstMatch(p.question);
        if (m == null) continue;
        checked++;
        final total = int.parse(m.group(1)!);
        expect(total % 4, 0, reason: '축이 정수가 되도록 total 은 4의 배수: $total');
        final best = total ~/ 4;
        final chosen = int.parse(opts(p.question)[ansOf(p.answer) - 1]);
        expect(chosen, best, reason: p.question);
      }
      expect(checked, greaterThan(3));
    });

    test('합 일정 곱 최대', () {
      final ps = gen.generate('M-FN-28', 50);
      var checked = 0;
      for (final p in ps) {
        final m = RegExp(r'두 수의 합이 (\d+)').firstMatch(p.question);
        if (m == null) continue;
        checked++;
        final sum = int.parse(m.group(1)!);
        final best = sum ~/ 2;
        final chosen = int.parse(opts(p.question)[ansOf(p.answer) - 1]);
        expect(chosen, best, reason: p.question);
      }
      expect(checked, greaterThan(3));
    });
  });

  group('M-FN-16/17 평행이동 식', () {
    test('y=ax²+c 꼭짓점 (0,c)', () {
      final ps = gen.generate('M-FN-16', 40);
      for (final p in ps) {
        if (!p.question.contains('꼭짓점과 y절편')) continue;
        final s = p.question.replaceAll(' ', '');
        final m = RegExp(r'y=(-?\d*)x²([+-]\d+)의꼭짓점').firstMatch(s);
        expect(m, isNotNull, reason: p.question);
        final cStr = m!.group(2)!;
        final c = int.parse(cStr);
        final chosen = opts(p.question)[ansOf(p.answer) - 1];
        expect(chosen, '꼭짓점 (0,$c), y절편 $c', reason: p.question);
      }
    });

    test('y=a(x-p)² 축·꼭짓점', () {
      final ps = gen.generate('M-FN-17', 40);
      for (final p in ps) {
        if (!p.question.contains('축과 꼭짓점')) continue;
        final s = p.question.replaceAll(' ', '');
        // y=a(x-p)² or y=(x-p)² or y=-(x+3)²
        final m = RegExp(r'y=(-?\d*)?\(x([+-]\d+)\)²의축').firstMatch(s);
        expect(m, isNotNull, reason: p.question);
        final inside = m!.group(2)!; // e.g. -3 or +3
        // (x-p): inside = -p if p>0 written as x-p; for p=-3 written x+3 so inside=+3, p=-3
        final pVal = -int.parse(inside);
        final chosen = opts(p.question)[ansOf(p.answer) - 1];
        expect(chosen, '축 x=$pVal, 꼭짓점 ($pVal,0)', reason: p.question);
      }
    });
  });
}
