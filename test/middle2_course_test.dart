import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';

import 'elementary_upper_kit.dart';

// ───── 정답을 생성기와 다른 방법(긴 나눗셈 · 전수 조사)으로 다시 계산하는 도구 ─────

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

/// n/d 를 긴 나눗셈으로 소수점 아래 [k]자리까지: `0.3454545…` 의 숫자열 `0|345454…`.
String _divDigits(int n, int d, int k) {
  final b = StringBuffer('${n ~/ d}|');
  var rem = n % d;
  for (var i = 0; i < k; i++) {
    rem *= 10;
    b.write(rem ~/ d);
    rem %= d;
  }
  return b.toString();
}

/// n/d 가 나누어떨어지는 소수인지(긴 나눗셈이 60자리 안에 끝나는지).
bool _terminates(int n, int d) {
  var rem = n % d;
  for (var i = 0; i < 60; i++) {
    if (rem == 0) return true;
    rem = rem * 10 % d;
  }
  return rem == 0;
}

final _dotRe = RegExp(r'^(\d+)\.(\d*)\\dot\{(\d+)\}$');

/// 화면 표기(순환소수 `0.3\dot{45}` 또는 유한소수 `0.345`)를 소수점 아래 [k]자리 숫자열로.
String _expandText(String s, int k) {
  final m = _dotRe.firstMatch(s);
  if (m != null) {
    final b = StringBuffer(m[2]!);
    while (b.length < k) {
      b.write(m[3]!);
    }
    return '${int.parse(m[1]!)}|${b.toString().substring(0, k)}';
  }
  final f = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(s)!;
  return '${int.parse(f[1]!)}|${(f[2] ?? '').padRight(k, '0')}';
}

(int, int) _parseFrac(String a) {
  final m = RegExp(r'^(\d+)(?:/(\d+))?$').firstMatch(a)!;
  return (int.parse(m[1]!), int.parse(m[2] ?? '1'));
}

double _approx(String dotted) {
  final e = _expandText(dotted, 15).split('|');
  return double.parse('${e[0]}.${e[1]}');
}

/// 펼친 표기 `0.3454545…` 에서 (정수, 앞부분, 마디): 앞부분이 가장 짧고 마디가 가장 짧으며 두 번 이상 되풀이.
(String, String, String) _readExpanded(String s) {
  final m = RegExp(r'^(\d+)\.(\d+)…$').firstMatch(s)!;
  final ds = m[2]!;
  for (var h = 0; h < ds.length; h++) {
    final rest = ds.substring(h);
    for (var p = 1; p * 2 <= rest.length; p++) {
      if (rest.length % p != 0) continue;
      if (rest.substring(0, p) * (rest.length ~/ p) == rest) return (m[1]!, ds.substring(0, h), rest.substring(0, p));
    }
  }
  throw StateError('되풀이가 없는 펼친 표기: $s');
}

