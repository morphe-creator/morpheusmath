import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Stage A(2026-11-01) 버그 수정 회귀 테스트.
///  1) SEQ-19: 큰 count에서도 종료 + 다양성
///  2) H-CB-05: 중복조합을 실제로 공급 (JSON 뱅크가 가리지 않음)
///  3) H-CB-06: 제목 ↔ 내용 일치 (ID 불변)
///  4) H-PE-07 · H-PE-08 · H-CPX-07: 빈 JSON 뱅크 → 생성기 공급
///  5) M-ADD/SUB/MUL/DIV-07~11: 의도적으로 진도 레인에서 숨김 (M-IRR 행에서 다룸)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ───────────────────────── 공통 도우미 ─────────────────────────
  const subDigits = '₀₁₂₃₄₅₆₇₈₉';
  const supDigits = '⁰¹²³⁴⁵⁶⁷⁸⁹';
  int decode(String s, String table) =>
      int.parse(s.split('').map((c) => table.indexOf(c)).join());

  /// 서로 다른 n가지에서 r개를 (순서 없이, 중복 허용) 고르는 방법의 수를 직접 센다.
  int multisets(int n, int r, [int minKind = 0]) {
    if (r == 0) return 1;
    var total = 0;
    for (var k = minKind; k < n; k++) {
      total += multisets(n, r - 1, k);
    }
    return total;
  }

  /// 변수 n개가 0 이상 정수이고 합이 m인 해의 개수(직접 열거).
  int solutions(int n, int m) {
    if (n == 1) return 1;
    var total = 0;
    for (var v = 0; v <= m; v++) {
      total += solutions(n - 1, m - v);
    }
    return total;
  }

  int factorial(int n) => n <= 1 ? 1 : n * factorial(n - 1);

  int countPerms(int n, bool Function(List<int> pos) ok) {
    var count = 0;
    final pos = List<int>.filled(n, -1); // pos[사람] = 자리
    final used = List<bool>.filled(n, false);
    void rec(int seat) {
      if (seat == n) {
        if (ok(pos)) count++;
        return;
      }
      for (var who = 0; who < n; who++) {
        if (used[who]) continue;
        used[who] = true;
        pos[who] = seat;
        rec(seat + 1);
        used[who] = false;
      }
    }

    rec(0);
    return count;
  }

  // A=0, B=1, C=2, D=3
  bool adjacent(List<int> p, int x, int y) => (p[x] - p[y]).abs() == 1;
  bool consecutive3(List<int> p, int a, int b, int c) {
    final v = [p[a], p[b], p[c]]..sort();
    return v[2] - v[0] == 2;
  }

  String formatComplex(int re, int im) {
    if (im == 0) return '$re';
    if (re == 0) {
      if (im == 1) return 'i';
      if (im == -1) return '-i';
      return '${im}i';
    }
    if (im == 1) return '$re+i';
    if (im == -1) return '$re-i';
    final s = im > 0 ? '+' : '';
    return '$re$s${im}i';
  }

  /// 4지선다 문항에서 정답 보기 텍스트를 꺼낸다.
  String chosenOption(MathProblem p) {
    final idx = int.parse(p.answer);
    final m = RegExp(
      '^$idx\\.\\s+(.+)\$',
      multiLine: true,
    ).firstMatch(p.question);
    expect(m, isNotNull, reason: p.question);
    return m!.group(1)!.trim();
  }

  // ───────────────────────── 1. SEQ-19 ─────────────────────────
  group('SEQ-19 (초항·공비): 큰 count에서도 종료', () {
    final gen = ArithmeticSequenceProblemGenerator();

    for (final n in [12, 40, 200, 1000]) {
      test('count=$n → 정확히 $n문항 (무한 루프 없음)', () {
        final ps = gen.generate('SEQ-19', n);
        expect(ps.length, n);
      }, timeout: const Timeout(Duration(seconds: 30)));
    }

    // 같은 종류의 버그: SEQ-24도 (r, k, C) 조합이 96가지뿐이라 count≥100에서 멈췄다.
    for (final n in [40, 100, 300]) {
      test('SEQ-24 count=$n → 정확히 $n문항 (무한 루프 없음)', () {
        expect(gen.generate('SEQ-24', n).length, n);
      }, timeout: const Timeout(Duration(seconds: 30)));
    }

    test('count=40 → 서로 다른 40문항', () {
      final ps = gen.generate('SEQ-19', 40);
      expect(ps.map((p) => p.question).toSet().length, 40);
    });

    test('4지선다·정답 보기 형식 유지, 초항·공비 다양', () {
      final ps = gen.generate('SEQ-19', 60);
      final optionLine = RegExp(r'^(\d)\.\s+(.+)$', multiLine: true);
      final a1s = <int>{};
      final rs = <int>{};
      for (final p in ps) {
        final opts = optionLine.allMatches(p.question).toList();
        expect(opts.length, 4, reason: p.question);
        expect(opts.map((m) => m.group(2)).toSet().length, 4);
        final chosen = chosenOption(p);
        expect(p.explanation.contains(chosen), isTrue);
        final m = RegExp(r'a₁=(-?\d+), r=(-?\d+)').firstMatch(chosen)!;
        final a1 = int.parse(m.group(1)!);
        final r = int.parse(m.group(2)!);
        a1s.add(a1);
        rs.add(r);
        // 문제의 앞 4항이 정답 (a₁, r)과 일치
        final terms = RegExp(r'등비수열 (.+), …')
            .firstMatch(p.question)!
            .group(1)!
            .split(', ')
            .map(int.parse)
            .toList();
        expect(terms, [for (var i = 0; i < 4; i++) a1 * pow(r, i).toInt()]);
      }
      expect(a1s.length, greaterThanOrEqualTo(6));
      expect(rs.length, greaterThanOrEqualTo(5));
    });
  });

  // ───────────────────────── 2. H-CB-05 ─────────────────────────
  group('H-CB-05 중복조합: JSON 뱅크가 아니라 생성기가 공급', () {
    test('레벨 제목은 중복조합, ID 불변', () {
      final lv = highCombinationSkillLevels.singleWhere(
        (l) => l.id == 'H-CB-05',
      );
      expect(lv.titleKo, contains('중복조합'));
      expect(lv.levelNumber, 5);
    });

    test('generateAsync → 모두 중복조합 문항, 정답은 직접 센 값과 일치', () async {
      final ps = await MathProblemGenerator().generateAsync('H-CB-05', 40);
      expect(ps.length, 40);
      expect(ps.map((p) => p.question).toSet().length, 40);
      final kinds = <String>{};
      for (final p in ps) {
        expect(p.explanation, contains('중복조합'), reason: p.question);
        expect(p.question.contains('^'), isFalse, reason: p.question);
        final q = p.question;
        int expected;
        RegExpMatch? m;
        if ((m = RegExp('([$subDigits]+)H([$subDigits]+)의 값').firstMatch(q)) !=
            null) {
          kinds.add('value');
          expected = multisets(
            decode(m!.group(1)!, subDigits),
            decode(m.group(2)!, subDigits),
          );
        } else if ((m = RegExp(r'(\d+)종류의 과자 중 (\d+)개').firstMatch(q)) !=
            null) {
          kinds.add('snack');
          expected = multisets(int.parse(m!.group(1)!), int.parse(m.group(2)!));
        } else if ((m = RegExp(r'(\d+)종류 중에서 (\d+)개를 고르려고').firstMatch(q)) !=
            null) {
          kinds.add('atLeastOne');
          final n = int.parse(m!.group(1)!);
          final r = int.parse(m.group(2)!);
          expected = multisets(n, r - n); // 각 종류 1개씩 먼저 고른 뒤 남은 r−n개
        } else if ((m = RegExp(r'사탕 (\d+)개를 (\d+)명').firstMatch(q)) != null) {
          kinds.add('candy');
          expected = multisets(int.parse(m!.group(2)!), int.parse(m.group(1)!));
        } else if ((m = RegExp(r'= (\d+)을 만족하는 (음이 아닌|양의) 정수 \(([^)]+)\)')
                .firstMatch(q)) !=
            null) {
          final sum = int.parse(m!.group(1)!);
          final nVars = m.group(3)!.split(',').length;
          if (m.group(2) == '양의') {
            kinds.add('positive');
            expected = solutions(nVars, sum - nVars);
          } else {
            kinds.add('nonneg');
            expected = solutions(nVars, sum);
          }
        } else if ((m = RegExp('\\((x\\+y\\+z|a\\+b\\+c\\+d)\\)([$supDigits]+)의 전개식')
                .firstMatch(q)) !=
            null) {
          kinds.add('expansion');
          final nVars = m!.group(1) == 'x+y+z' ? 3 : 4;
          expected = solutions(nVars, decode(m.group(2)!, supDigits));
        } else {
          fail('알 수 없는 H-CB-05 문형: $q');
        }
        expect(p.answer, '$expected', reason: q);
      }
      expect(kinds.length, greaterThanOrEqualTo(6), reason: '$kinds');
    });
  });

  // ───────────────────────── 3. H-CB-06 ─────────────────────────
  group('H-CB-06 제목 ↔ 내용 일치', () {
    test('제목은 "같은 물건의 배열", ID·번호 불변, 13단계 유지', () {
      final ids = highCombinationSkillLevels.map((l) => l.id).toList();
      expect(ids, [
        for (var i = 1; i <= 13; i++) 'H-CB-${i.toString().padLeft(2, '0')}',
      ]);
      final lv = highCombinationSkillLevels.singleWhere(
        (l) => l.id == 'H-CB-06',
      );
      expect(lv.levelNumber, 6);
      expect(lv.titleKo, contains('같은 물건의 배열'));
      expect(lv.titleKo, isNot(contains('조합')));
      expect(lv.titleEn.toLowerCase(), contains('arrangement'));
    });

    test('문항은 모두 같은 것이 있는 배열이며 정답은 n!/(p!q!…)', () {
      final ps = HighProbabilityProblemGenerator().generate('H-CB-06', 30);
      expect(ps.length, 30);
      for (final p in ps) {
        expect(p.question, contains('나열'), reason: p.question);
        final parts = RegExp(r'(\d+)개')
            .allMatches(p.question)
            .map((m) => int.parse(m.group(1)!))
            .toList();
        var denom = 1;
        for (final x in parts) {
          denom *= factorial(x);
        }
        final total = parts.fold<int>(0, (a, b) => a + b);
        expect(p.answer, '${factorial(total) ~/ denom}', reason: p.question);
      }
    });
  });

  // ───────────────────────── 4. 빈 JSON 뱅크 → 생성기 ─────────────────────────
  group('빈 JSON 뱅크 H-PE-07·H-PE-08·H-CPX-07 → 생성기 공급', () {
    for (final id in ['H-PE-07', 'H-PE-08', 'H-CPX-07']) {
      test('$id: 뱅크 파일은 비어 있고, generateAsync는 20문항을 준다', () async {
        final file = File('assets/questions/high/$id.json');
        expect(file.existsSync(), isTrue);
        final bank =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        expect((bank['problems'] as List), isEmpty);

        final ps = await MathProblemGenerator().generateAsync(id, 20);
        expect(ps.length, 20);
        expect(ps.map((p) => p.question).toSet().length, 20);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty);
          expect(p.explanation.trim(), isNotEmpty);
        }
      });
    }

    test('H-CPX-07: 마지막 항은 문자 n이 아니라 실제 지수(위첨자)로 쓴다', () async {
      final ps = await MathProblemGenerator().generateAsync('H-CPX-07', 40);
      for (final p in ps) {
        expect(p.question.contains('^'), isFalse, reason: p.question);
        final m = RegExp(
          '^1·i \\+ 2·i² \\+ ⋯ \\+ (\\d+)·i([$supDigits]+) = \\?',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        expect(decode(m.group(2)!, supDigits), n, reason: p.question);
        // 1·i + 2·i² + … + n·iⁿ 을 직접 합한다
        var re = 0, im = 0;
        var cr = 0, ci = 1; // i¹
        for (var k = 1; k <= n; k++) {
          re += k * cr;
          im += k * ci;
          final nr = -ci;
          final ni = cr;
          cr = nr;
          ci = ni;
        }
        expect(chosenOption(p), formatComplex(re, im), reason: p.question);
      }
    });

    test('H-PE-07·08 새 문형 포함 정답을 (n≤8) 전수 열거로 검증', () {
      final seen = <String>{};
      for (var seed = 0; seed < 60; seed++) {
        final gen = HighProbabilityProblemGenerator(random: Random(seed));
        for (final id in ['H-PE-07', 'H-PE-08']) {
          for (final prob in gen.generate(id, 6)) {
            final q = prob.question;
            final n = int.parse(RegExp(r'(\d+)명').firstMatch(q)!.group(1)!);
            if (n > 8) continue;
            int brute;
            String kind;
            if (q.contains('이웃하지 않고')) {
              kind = '07 비인접+C맨앞';
              brute = countPerms(
                n,
                (p) => !adjacent(p, 0, 1) && p[2] != 0,
              );
            } else if (q.contains('반드시 나란히')) {
              kind = '07 나란히+C맨앞';
              brute = countPerms(n, (p) => adjacent(p, 0, 1) && p[2] != 0);
            } else if (q.contains('서로 떨어지게')) {
              kind = '07 나란히+CD떨어짐';
              brute = countPerms(
                n,
                (p) => adjacent(p, 0, 1) && !adjacent(p, 2, 3),
              );
            } else if (q.contains('D는 맨 앞에')) {
              kind = '07 ABC연달아+D맨앞';
              brute = countPerms(
                n,
                (p) => consecutive3(p, 0, 1, 2) && p[3] != 0,
              );
            } else if (q.contains('맨 앞과 맨 뒤에 모두')) {
              kind = '08 C양끝제외';
              brute = countPerms(
                n,
                (p) => adjacent(p, 0, 1) && p[2] != 0 && p[2] != n - 1,
              );
            } else if (q.contains('맨 앞 두 칸')) {
              kind = '08 AB앞두칸제외';
              brute = countPerms(
                n,
                (p) => adjacent(p, 0, 1) && min(p[0], p[1]) != 0,
              );
            } else if (q.contains('두 사람 모두')) {
              kind = '08 AB양끝제외';
              brute = countPerms(
                n,
                (p) =>
                    adjacent(p, 0, 1) &&
                    p[0] != 0 &&
                    p[0] != n - 1 &&
                    p[1] != 0 &&
                    p[1] != n - 1,
              );
            } else if (q.contains('맨 앞 세 칸')) {
              kind = '08 ABC앞세칸제외';
              brute = countPerms(
                n,
                (p) =>
                    consecutive3(p, 0, 1, 2) &&
                    min(p[0], min(p[1], p[2])) != 0,
              );
            } else {
              fail('알 수 없는 문형: $q');
            }
            expect(prob.answer, '$brute', reason: '$kind / $q');
            seen.add(kind);
          }
        }
      }
      expect(seen.length, 8, reason: '$seen');
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  // ───────────────────────── 5. M-ADD/SUB/MUL/DIV-07~11 ─────────────────────────
  group('M-ADD/SUB/MUL/DIV-07~11: 진도 레인에서 의도적으로 숨김', () {
    final hidden = [
      for (final p in ['M-ADD', 'M-SUB', 'M-MUL', 'M-DIV'])
        for (var i = 7; i <= 11; i++) '$p-${i.toString().padLeft(2, '0')}',
    ];
    final laneIds = <String>{
      for (final tab in CurriculumProgressTab.values)
        for (final lane in CurriculumProgressTree.lanesFor(tab)) ...lane.levelIds,
    };

    test('20개 레벨은 정의·생성기는 살아 있으나 어떤 진도 레인에도 없다', () {
      expect(hidden.length, 20);
      for (final id in hidden) {
        expect(findSkillLevel(id), isNotNull, reason: id);
        expect(laneIds.contains(id), isFalse, reason: '$id 가 레인에 노출됨');
        expect(MathProblemGenerator().generate(id, 3), isNotEmpty, reason: id);
      }
    });

    test('무리수 연산은 M-IRR 행이 맡는다', () {
      expect(laneIds.contains('M-IRR-01'), isTrue);
      expect(laneIds.contains('M-IRR-14'), isTrue);
    });
  });
}
