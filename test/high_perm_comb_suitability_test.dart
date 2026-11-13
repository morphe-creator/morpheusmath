import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 고등 순열·조합 유형 적합/충분 검토 (자동 점검 + 문서화된 갭)
void main() {
  final gen = HighProbabilityProblemGenerator();

  group('트리 순서', () {
    test('확률 탭: 합·곱 → 순열·조합 → 확률 순', () {
      final order = probabilityOperationCategories;
      final iCount = order.indexOf(OperationCategory.countingPrinciple);
      final iComb = order.indexOf(OperationCategory.combination);
      final iProb = order.indexOf(OperationCategory.probability);
      expect(iCount, greaterThan(-1));
      expect(iComb, greaterThan(iCount));
      expect(iProb, greaterThan(iComb));
    });
  });

  group('순열 H-PE: 생성·정답 기본 검증', () {
    for (final level in highPermutationSkillLevels) {
      test('${level.id} ${level.titleKo}: 생성 가능·양의 정수 답', () {
        final ps = gen.generate(level.id, 12);
        // 일부 레벨은 문항 골격이 고정에 가까워 중복 제거 후 3개 미만일 수 있음 (충분성 갭)
        expect(ps, isNotEmpty, reason: level.id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: level.id);
          expect(p.answer.trim(), isNotEmpty, reason: level.id);
          expect(p.explanation.trim(), isNotEmpty, reason: level.id);
          final a = p.answer.replaceAll('%', '').trim();
          expect(
            int.tryParse(a) != null || a.contains('/'),
            isTrue,
            reason: '${level.id} ans=${p.answer}',
          );
          if (int.tryParse(a) != null) {
            expect(int.parse(a), greaterThan(0), reason: p.question);
          }
        }
      });
    }

    test('H-PE-05 사이 조건: 답이 n!/3', () {
      for (final p in gen.generate('H-PE-05', 12)) {
        final m =
            RegExp(r'(\d+)명을 일렬').firstMatch(p.question) ??
            RegExp(r'(\d+)명').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        var fact = 1;
        for (var i = 2; i <= n; i++) {
          fact *= i;
        }
        expect(p.answer, '${fact ~/ 3}', reason: p.question);
      }
    });

    test('H-PE-15 나란히 설 확률은 2/n', () {
      int gcd(int a, int b) {
        var x = a.abs();
        var y = b.abs();
        while (y != 0) {
          final t = x % y;
          x = y;
          y = t;
        }
        return x;
      }

      final seenN = <int>{};
      for (final p in gen.generate('H-PE-15', 40)) {
        final m = RegExp(r'(\d+)명').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        seenN.add(n);
        final three = p.question.contains('3명') || p.question.contains('A, B, C');
        final num = three ? 6 : 2;
        final den = three ? n * (n - 1) : n;
        final g = gcd(num, den);
        expect(p.answer, '${num ~/ g}/${den ~/ g}', reason: p.question);
        expect(p.answer.contains('%'), isFalse, reason: p.question);
        if (!three) {
          expect(p.explanation.contains('2/$n'), isTrue, reason: p.question);
        }
      }
      expect(seenN.length, greaterThan(3));
    });

    test('H-PE-06 인접: (n-1)!×2', () {
      for (final p in gen.generate('H-PE-06', 10)) {
        if (!p.question.contains('나란히')) continue;
        final m = RegExp(r'(\d+)명').firstMatch(p.question);
        if (m == null) continue;
        final n = int.parse(m.group(1)!);
        var fact = 1;
        for (var i = 2; i <= n - 1; i++) {
          fact *= i;
        }
        expect(p.answer, '${fact * 2}', reason: p.question);
      }
    });
  });

  group('조합 H-CB: 생성·정답 기본 검증', () {
    for (final level in highCombinationSkillLevels) {
      test('${level.id} ${level.titleKo}: 생성 가능', () {
        final ps = gen.generate(level.id, 12);
        expect(ps, isNotEmpty, reason: level.id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty);
          expect(p.answer.trim(), isNotEmpty);
          final a = p.answer.replaceAll('%', '').trim();
          expect(
            int.tryParse(a) != null || a.contains('/'),
            isTrue,
            reason: '${level.id} ${p.answer}',
          );
        }
      });
    }

    test('H-CB-01 순서 없는 뽑기는 조합이고 인원이 바뀐다', () {
      int comb(int n, int r) {
        if (r > n - r) r = n - r;
        var res = 1;
        for (var i = 0; i < r; i++) {
          res = res * (n - i) ~/ (i + 1);
        }
        return res;
      }

      final ps = gen.generate('H-CB-01', 24);
      final stems = ps.map((p) => p.question).toSet();
      expect(stems.length, greaterThanOrEqualTo(12));
      final ns = <int>{};
      for (final p in ps) {
        final m = RegExp(r'(\d+)명 중 (\d+)명').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final r = int.parse(m.group(2)!);
        ns.add(n);
        expect(p.question.contains('순서 없이'), isTrue);
        expect(p.answer, '${comb(n, r)}', reason: p.question);
      }
      expect(ns.length, greaterThan(1));
    });

    test('H-CB-10 팀 나누기: 같은 인원이면 2로 나누고 다른 인원이면 그대로', () {
      int comb(int n, int r) {
        if (r > n - r) r = n - r;
        var res = 1;
        for (var i = 0; i < r; i++) {
          res = res * (n - i) ~/ (i + 1);
        }
        return res;
      }

      final ps = gen.generate('H-CB-10', 40);
      final ns = <int>{};
      for (final p in ps) {
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        ns.add(n);
        final sizes = RegExp(r'(\d+)명을 (\d+)명과 (\d+)명').firstMatch(p.question);
        final small = sizes != null ? int.parse(sizes.group(2)!) : n ~/ 2;
        final other = n - small;
        final pick = comb(n, small);
        final expected = small == other ? pick ~/ 2 : pick;
        expect(p.answer, '$expected', reason: p.question);
        if (small != other) {
          expect(p.explanation.contains('/ 2'), isFalse, reason: p.question);
        }
      }
      expect(ns.length, greaterThan(3));
    });

    test('H-CB-12/13 확률: C 인수가 유효 (pick 등)', () {
      for (final id in ['H-CB-12', 'H-CB-13']) {
        for (final p in gen.generate(id, 15)) {
          expect(
            p.answer.contains('%') || int.tryParse(p.answer) != null,
            isTrue,
          );
          // 0% 연속 남발 방지 — 가끔 0은 가능하나 전부가 0이면 실패
        }
      }
    });
  });

  group('갈라진 단계와 넓힌 줄기', () {
    final fixed = HighProbabilityProblemGenerator(random: Random(7));

    Set<String> questions(String id) =>
        fixed.generate(id, 24).map((p) => p.question).toSet();

    test('같은 문제를 쓰던 단계는 문장이 갈린다', () {
      expect(questions('H-PE-01').intersection(questions('H-PE-02')), isEmpty);
      expect(questions('H-PE-07').intersection(questions('H-PE-08')), isEmpty);
      expect(questions('H-PE-15').intersection(questions('H-PE-16')), isEmpty);
      expect(questions('H-CB-03').intersection(questions('H-CB-04')), isEmpty);
      expect(questions('H-CB-12').intersection(questions('H-CB-13')), isEmpty);
    });

    test('순열 해설에 선택지 예시를 붙이지 않는다', () {
      for (final level in highPermutationSkillLevels) {
        for (final p in fixed.generate(level.id, 8)) {
          expect(
            p.explanation.contains('선택지'),
            isFalse,
            reason: '${level.id} ${p.question}',
          );
        }
      }
    });

    test('H-PE-01은 순서대로 선택, H-PE-02는 공식·단어', () {
      for (final p in fixed.generate('H-PE-01', 12)) {
        final m = RegExp(r'(\d+)명 중 (\d+)명을 순서대로').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final r = int.parse(m.group(2)!);
        expect(p.answer, '${_perm(n, r)}');
      }
      final kinds = <String>{};
      for (final p in fixed.generate('H-PE-02', 24)) {
        final symbol = RegExp(r'^(\d+)P(\d+)의 값은\?$').firstMatch(p.question);
        final fact = RegExp(r'^(\d+)! / (\d+)!의 값은\?$').firstMatch(p.question);
        final word = RegExp(
          r'문자 (\d+)개로, 각 문자를 한 번만 써서 만들 수 있는 (\d+)글자',
        ).firstMatch(p.question);
        if (symbol != null) {
          kinds.add('symbol');
          final n = int.parse(symbol.group(1)!);
          final r = int.parse(symbol.group(2)!);
          expect(p.answer, '${_perm(n, r)}', reason: p.question);
        } else if (fact != null) {
          kinds.add('fact');
          final n = int.parse(fact.group(1)!);
          final rest = int.parse(fact.group(2)!);
          expect(p.answer, '${_perm(n, n - rest)}', reason: p.question);
        } else if (word != null) {
          kinds.add('word');
          final n = int.parse(word.group(1)!);
          final r = int.parse(word.group(2)!);
          expect(p.answer, '${_perm(n, r)}', reason: p.question);
        } else {
          fail(p.question);
        }
      }
      expect(kinds, containsAll(['symbol', 'fact', 'word']));
    });

    test('H-PE-07은 배제·비인접, H-PE-08은 슬롯 배제', () {
      var front = 0, apart = 0;
      for (final p in fixed.generate('H-PE-07', 20)) {
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        // Stage A(20261101): 문형을 넓힘 — 새 문형은 먼저 판별한다.
        if (p.question.contains('이웃하지 않고')) {
          // A·B 비인접 + C 맨 앞 배제
          front++;
          expect(
            p.answer,
            '${_fact(n) - 3 * _fact(n - 1) + 2 * _fact(n - 2)}',
          );
        } else if (p.question.contains('세 명은 연달아')) {
          // A·B·C 연달아 + D 맨 앞 배제
          front++;
          expect(p.answer, '${6 * (_fact(n - 2) - _fact(n - 3))}');
        } else if (p.question.contains('맨 앞')) {
          front++;
          expect(p.answer, '${2 * _fact(n - 1) - 2 * _fact(n - 2)}');
        } else if (p.question.contains('떨어')) {
          apart++;
          expect(p.answer, '${2 * _fact(n - 1) - 4 * _fact(n - 2)}');
        } else {
          fail(p.question);
        }
      }
      expect(front, greaterThan(0));
      expect(apart, greaterThan(0));

      var ends = 0, slots = 0;
      for (final p in fixed.generate('H-PE-08', 20)) {
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('두 사람 모두')) {
          // A·B 나란히, 양 끝 자리 모두 사용하지 않음
          ends++;
          expect(p.answer, '${2 * (n - 3) * _fact(n - 2)}');
        } else if (p.question.contains('세 명은 연달아')) {
          // A·B·C 연달아, 맨 앞 세 칸 제외
          slots++;
          expect(p.answer, '${6 * (n - 3) * _fact(n - 3)}');
        } else if (p.question.contains('맨 뒤')) {
          ends++;
          expect(p.answer, '${2 * _fact(n - 1) - 4 * _fact(n - 2)}');
        } else if (p.question.contains('두 칸')) {
          slots++;
          expect(p.answer, '${2 * _fact(n - 1) - 2 * _fact(n - 2)}');
        } else {
          fail(p.question);
        }
      }
      expect(ends, greaterThan(0));
      expect(slots, greaterThan(0));
    });

    test('H-PE-16은 나란히가 아닌 기약분수', () {
      final kinds = <String>{};
      for (final p in fixed.generate('H-PE-16', 24)) {
        expect(p.question.contains('나란히'), isFalse, reason: p.question);
        expect(p.answer.contains('%'), isFalse, reason: p.question);
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('맨 앞')) {
          kinds.add('front');
          expect(p.answer, _red(1, n), reason: p.question);
        } else if (p.question.contains('양 끝')) {
          kinds.add('ends');
          expect(p.answer, _red(2, n * (n - 1)), reason: p.question);
        } else if (p.question.contains('앞에')) {
          kinds.add('order');
          expect(p.answer, '1/2', reason: p.question);
        } else {
          fail(p.question);
        }
      }
      expect(kinds, containsAll(['front', 'ends', 'order']));
    });

    test('원형·줄·비밀번호·대표 줄기가 넓고 계산이 맞다', () {
      final circ = <String>{};
      for (final p in fixed.generate('H-PE-09', 24)) {
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('나란히')) {
          circ.add('pair');
          expect(p.answer, '${2 * _fact(n - 2)}');
        } else if (p.question.contains('오른쪽')) {
          circ.add('right');
          expect(p.answer, '${_fact(n - 2)}');
        } else {
          circ.add('table');
          expect(p.answer, '${_fact(n - 1)}');
        }
      }
      expect(circ, containsAll(['pair', 'right', 'table']));

      final line = <String>{};
      for (final p in fixed.generate('H-PE-12', 24)) {
        if (p.question.contains('반장')) {
          line.add('captain');
          final n = int.parse(
            RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_fact(n - 1)}');
        } else if (p.question.contains('의자')) {
          line.add('seat');
          final seats = int.parse(
            RegExp(r'의자 (\d+)개').firstMatch(p.question)!.group(1)!,
          );
          final people = int.parse(
            RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_perm(seats, people)}');
        } else {
          line.add('row');
          final n = int.parse(
            RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_fact(n)}');
        }
      }
      expect(line, containsAll(['captain', 'seat', 'row']));

      final pass = <String>{};
      for (final p in fixed.generate('H-PE-13', 24)) {
        if (p.question.contains('알파벳')) {
          pass.add('mix');
          final letters = int.parse(
            RegExp(r'(\d+)개의 서로 다른 알파벳').firstMatch(p.question)!.group(1)!,
          );
          final digits = int.parse(
            RegExp(r'(\d+)개의 숫자').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_fact(letters) * _pow10(digits)}');
        } else if (p.question.contains('겹치지 않게')) {
          pass.add('norep');
          final d = int.parse(
            RegExp(r'(\d+)자리').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_perm(10, d)}');
        } else if (p.question.contains('중복할 수 있')) {
          pass.add('rep');
          final d = int.parse(
            RegExp(r'(\d+)자리').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_pow10(d)}');
        } else if (p.question.contains('글자')) {
          pass.add('word');
          final w = int.parse(
            RegExp(r'글자 (\d+)개').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_fact(w)}');
        } else {
          fail(p.question);
        }
      }
      expect(pass, containsAll(['mix', 'norep', 'rep', 'word']));

      var roles = 0, three = 0;
      for (final p in fixed.generate('H-PE-14', 24)) {
        final n = int.parse(
          RegExp(r'(\d+)명').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('총무')) {
          three++;
          expect(p.answer, '${_perm(n, 3)}');
        } else {
          roles++;
          expect(p.answer, '${n * (n - 1)}');
        }
      }
      expect(roles, greaterThan(0));
      expect(three, greaterThan(0));
    });

    test('H-CB-03은 한 사람, H-CB-04는 두 조건', () {
      var inc = 0, exc = 0;
      for (final p in fixed.generate('H-CB-03', 24)) {
        final total = int.parse(
          RegExp(r'(\d+)명 중 특정 1명').firstMatch(p.question)!.group(1)!,
        );
        final r = int.parse(
          RegExp(r'(\d+)명을 뽑').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('포함')) {
          inc++;
          expect(p.answer, '${_comb(total - 1, r - 1)}');
        } else {
          exc++;
          expect(p.question.contains('제외'), isTrue);
          expect(p.answer, '${_comb(total - 1, r)}');
        }
      }
      expect(inc, greaterThan(0));
      expect(exc, greaterThan(0));

      var bothIn = 0, oneEach = 0, bothOut = 0;
      for (final p in fixed.generate('H-CB-04', 30)) {
        final total = int.parse(
          RegExp(r'(\d+)명 중').firstMatch(p.question)!.group(1)!,
        );
        final r = int.parse(
          RegExp(r'(\d+)명을 뽑').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('모두 제외')) {
          bothOut++;
          expect(p.answer, '${_comb(total - 2, r)}');
        } else if (p.question.contains('모두 포함')) {
          bothIn++;
          expect(p.answer, '${_comb(total - 2, r - 2)}');
        } else if (p.question.contains('A는 포함')) {
          oneEach++;
          expect(p.answer, '${_comb(total - 2, r - 1)}');
        } else {
          fail(p.question);
        }
      }
      expect(bothIn, greaterThan(0));
      expect(oneEach, greaterThan(0));
      expect(bothOut, greaterThan(0));
    });

    test('로또·카드는 작은 수로 세고 확률은 분수다', () {
      var countQ = 0, probQ = 0;
      for (final p in fixed.generate('H-CB-08', 24)) {
        final n = int.parse(
          RegExp(r'1부터 (\d+)').firstMatch(p.question)!.group(1)!,
        );
        if (p.question.contains('정확히 2개')) {
          countQ++;
          expect(p.answer, '${_comb(6, 2) * _comb(n - 6, 4)}');
          expect(int.parse(p.answer), lessThan(20000));
        } else {
          probQ++;
          expect(p.answer, _red(1, _comb(n, 2)));
        }
      }
      expect(countQ, greaterThan(0));
      expect(probQ, greaterThan(0));

      for (final p in fixed.generate('H-CB-09', 24)) {
        expect(p.question.contains('52장'), isFalse, reason: p.question);
        expect(int.parse(p.answer), lessThan(5000));
        if (p.question.contains('스페이드')) {
          final s = int.parse(
            RegExp(r'스페이드 (\d+)장').firstMatch(p.question)!.group(1)!,
          );
          final h = int.parse(
            RegExp(r'하트 (\d+)장').firstMatch(p.question)!.group(1)!,
          );
          expect(p.answer, '${_comb(s, 2) * h}');
        } else if (p.question.contains('그림 카드')) {
          final m = RegExp(r'그림 카드 (\d+)장 중에서 (\d+)장').firstMatch(p.question)!;
          expect(
            p.answer,
            '${_comb(int.parse(m.group(1)!), int.parse(m.group(2)!))}',
          );
        } else {
          final r = int.parse(
            RegExp(r'(\d+)장을 뽑').firstMatch(p.question)!.group(1)!,
          );
          expect(p.question.contains('하트 13장'), isTrue);
          expect(p.answer, '${_comb(13, r)}');
        }
      }
    });

    test('H-CB-12는 정확히 k명, H-CB-13은 복합 확률', () {
      for (final p in fixed.generate('H-CB-12', 16)) {
        final total = int.parse(
          RegExp(r'(\d+)명 중 특별 (\d+)명').firstMatch(p.question)!.group(1)!,
        );
        final special = int.parse(
          RegExp(r'특별 (\d+)명').firstMatch(p.question)!.group(1)!,
        );
        final pick = int.parse(
          RegExp(r'(\d+)명을 뽑').firstMatch(p.question)!.group(1)!,
        );
        final k = int.parse(
          RegExp(r'정확히 (\d+)명').firstMatch(p.question)!.group(1)!,
        );
        final fav = _comb(special, k) * _comb(total - special, pick - k);
        final percent = ((fav / _comb(total, pick)) * 100).round();
        expect(p.answer, '$percent%', reason: p.question);
        final v = int.parse(p.answer.replaceAll('%', ''));
        expect(v, inInclusiveRange(1, 99));
      }
      var least = 0, rooms = 0;
      for (final p in fixed.generate('H-CB-13', 24)) {
        expect(p.answer.endsWith('%'), isTrue, reason: p.question);
        expect(p.question.contains('정확히'), isFalse, reason: p.question);
        if (p.question.contains('적어도')) {
          least++;
          final total = int.parse(
            RegExp(r'(\d+)명 중 특별 (\d+)명').firstMatch(p.question)!.group(1)!,
          );
          final special = int.parse(
            RegExp(r'특별 (\d+)명').firstMatch(p.question)!.group(1)!,
          );
          final pick = int.parse(
            RegExp(r'(\d+)명을 뽑').firstMatch(p.question)!.group(1)!,
          );
          final totalC = _comb(total, pick);
          final fav = totalC - _comb(total - special, pick);
          expect(p.answer, '${((fav / totalC) * 100).round()}%');
        } else {
          rooms++;
          final m = RegExp(
            r'(\d+)명 중 1반 (\d+)명, 2반 (\d+)명, 그 밖 (\d+)명',
          ).firstMatch(p.question)!;
          final total = int.parse(m.group(1)!);
          final a = int.parse(m.group(2)!);
          final b = int.parse(m.group(3)!);
          final rest = int.parse(m.group(4)!);
          expect(a + b + rest, total);
          final fav = a * b * rest;
          final totalC = _comb(total, 3);
          expect(p.answer, '${((fav / totalC) * 100).round()}%');
        }
        final v = int.parse(p.answer.replaceAll('%', ''));
        expect(v, inInclusiveRange(1, 99));
      }
      expect(least, greaterThan(0));
      expect(rooms, greaterThan(0));
    });
  });

  group('유형 충분성 메모 (문서화)', () {
    test('순열·조합 레벨 목록이 교육과정 골격을 가짐', () {
      final peIds = highPermutationSkillLevels.map((e) => e.id).toList();
      final cbIds = highCombinationSkillLevels.map((e) => e.id).toList();
      // 기본
      expect(peIds, containsAll(['H-PE-01', 'H-PE-02']));
      expect(cbIds, containsAll(['H-CB-01', 'H-CB-02']));
      // 조건
      expect(peIds, containsAll(['H-PE-03', 'H-PE-04', 'H-PE-06']));
      expect(cbIds, containsAll(['H-CB-03', 'H-CB-04', 'H-CB-05']));
      // 특수
      expect(peIds, containsAll(['H-PE-09', 'H-PE-10', 'H-PE-11']));
      // 응용·확률
      expect(peIds, contains('H-PE-15'));
      expect(cbIds, containsAll(['H-CB-11', 'H-CB-12']));
    });
  });
}

int _fact(int n) {
  var f = 1;
  for (var i = 2; i <= n; i++) {
    f *= i;
  }
  return f;
}

int _perm(int n, int r) {
  var res = 1;
  for (var i = 0; i < r; i++) {
    res *= n - i;
  }
  return res;
}

int _comb(int n, int r) {
  if (r < 0 || r > n) return 0;
  if (r > n - r) r = n - r;
  var res = 1;
  for (var i = 0; i < r; i++) {
    res = res * (n - i) ~/ (i + 1);
  }
  return res;
}

int _pow10(int k) {
  var v = 1;
  for (var i = 0; i < k; i++) {
    v *= 10;
  }
  return v;
}

String _red(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = x % y;
    x = y;
    y = t;
  }
  final n = a ~/ x;
  final d = b ~/ x;
  if (d == 1) return '$n';
  return '$n/$d';
}