/// 문항 하나의 정답을 따로 계산해 맞는지 본다. 모르는 꼴이면 실패로 알린다.
String? _verify(ElemProblem p) {
  final q = p.prompt;
  final a = p.answer;
  RegExpMatch? m;
  bool isMatch(String re) => (m = RegExp(re).firstMatch(q)) != null;
  String g(int i) => m![i]!;
  int gi(int i) => int.parse(m![i]!);

  // 순환소수 → 기약분수
  if (isMatch(r'^(\d+\.\d*\\dot\{\d+\})(?:을|를) 기약분수로 나타내면\?$')) {
    final (n, d) = _parseFrac(a);
    if (_gcd(n, d) != 1) return '기약분수가 아님';
    return _divDigits(n, d, 40) == _expandText(g(1), 40) ? null : '값이 다름';
  }
  // 분수 → 유한소수
  if (isMatch(r'^\{(\d+)/(\d+)\}(?:을|를) 소수로 나타내면\?$')) {
    return _terminates(gi(1), gi(2)) && _divDigits(gi(1), gi(2), 12) == _expandText(a, 12) ? null : '소수가 다름';
  }
  if (isMatch(r'^\{(\d+)/(\d+)\} = \{□/(\d+)\}에서')) {
    return int.parse(a) * gi(2) == gi(1) * gi(3) ? null : '□가 다름';
  }
  if (isMatch(r'^\{(\d+)/(\d+)\}(?:을|를) 소수로 나타내면 유한소수와 무한소수 중') ||
      isMatch(r'^\{(\d+)/(\d+)\}(?:은|는) 유한소수일까요, 무한소수일까요\?$')) {
    return (_terminates(gi(1), gi(2)) ? '유한소수' : '무한소수') == a ? null : '판정이 다름';
  }
  if (q == '다음 중 유한소수로 나타낼 수 있는 것은?') {
    final ok = [
      for (final c in p.choices!)
        if (_terminates(_parseFrac(c.replaceAll(RegExp('[{}]'), '')).$1, _parseFrac(c.replaceAll(RegExp('[{}]'), '')).$2)) c,
    ];
    return ok.length == 1 && ok.single == a ? null : '유한소수 보기 $ok';
  }
  if (isMatch(r'^\{a/(\d+)\}를 소수로 나타내면 유한소수예요\. a에 알맞은 가장 작은 자연수는\?$')) {
    var x = 1;
    while (!_terminates(x, gi(1))) {
      x++;
    }
    return '$x' == a ? null : '가장 작은 a = $x';
  }
  if (isMatch(r'^\{a/(\d+)\}를 소수로 나타내면 유한소수예요\. a가 될 수 있는 두 자리 자연수는 모두 몇 개일까요\?$')) {
    final c = [for (var x = 10; x <= 99; x++) if (_terminates(x, gi(1))) x].length;
    return '$c' == a ? null : '개수 $c';
  }
  if (isMatch(r'^\{a/(\d+)\}를 소수로 나타내면 유한소수이고, 기약분수로 나타내면 \{1/b\}예요\. a가 가장 작은 두 자리 자연수일 때, b의 값은\?$')) {
    final den = gi(1);
    for (var x = 10; x <= 99; x++) {
      if (_terminates(x, den) && den % x == 0 && den ~/ x > 1) return '${den ~/ x}' == a ? null : 'b = ${den ~/ x}';
    }
    return '맞는 a가 없음';
  }
  if (isMatch(r'^순환소수 (\d+\.\d+…)의 순환마디는\?$')) {
    return _readExpanded(g(1)).$3 == a ? null : '마디 ${_readExpanded(g(1)).$3}';
  }
  if (isMatch(r'^(\d+\.\d+…)(?:을|를) 순환마디에 점을 찍어 바르게 나타낸 것은\?$')) {
    final (w, h, b) = _readExpanded(g(1));
    final target = _expandText('$w.$h\\dot{$b}', 40);
    final ok = [for (final c in p.choices!) if (_expandText(c, 40) == target) c];
    return ok.length == 1 && ok.single == a ? null : '맞는 보기 $ok';
  }
  if (isMatch(r'^\{(\d+)/(\d+)\}(?:을|를) 순환소수로 나타낸 것은\?$')) {
    final target = _divDigits(gi(1), gi(2), 40);
    final ok = [for (final c in p.choices!) if (_expandText(c, 40) == target) c];
    return ok.length == 1 && ok.single == a && a.contains(r'\dot{') ? null : '맞는 보기 $ok';
  }
  if (isMatch(r'^순환소수 (\d+\.\d*\\dot\{\d+\})에서 소수점 아래 (\d+)번째 자리의 숫자는\?$')) {
    final ds = _expandText(g(1), gi(2)).split('|')[1];
    return ds[gi(2) - 1] == a ? null : '숫자 ${ds[gi(2) - 1]}';
  }
  if (isMatch(r'^\{(\d+)/(\d+)\}(?:을|를) 소수로 나타낼 때 순환마디를 이루는 숫자는 몇 개일까요\?$')) {
    // 10의 위수: 2와 5를 뺀 분모 d' 에서 10^k ≡ 1 (mod d') 인 가장 작은 k.
    var d = gi(2) ~/ _gcd(gi(1), gi(2));
    while (d % 2 == 0) {
      d ~/= 2;
    }
    while (d % 5 == 0) {
      d ~/= 5;
    }
    var k = 1, t = 10 % d;
    while (t != 1 % d) {
      t = t * 10 % d;
      k++;
    }
    return '$k' == a ? null : '마디 길이 $k';
  }
  if (isMatch(r'^\{(\d+)/(\d+)\}(?:을|를) 소수로 나타낼 때, 소수점 아래 (\d+)번째 자리의 숫자는\?$')) {
    final ds = _divDigits(gi(1), gi(2), gi(3)).split('|')[1];
    return ds[gi(3) - 1] == a ? null : '숫자 ${ds[gi(3) - 1]}';
  }
  if (isMatch(r'^순환소수 (\d+)\.(\d*)\\dot\{(\d+)\}(?:을|를) x로 놓고 분수로 고칠 때, 소수 부분이 없어지는 식은\?$')) {
    final h = g(2).length, b = g(3).length;
    final hi = pow(10, h + b).toInt(), lo = pow(10, h).toInt();
    final want = '${hi}x − ${lo == 1 ? '' : lo}x';
    return want == a ? null : '식 $want';
  }
  if (isMatch(r'^(\d+\.\d*\\dot\{\d+\}) = \{□/(\d+)\}에서 □에 알맞은 수는\?$')) {
    return _divDigits(int.parse(a), gi(2), 40) == _expandText(g(1), 40) ? null : '□가 다름';
  }
  if (isMatch(r'^기약분수 \{p/q\}를 소수로 나타내면 (\d+\.\d*\\dot\{\d+\})(?:이에요|예요)\. q의 값은\?$')) {
    final target = _expandText(g(1), 40);
    final v = _approx(g(1));
    for (var den = 2; den <= 2000; den++) {
      final num = (v * den).round();
      if (_gcd(num, den) == 1 && _divDigits(num, den, 40) == target) return '$den' == a ? null : 'q = $den';
    }
    return 'q를 찾지 못함';
  }
  if (isMatch(r'^(\d+\.\d*\\dot\{\d+\}) ([+−]) (\d+\.\d*\\dot\{\d+\}) = \? \(기약분수\)$')) {
    final v = g(2) == '+' ? _approx(g(1)) + _approx(g(3)) : _approx(g(1)) - _approx(g(3));
    final (n, d) = _parseFrac(a);
    return _gcd(n, d) == 1 && (n / d - v).abs() < 1e-9 ? null : '계산 값 $v';
  }
  return '검사하지 못한 문항 꼴';
}

/// 「유리수와 순환소수」 문항만(식의 계산 · 일차부등식은 middle2_algebra_test 가 따로 검사한다).
Iterable<(ElemStage, ElemProblem)> _allProblems(int seeds) sync* {
  for (final u in ElemCourses.forGrade(8)!.units.where((u) => u.id == 'm2-rational')) {
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < seeds; seed++) {
          for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
            yield (s, p);
          }
        }
      }
    }
  }
}

void main() {
  test('중2 과정 구조: grade 8, 중2-… ID, 초등·중1 ID와 겹치지 않음', () {
    final course = ElemCourses.forGrade(8)!;
    expect(course.grade, 8);
    expect(ElemCourses.middleGrades, [7, 8, 9]);
    expect(elemCourseTitle(8), '중2 수학');
    expect(course.units.map((u) => u.id), ['m2-rational', 'm2-expr', 'm2-ineq', 'm2-system', 'm2-linfn', 'm2-fneq', 'm2-triangle', 'm2-quad', 'm2-similar', 'm2-pyth', 'm2-prob']);
    const codes = {
      'm2-rational': ['9수01-06'],
      'm2-expr': ['9수02-08', '9수02-09', '9수02-10'],
      'm2-ineq': ['9수02-11', '9수02-12'],
      'm2-system': ['9수02-13'],
      'm2-linfn': ['9수02-14', '9수02-15', '9수02-16'],
      'm2-fneq': ['9수02-17', '9수02-18'],
      'm2-triangle': ['9수03-09', '9수03-10'],
      'm2-quad': ['9수03-11'],
      'm2-similar': ['9수03-12', '9수03-13', '9수03-14'],
      'm2-pyth': ['9수03-15'],
      'm2-prob': ['9수04-05', '9수04-06'],
    };
    // 2학기 단원과 트리 수(삼각형의 성질 · 사각형의 성질 · 도형의 닮음 · 피타고라스 정리 · 경우의 수와 확률은 각각 4트리).
    const term2 = {'m2-triangle', 'm2-quad', 'm2-similar', 'm2-pyth', 'm2-prob'};
    const treeCount = {'m2-triangle': 4, 'm2-quad': 4, 'm2-similar': 4, 'm2-pyth': 4, 'm2-prob': 4};
    final before = <String>{
      for (var g = 1; g <= 7; g++)
        for (final u in ElemCourses.forGrade(g)!.units)
          for (final t in u.allTrees) ...[t.id, for (final s in t.stages) s.id, for (final s in t.stages) s.typeId],
    };
    final mine = <String>{};
    for (final u in course.units) {
      expect(u.grade, 8);
      expect(u.term, term2.contains(u.id) ? 2 : 1, reason: u.id);
      expect(u.achievementCodes, codes[u.id], reason: u.id);
      expect(u.trees.length, treeCount[u.id] ?? 3, reason: u.id);
      expect(u.applied.stages.length, 5);
      for (final t in u.allTrees) {
        expect(t.id.startsWith('중2-'), isTrue, reason: t.id);
        expect(before.contains(t.id), isFalse, reason: t.id);
        for (final s in t.stages) {
          expect(before.contains(s.id) || before.contains(s.typeId), isFalse, reason: s.id);
          expect(mine.add(s.id) && mine.add(s.typeId), isTrue, reason: s.id);
        }
      }
      for (final t in u.trees) {
        expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
        expect(t.stages.length, 2, reason: t.id);
      }
    }
  });

  test('중2 기존 레벨 연결은 실제 구현된 M-* 레벨만', () {
    final real = {for (final l in allSkillLevels) l.id: l};
    for (final u in ElemCourses.forGrade(8)!.units) {
      for (final t in u.allTrees) {
        for (final id in t.legacyLevelIds) {
          expect(real[id]?.implemented, isTrue, reason: '${t.id} → $id');
        }
      }
    }
  });

  test('중2 아랫단계 연결: 중1 정수와 유리수 · 소인수분해', () {
    expect(ElemPrereqMap.lowerOf('m2-rational').map((e) => e.label), ['중1 정수와 유리수', '중1 소인수분해']);
    final tree = ElemCourses.forGrade(8)!.units.first.trees.first;
    expect(ElemPrereqMap.unitOfTree(tree.id)?.unit.id, 'm2-rational');
    expect(ElemPrereqMap.unitOfTree('${tree.id}/final')?.unit.id, 'm2-rational');
  });

  test('중2 모든 단계가 10·20·30문제를 같은 문항 없이 만든다', () {
    for (final u in ElemCourses.forGrade(8)!.units) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          for (final n in ElemStage.countOptions) {
            for (var seed = 0; seed < 6; seed++) {
              final set = s.buildSet(Random(seed * 31 + n), count: n);
              expect(set.length, n, reason: '${s.id} $n문제');
              expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            }
          }
        }
      }
    }
  });

  test('중2 정답을 긴 나눗셈·전수 조사로 다시 계산해 대조한다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in _allProblems(8)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer), reason: '${s.id} ${p.prompt}');
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
        expect(p.choices!.length, greaterThanOrEqualTo(2), reason: '${s.id} ${p.prompt}');
      } else {
        expect(RegExp(r'^(\d{1,9}|\d+\.\d+|\d+/\d+)$').hasMatch(p.answer), isTrue, reason: '${s.id} ${p.answer}');
        expect(p.answer.length, lessThanOrEqualTo(p.inputLimit), reason: '${s.id} ${p.answer}');
      }
      final why = _verify(p);
      if (why != null) bad.add('${s.id}: ${p.prompt} => ${p.answer} ($why)');
    }
    expect(count, greaterThan(2000));
    expect(bad, isEmpty, reason: bad.take(8).join('\n'));
  });

  test('중2 문항 글: 수는 깔끔하고, 분수는 쌓는 표기, 지수는 위첨자 표기', () {
    for (final (s, p) in _allProblems(3)) {
      final all = [p.prompt, p.answer, p.explanation, ...?p.choices].join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\.0(?![\d\\])').hasMatch(all), isFalse, reason: '${s.id}: $all');
      // 화면 글의 분수는 {n/d}로만 쓴다(정답 칸은 입력 그대로 n/d).
      expect(RegExp(r'(?<![{\d])\d+/\d+(?!\d)').hasMatch([p.prompt, p.explanation, ...?p.choices].join(' ')), isFalse,
          reason: '${s.id}: $all');
      expect(all.contains('**'), isFalse, reason: all);
    }
  });

  test('중2 읽어주기: 문제와 보기를 어색한 기호 없이 읽는다', () {
    final weird = RegExp(r'[\\{}^…□/]|dot|  |,\s*,|분의 \D');
    final bad = <String>[];
    for (final (_, p) in _allProblems(2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        final cut = spoken.replaceAll(RegExp(r'분의 (에이|네모|피)'), '').replaceAll('네모', '');
        if (weird.hasMatch(cut)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });

  group('중2 읽어주기 예시', () {
    const cases = {
      r'0.3\dot{45}': '영 점 삼사오사오',
      r'1.\dot{6}': '일 점 육육육',
      r'12.\dot{285714}': '십이 점 이팔오칠일사이팔오칠일사',
      r'0.\dot{36}을 기약분수로 나타내면?': '영 점 삼육삼육을 기약분수로 나타내면?',
      r'순환소수 0.\dot{427}에서 소수점 아래 20번째 자리의 숫자는?': '순환소수 영 점 사이칠사이칠에서 소수점 아래 스무 번째 자리의 숫자는?',
      '순환소수 0.272727…의 순환마디는?': '순환소수 0.272727의 순환마디는?',
      '2.1454545…를 순환마디에 점을 찍어 바르게 나타낸 것은?': '2.1454545를 순환마디에 점을 찍어 바르게 나타낸 것은?',
      '{a/60}를 소수로 나타내면 유한소수예요. a에 알맞은 가장 작은 자연수는?': '60분의 에이를 소수로 나타내면 유한소수예요. 에이에 알맞은 가장 작은 자연수는?',
      '{3/25} = {□/100}에서 □에 알맞은 수는?': '25분의 3은 100분의 네모에서 네모에 알맞은 수는?',
      '100x − 10x': '100엑스 빼기 10엑스',
      r'0.\dot{4} + 0.\dot{2} = ? (기약분수)': '영 점 사사사 더하기 영 점 이이이는 얼마일까요? 기약분수로 답해요',
      '기약분수 {p/q}를 소수로 나타내면 0.1\\dot{6}이에요. q의 값은?': '기약분수 큐분의 피를 소수로 나타내면 영 점 일육육육이에요. 큐의 값은?',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(elemSpeechText(e.key), e.value));
    }
    test('기존 읽기(말줄임 · 나머지)는 그대로', () {
      expect(elemSpeechText('□ ÷ 9 = 18 … 2'), '네모 나누기 9는 18, 나머지 2');
      expect(elemSpeechText('{1/3} = 0.333…'), '3분의 1은 0.333');
    });
  });

  testWidgets('순환소수 점 표기: 마디 양 끝 숫자 위에 점', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            elemMathText(r'0.3\dot{45} = {19/55}'),
            elemMathText(r'1.\dot{6}'),
            elemMathText(r'0.\dot{123}'),
          ],
        ),
      ),
    ));
    expect(find.byType(ElemRepeatingBlock), findsNWidgets(3));
    expect(find.byKey(const ValueKey('elem-rep-45')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-19-55')), findsOneWidget);
    // 두 자리 이상은 점 두 개, 한 자리는 점 하나.
    expect(find.descendant(of: find.byKey(const ValueKey('elem-rep-45')), matching: find.byKey(const ValueKey('elem-rep-dot-0'))), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-rep-45')), matching: find.byKey(const ValueKey('elem-rep-dot-1'))), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-rep-6')), matching: find.byKey(const ValueKey('elem-rep-dot-0'))), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-rep-123')), matching: find.byKey(const ValueKey('elem-rep-dot-1'))), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-rep-123')), matching: find.byKey(const ValueKey('elem-rep-dot-2'))), findsOneWidget);
    expect(elemHasMath(r'0.\dot{3}'), isTrue);
    expect(elemSpokenMath(r'0.3\dot{45}'), '영 점 삼사오사오');
    expect(tester.takeException(), isNull);
  });

  testWidgets('중등 수학학습소 입구: 중1·중2·중3이 열린다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabEntryScreen(enableSound: false)));
    await tester.pumpAndSettle();
    final m3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-3')));
    expect(m3.onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('mid-lab-grade-2')));
    await tester.pumpAndSettle();
    expect(find.textContaining('중2 수학'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
