/// 중3 1학기 — 제곱근과 실수(제곱근의 뜻 · 성질, 무리수와 실수, 실수의 대소 관계) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-root.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수01-07] · [9수01-08] · [9수01-09]. 제곱근의 값은 계산기로 구한다는 교육과정 취지에 따라 제곱근표 문제는 두지 않는다.
/// 숫자판으로 치는 근호 답은 `√{a}` 꼴만, 그 밖의 근호 답은 고르기로 낸다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _c = ElemStageKind.compute;

final List<int> _sf60 = sqFreeUpTo(60);

/// 완전제곱수가 아닌 수(lo~hi).
int _nonSq(Random r, int lo, int hi) {
  while (true) {
    final a = rnd(r, lo, hi);
    if (!isSq(a)) return a;
  }
}

/// 서로소인 p < q.
(int, int) _properFrac(Random r, int qHi) {
  while (true) {
    final q = rnd(r, 2, qHi), p = rnd(r, 1, q - 1);
    if (gcdInt(p, q) == 1) return (p, q);
  }
}

/// 유리수 표기 하나(근호가 있어도 값은 유리수인 것 포함).
String _rational(Random r) {
  final n = rnd(r, 2, 12);
  final (p, q) = _properFrac(r, 9);
  return switch (r.nextInt(6)) {
    0 => '√{${n * n}}',
    1 => '−√{${n * n}}',
    2 => '√{{${p * p}/${q * q}}}',
    3 => '{$p/$q}',
    4 => '−$n',
    _ => '${n * 3}',
  };
}

/// 무리수 표기 하나.
String _irrational(Random r) {
  final a = _nonSq(r, 2, 50);
  return switch (r.nextInt(5)) {
    0 => '√{$a}',
    1 => '−√{$a}',
    2 => 'π',
    3 => '√{{$a/${pick3(r, const [4, 9, 16, 25])}}}',
    _ => '${rnd(r, 1, 9)} + √{$a}',
  };
}

/// 서로 다른 표기 k개.
List<String> _distinct(Random r, int k, String Function(Random) make, [Set<String> avoid = const {}]) {
  final out = <String>[];
  while (out.length < k) {
    final s = make(r);
    if (!out.contains(s) && !avoid.contains(s)) out.add(s);
  }
  return out;
}

/// 서로 다른 실수를 작은 수부터 또는 큰 수부터 배열하는 객관식 문항.
ElemProblem _realOrderQ(
  Random r,
  List<(String, double)> values, {
  required bool ascending,
  required String explanation,
}) {
  final sorted = [...values]..sort((a, b) => ascending ? a.$2.compareTo(b.$2) : b.$2.compareTo(a.$2));
  const separator = ' → ';
  final answer = sorted.map((e) => e.$1).join(separator);
  final wrongs = <String>{};
  while (wrongs.length < 3) {
    final candidate = [...values]..shuffle(r);
    final text = candidate.map((e) => e.$1).join(separator);
    if (text != answer) wrongs.add(text);
  }
  final choices = [answer, ...wrongs]..shuffle(r);
  return ElemProblem(
    prompt: '다음 수를 ${ascending ? '작은' : '큰'} 수부터 차례대로 나열한 것은?\n${values.map((e) => e.$1).join(', ')}',
    answer: answer,
    choices: choices,
    explanation: explanation,
  );
}

/// 세 개 이상의 서로 다른 실수 중 n번째로 큰 수를 찾는 객관식 문항.
ElemProblem _realRankQ(
  Random r,
  List<(String, double)> values,
  int rank, {
  required String explanation,
}) {
  final sorted = [...values]..sort((a, b) => b.$2.compareTo(a.$2));
  final answer = sorted[rank - 1].$1;
  final choices = values.map((e) => e.$1).toList()..shuffle(r);
  return ElemProblem(
    prompt: '${values.map((e) => e.$1).join(', ')} 중에서 $rank번째로 큰 수는?',
    answer: answer,
    choices: choices,
    explanation: explanation,
  );
}

// ───────────────────────── 01 제곱근의 뜻 ─────────────────────────

final ElemTree _m3Root1 = manuscriptTree(
  id: '중3-제곱근-01',
  title: '제곱근의 뜻',
  codes: const ['9수01-07'],
  summary: '제곱해서 a가 되는 수를 a의 제곱근이라고 해요. 양수 a의 제곱근은 양수 √{a}와 음수 −√{a} 두 개이고, 0의 제곱근은 0 하나, 음수의 제곱근은 없어요.',
  legacy: const ['M-IRR-02'],
  stages: [
    stage('중3-제곱근-01', 'compute', _c, '제곱근 구하기', 16, 'M3-ROOT-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final n = rnd(r, 2, 15);
          return numQ('x^{2} = ${eul('${n * n}')} 만족하는 x 중에서 양수는?', n,
              '$n^{2} = ${n * n}이고 (−$n)^{2} = ${yo('${n * n}')}. 두 수 중 양수는 $n');
        case 1:
          final a = pick3(r, _sf60); // 근호 안을 간단히 하기 전이라 제곱인수가 없는 수만
          return strQ('$a의 양의 제곱근을 근호를 사용하여 나타내면?', '√{$a}',
              '제곱해서 ${ig('$a')} 되는 양수는 근호를 사용하여 √{$a}라고 써요');
        case 2:
          final a = pick3(r, _sf60); // 근호 안을 간단히 하기 전이라 제곱인수가 없는 수만
          return midChoiceQ(r, '$a의 두 제곱근을 모두 나타낸 것은?', '±√{$a}', ['√{$a}', '−√{$a}', '±${a * a}', '±$a'],
              '양수의 제곱근은 양수와 음수 두 개라서 ${gwa('√{$a}')} −√{$a}, 곧 ±√{$a}');
        default:
          final a = pick3(r, _sf60); // 근호 안을 간단히 하기 전이라 제곱인수가 없는 수만
          return midChoiceQ(r, '제곱하여 ${ig('$a')} 되는 수 중에서 음수는?', '−√{$a}', ['√{$a}', '±√{$a}', '−$a'],
              '제곱하여 ${ig('$a')} 되는 수는 ${gwa('√{$a}')} −√{$a}이고, 그중 음수는 −√{$a}');
      }
    }),
    stage('중3-제곱근-01', 'compute2', _c, '근호 없이 나타내기', 16, 'M3-ROOT-01-C2', (r, i) {
      final n = rnd(r, 2, 20);
      switch (i % 4) {
        case 0:
          return numQ('√{${n * n}}의 값은?', n, '$n^{2} = ${n * n}이므로 √{${n * n}} = $n');
        case 1:
          return numQ('−√{${n * n}}의 값은?', -n, '√{${n * n}} = $n이니까 −√{${n * n}} = −$n');
        case 2:
          final (p, q) = _properFrac(r, 12);
          return strQ('√{{${p * p}/${q * q}}}의 값은?', fr(p, q), '({$p/$q})^{2} = {${p * p}/${q * q}}이므로 √{{${p * p}/${q * q}}} = {$p/$q}');
        default:
          final sq = n * n;
          if (r.nextBool()) {
            return midChoiceQ(r, '$sq의 두 제곱근을 모두 나타낸 것은?', '±$n', ['$n', '−$n', '√{$n}', '±$sq'],
                '제곱하여 ${ig('$sq')} 되는 수는 ${gwa('$n')} −$n 두 개라서 ±$n');
          }
          return numQ('제곱근 $sq의 값은?', n, '제곱근 ${eun('$sq')} √{$sq}라서 양수 $n 하나예요');
      }
    }),
  ],
);

// ───────────────────────── 02 제곱근의 성질 ─────────────────────────

final ElemTree _m3Root2 = manuscriptTree(
  id: '중3-제곱근-02',
  title: '제곱근의 성질',
  codes: const ['9수01-07'],
  summary: 'a > 0일 때 (√{a})^{2} = a, (−√{a})^{2} = a, √{a^{2}} = a, √{(−a)^{2}} = a예요. 근호를 벗기면 언제나 0 이상이라서 a < 0이면 √{a^{2}} = −a예요.',
  legacy: const ['M-IRR-14'],
  stages: [
    stage('중3-제곱근-02', 'compute', _c, '제곱근의 성질로 계산하기', 16, 'M3-ROOT-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 2, 40);
          final neg = r.nextBool();
          final e = '(${neg ? '−' : ''}√{$a})^{2}';
          return numQ('$e의 값은?', a, '${eul(neg ? '−√{$a}' : '√{$a}')} 제곱하면 ${ig('$a')} 돼요. $e = $a');
        case 1:
          final a = rnd(r, 2, 15);
          final (e, v) = pick3(r, [
            ('√{$a^{2}}', a),
            ('√{(−$a)^{2}}', a),
            ('−√{$a^{2}}', -a),
            ('−√{(−$a)^{2}}', -a),
          ]);
          return numQ('$e의 값은?', v, '근호 안이 ${a * a}이고 √{${a * a}} = $a이니까 $e = ${sgn(v)}');
        case 2:
          final a = rnd(r, 2, 20), b = rnd(r, 2, 15);
          final (e, v, how) = pick3(r, [
            ('(√{$a})^{2} + √{(−$b)^{2}}', a + b, '$a + $b'),
            ('(−√{$a})^{2} − √{$b^{2}}', a - b, '$a − $b'),
            ('√{(−$b)^{2}} × (√{$a})^{2}', a * b, '$b × $a'),
            ('−√{$b^{2}} + (−√{$a})^{2}', a - b, '−$b + $a'),
          ]);
          return numQ('$e의 값은?', v, '$e = $how = ${sgn(v)}');
        default:
          final l = pick3(r, const ['a', 'b', 'x']);
          final pos = r.nextBool();
          final (e, outer) = pick3(r, [('√{$l^{2}}', 1), ('√{(−$l)^{2}}', 1), ('−√{$l^{2}}', -1), ('−√{(−$l)^{2}}', -1)]);
          // √{l^2} = |l| : l > 0 이면 l, l < 0 이면 −l.
          final v = outer * (pos ? 1 : -1);
          final ans = v > 0 ? l : '−$l';
          return midChoiceQ(r, '$l ${pos ? '>' : '<'} 0일 때, ${eul(e)} 간단히 하면?', ans, [v > 0 ? '−$l' : l, '$l^{2}', '0', '1'],
              '$l ${pos ? '> 0이면 √{$l^{2}} = $l' : '< 0이면 √{$l^{2}} = −$l'}이에요. 그래서 $e = $ans');
      }
    }),
    stage('중3-제곱근-02', 'compute2', _c, '부호를 살펴 근호 벗기기', 20, 'M3-ROOT-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final p = rnd(r, 1, 8), q = p + rnd(r, 2, 9);
          final e = '√{(x − $p)^{2}} + √{(x − $q)^{2}}';
          return numQ('$p < x < $q일 때, ${eul(e)} 간단히 하면?', q - p,
              'x − $p > 0, x − $q < 0이므로 (x − $p) − (x − $q) = ${q - p}');
        case 1:
          final p = rnd(r, 2, 12);
          final lower = r.nextBool();
          final ans = lower ? '−x + $p' : 'x − $p';
          return midChoiceQ(r, 'x ${lower ? '<' : '>'} $p일 때, ${eul('√{(x − $p)^{2}}')} 간단히 하면?', ans,
              [lower ? 'x − $p' : '−x + $p', 'x + $p', '−x − $p', 'x', '$p'],
              'x − $p${lower ? ' < 0이므로 −(x − $p) = −x + $p' : ' > 0이므로 그대로 x − $p'}');
        case 2:
          final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
          return numQ('x = −$a일 때, √{x^{2}} + √{(x − $b)^{2}}의 값은?', 2 * a + b,
              '√{(−$a)^{2}} = $a, √{(−${a + b})^{2}} = ${a + b}이므로 $a + ${a + b} = ${2 * a + b}');
        default:
          final a = rnd(r, 2, 12), b = rnd(r, 2, 12), c = rnd(r, 2, 20);
          final v = a + b - c;
          return numQ('√{(−$a)^{2}} + √{$b^{2}} − (−√{$c})^{2}의 값은?', v, '$a + $b − $c = ${sgn(v)}');
      }
    }),
  ],
);

// ───────────────────────── 03 무리수와 실수 ─────────────────────────

final ElemTree _m3Root3 = manuscriptTree(
  id: '중3-제곱근-03',
  title: '무리수와 실수',
  codes: const ['9수01-08'],
  summary: '순환하지 않는 무한소수를 무리수라고 해요. √{2}, π처럼 분수로 나타낼 수 없는 수예요. 유리수와 무리수를 통틀어 실수라고 해요. 근호가 있어도 √{4} = 2처럼 유리수인 수가 있어요.',
  legacy: const ['M-IRR-01'],
  stages: [
    stage('중3-제곱근-03', 'compute', _c, '유리수와 무리수 가리기', 18, 'M3-ROOT-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final ans = _irrational(r);
          final choices = <String>[
            ans,
            '0',
            '−3',
            '{1/2}',
            '√{{9/16}}',
          ]..shuffle(r);
          return ElemProblem(
            prompt: '다음 중 무리수는?',
            answer: ans,
            choices: choices,
            explanation: '${eun(ans)} 순환하지 않는 무한소수라서 무리수예요',
          );
        case 1:
          final ans = _rational(r);
          final choices = <String>[
            ans,
            '√{2}',
            '−√{3}',
            'π',
            '1 + √{5}',
          ]..shuffle(r);
          return ElemProblem(
            prompt: '다음 중 유리수는?',
            answer: ans,
            choices: choices,
            explanation: '${eun(ans)} 분수로 나타낼 수 있는 수라서 유리수예요',
          );
        case 2:
          final k = rnd(r, 1, 4);
          final irr = _distinct(r, k, _irrational);
          final rat = _distinct(r, 5 - k, _rational);
          final all = [...irr, ...rat]..shuffle(r);
          return numQ('다음 수 중에서 무리수는 모두 몇 개일까요?\n${all.join(',  ')}', k, '무리수를 세면 ${irr.join(', ')}, 모두 $k개예요');
        default:
          final a = r.nextInt(5) < 2 ? pow(rnd(r, 2, 9), 2).toInt() : _nonSq(r, 2, 80);
          final rat = isSq(a);
          return choiceQ(r, '${eun('√{$a}')} 유리수일까요, 무리수일까요?', rat ? '유리수' : '무리수', [rat ? '무리수' : '유리수'],
              rat ? '$a = ${isqrt(a)}^{2}이라 √{$a} = ${isqrt(a)}, 유리수예요' : '${eun('$a')} 어떤 자연수의 제곱도 아니라서 ${eun('√{$a}')} 무리수예요',
              count: 2);
      }
    }),
    stage('중3-제곱근-03', 'compute2', _c, '실수의 분류', 18, 'M3-ROOT-03-C2', (r, i) {
      String intForm(Random r) {
        final n = rnd(r, 2, 12);
        return switch (r.nextInt(4)) { 0 => '√{${n * n}}', 1 => '−√{${n * n}}', 2 => '{${n * 3}/3}', _ => '−$n' };
      }

      String nonInt(Random r) {
        final (p, q) = _properFrac(r, 9);
        return switch (r.nextInt(4)) { 0 => '{$p/$q}', 1 => '√{{${p * p}/${q * q}}}', 2 => '−{$p/$q}', _ => _irrational(r) };
      }

      switch (i % 4) {
        case 0:
          final (p, q) = _properFrac(r, 9);
          final ans = pick3(r, ['{$p/$q}', '√{{${p * p}/${q * q}}}', '−{$p/$q}']);
          final positiveInt = rnd(r, 2, 12);
          var negativeInt = rnd(r, 2, 12);
          while (negativeInt == positiveInt) {
            negativeInt = rnd(r, 2, 12);
          }
          final irrationalA = _nonSq(r, 2, 50);
          var irrationalB = _nonSq(r, 2, 50);
          while (irrationalB == irrationalA) {
            irrationalB = _nonSq(r, 2, 50);
          }
          final choices = <String>[
            ans,
            '√{${positiveInt * positiveInt}}',
            '−$negativeInt',
            '√{$irrationalA}',
            '−√{$irrationalB}',
          ]..shuffle(r);
          return ElemProblem(
            prompt: '다음 중 정수가 아닌 유리수는?',
            answer: ans,
            choices: choices,
            explanation: ans.startsWith('√')
                ? '$ans = {$p/$q}라서 정수가 아닌 유리수예요'
                : '${eun(ans)} 정수가 아닌 유리수예요',
          );
        case 1:
          final k = rnd(r, 1, 4);
          final ints = _distinct(r, k, intForm);
          final others = _distinct(r, 5 - k, nonInt);
          final all = [...ints, ...others]..shuffle(r);
          return numQ('다음 수 중에서 정수는 모두 몇 개일까요?\n${all.join(',  ')}', k, '정수를 세면 ${ints.join(', ')}, 모두 $k개예요');
        case 2:
          final n = rnd(r, 10, 80);
          final s = isqrt(n);
          return numQ('1부터 $n까지의 자연수 x 중에서 √{x}가 무리수가 되는 x는 모두 몇 개일까요?', n - s,
              '√{x}가 유리수인 것은 x가 1^{2}, 2^{2}, …, $s^{2}일 때 $s개뿐이에요. $n − $s = ${n - s}');
        default:
          final n = rnd(r, 10, 99);
          final s = isqrt(n);
          return numQ('1부터 $n까지의 자연수 x 중에서 √{x}가 자연수가 되는 x는 모두 몇 개일까요?', s,
              'x가 1^{2}, 2^{2}, …, $s^{2}일 때라서 $s개예요');
      }
    }),
  ],
);

// ───────────────────────── 04 실수의 대소 관계 ─────────────────────────

final ElemTree _m3Root4 = manuscriptTree(
  id: '중3-제곱근-04',
  title: '실수의 대소 관계',
  codes: const ['9수01-09'],
  summary: '모든 실수는 수직선 위의 한 점에 대응해요. 양수 a, b에서 a < b이면 √{a} < √{b}예요. 자연수와 비교할 때는 자연수를 근호로 바꾸거나, 두 수의 차의 부호를 봐요.',
  legacy: const ['M-IRR-08', 'M-IRR-09', 'M-IRR-10', 'M-IRR-11'],
  stages: [
    stage('중3-제곱근-04', 'compute', _c, '세 실수 이상의 대소', 16, 'M3-ROOT-04-C', (r, i) {
      switch (i % 4) {
        case 0:
          final radicands = <int>{};
          while (radicands.length < 3) {
            radicands.add(_nonSq(r, 2, 80));
          }
          final values = [for (final a in radicands) ('√{$a}', sqrt(a))];
          final ordered = [...radicands]..sort();
          return _realOrderQ(
            r,
            values,
            ascending: true,
            explanation: '양수의 제곱근은 근호 안의 수가 클수록 커요. ${ordered.map((a) => '√{$a}').join(' < ')}',
          );
        case 1:
          final n = rnd(r, 2, 9);
          final radicands = <int>{};
          while (radicands.length < 3) {
            final a = _nonSq(r, 2, 100);
            if (a != n * n) radicands.add(a);
          }
          final values = <(String, double)>[
            ('$n', n.toDouble()),
            for (final a in radicands) ('√{$a}', sqrt(a)),
          ];
          final keys = [n * n, ...radicands]..sort((a, b) => b.compareTo(a));
          return _realOrderQ(
            r,
            values,
            ascending: false,
            explanation: '$n = √{${n * n}}로 바꾸어 근호 안의 수를 비교하면 ${keys.join(' > ')} 순서예요',
          );
        case 2:
          final n = rnd(r, 2, 9);
          final radicands = <int>{};
          while (radicands.length < 3) {
            final a = _nonSq(r, 2, 100);
            if (a != n * n) radicands.add(a);
          }
          final values = <(String, double)>[
            ('−$n', -n.toDouble()),
            for (final a in radicands) ('−√{$a}', -sqrt(a)),
          ];
          final ordered = [...values]..sort((a, b) => b.$2.compareTo(a.$2));
          return _realRankQ(
            r,
            values,
            2,
            explanation: '음수는 절댓값이 작을수록 커요. 큰 수부터 나열하면 ${ordered.map((e) => e.$1).join(' > ')}이므로 2번째 수는 ${yo(ordered[1].$1)}',
          );
        default:
          final negInt = rnd(r, 2, 8), posInt = rnd(r, 2, 8);
          var negRad = _nonSq(r, 2, 80);
          while (negRad == negInt * negInt) {
            negRad = _nonSq(r, 2, 80);
          }
          final posRads = <int>{};
          while (posRads.length < 2) {
            final a = _nonSq(r, 2, 100);
            if (a != posInt * posInt) posRads.add(a);
          }
          final values = <(String, double)>[
            ('−√{$negRad}', -sqrt(negRad)),
            ('−$negInt', -negInt.toDouble()),
            ('$posInt', posInt.toDouble()),
            for (final a in posRads) ('√{$a}', sqrt(a)),
          ];
          final ordered = [...values]..sort((a, b) => b.$2.compareTo(a.$2));
          return _realRankQ(
            r,
            values,
            3,
            explanation: '양수는 음수보다 크고, 자연수는 제곱근으로 바꾸어 비교해요. 큰 수부터 나열하면 ${ordered.map((e) => e.$1).join(' > ')}이므로 3번째 수는 ${yo(ordered[2].$1)}',
          );
      }
    }),
    stage('중3-제곱근-04', 'compute2', _c, '자연수 사이의 무리수', 18, 'M3-ROOT-04-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final m = _nonSq(r, 2, 150);
          final n = isqrt(m);
          return numQ('√{$m}보다 작은 자연수 중에서 가장 큰 수는?', n, '$n^{2} = ${n * n} < $m < ${(n + 1) * (n + 1)} = ${n + 1}^{2}이므로 $n < √{$m} < ${n + 1}');
        case 1:
          while (true) {
            final a = rnd(r, 1, 60), b = a + rnd(r, 5, 80);
            final xs = [for (var x = 1; x * x < b; x++) if (x * x > a) x];
            if (xs.isEmpty) continue;
            return numQ('√{$a}보다 크고 √{$b}보다 작은 자연수 x는 모두 몇 개일까요?', xs.length,
                '제곱하면 $a < x^{2} < ${yo('$b')}. x = ${xs.join(', ')}, 모두 ${xs.length}개');
          }
        case 2:
          while (true) {
            final a = _nonSq(r, 2, 80), b = _nonSq(r, 2, 120), n = rnd(r, 2, 10);
            final values = <(String, double)>[
              ('1 + √{$a}', 1 + sqrt(a)),
              ('$n', n.toDouble()),
              ('√{$b}', sqrt(b)),
            ];
            final numeric = values.map((e) => e.$2).toList();
            if ((numeric[0] - numeric[1]).abs() < 0.05 ||
                (numeric[0] - numeric[2]).abs() < 0.05 ||
                (numeric[1] - numeric[2]).abs() < 0.05) {
              continue;
            }
            final ordered = [...values]..sort((x, y) => x.$2.compareTo(y.$2));
            return _realOrderQ(
              r,
              values,
              ascending: true,
              explanation: '각 수의 위치를 자연수의 제곱 사이에서 비교하면 ${ordered.map((e) => e.$1).join(' < ')} 순서예요',
            );
          }
        default:
          final m = _nonSq(r, 2, 120);
          final n = isqrt(m);
          final ans = 4 * m > (2 * n + 1) * (2 * n + 1) ? n + 1 : n;
          return numQ('√{$m}에 가장 가까운 자연수는?', ans,
              '$n < √{$m} < ${yo('${n + 1}')}. 두 자연수의 한가운데 수 $n.5를 제곱하면 ${elemDec((n + 0.5) * (n + 0.5), digits: 2)}이고, ${ig('$m')} 그보다 ${ans == n ? '작으니 $n' : '크니 ${n + 1}'}에 더 가까워요');
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m3RootApplied = appliedTree(
  id: '중3-제곱근-응용',
  title: '제곱근과 실수 응용·심화',
  codes: const ['9수01-07', '9수01-09'],
  summary: '근호 안의 수가 자연수의 제곱이 되게 하는 수를 찾고, 근호를 포함한 부등식을 만족하는 자연수를 세어요.',
  legacy: const ['M-IRR-12', 'M-IRR-13'],
  remember: '√{a^{2}} = a (a > 0) · 근호 안이 자연수의 제곱이면 근호를 벗길 수 있다 · 양수끼리는 제곱해서 비교한다',
  core: '근호 안의 수를 소인수분해해서 지수가 짝수가 되게 하는 수를 찾는다',
  typePrefix: 'M3-ROOTX',
  titles: const ['□ 안의 수', '자연수가 되게 하는 가장 작은 수', '근호 안이 제곱수가 되는 x', '조건을 만족하는 수 세기', '시간 단축 도전'],
  blank: (r, i) {
    final n = rnd(r, 2, 15);
    switch (i % 3) {
      case 0:
        return numQ('√{□} = $n일 때, □ 안에 알맞은 수는?', n * n, '$n^{2} = ${n * n}이므로 √{${n * n}} = $n');
      case 1:
        return numQ('−√{□} = −$n일 때, □ 안에 알맞은 수는?', n * n, '√{□} = $n이니까 □ = $n^{2} = ${n * n}');
      default:
        final (p, q) = _properFrac(r, 9);
        return strQ('√{□} = {$p/$q}일 때, □ 안에 알맞은 수는?', fr(p * p, q * q), '({$p/$q})^{2} = {${p * p}/${q * q}}');
    }
  },
  reverse: (r, i) {
    while (true) {
      final s = pick3(r, sqFreeUpTo(30)), t = rnd(r, 1, 5);
      final k = s * t * t;
      if (k < 8 || k > 200) continue;
      final f = t * t == 1 ? '$s' : '${t * t} × $s';
      if (i.isEven) {
        return numQ('√{${k}x}가 자연수가 되도록 하는 가장 작은 자연수 x는?', s,
            '${t == 1 ? '${eun('$k')} 제곱인 인수가 없으므로' : '$k = $f이므로'} x = ${ig('$s')} 되어야 근호 안이 ${k * s} = ${t * s}^{2}이 돼요. √{${k * s}} = ${t * s}');
      }
      if (t == 1) continue;
      return numQ('${ig('√{{$k/x}}')} 자연수가 되도록 하는 가장 작은 자연수 x는?', s,
          '$k = $f이므로 x = ${ig('$s')} 되면 {$k/$s} = ${t * t} = $t^{2}이 돼요. √{${t * t}} = $t');
    }
  },
  mix: (r, i) {
    final a = rnd(r, 10, 90);
    switch (i % 3) {
      case 0:
        final n = isqrt(a - 1);
        return numQ('${ig('√{$a − x}')} 자연수가 되도록 하는 자연수 x는 모두 몇 개일까요?', n,
            '$a − x가 1^{2}, 2^{2}, …, $n^{2} 중 하나가 되어야 해요(x는 자연수라 $a − x < $a). 모두 $n개');
      case 1:
        final s = isqrt(a) + 1;
        return numQ('${ig('√{x + $a}')} 자연수가 되도록 하는 가장 작은 자연수 x는?', s * s - a,
            'x + ${eun('$a')} $a보다 큰 제곱수 중 가장 작은 ${s * s} = $s^{2}이어야 해요. x = ${s * s} − $a = ${s * s - a}');
      default:
        final n = isqrt(a - 1);
        return numQ('${ig('√{$a − x}')} 가장 큰 자연수가 되도록 하는 자연수 x는?', a - n * n,
            '$a − x는 $a보다 작은 제곱수 중 가장 큰 ${n * n} = $n^{2}이어야 해요. x = $a − ${n * n} = ${a - n * n}');
    }
  },
  twoStep: (r, i) {
    while (true) {
      final s = pick3(r, sqFreeUpTo(15)), t = rnd(r, 1, 3);
      final k = s * t * t;
      final ns = [for (var n = 10; n <= 99; n++) if (isSq(k * n)) n];
      if (ns.length < 2) continue;
      if (i.isEven) {
        return numQ('√{${k}n}이 자연수가 되도록 하는 두 자리 자연수 n은 모두 몇 개일까요?', ns.length,
            '$k = ${t == 1 ? '$s' : '${t * t} × $s'}이므로 n = $s × (자연수의 제곱)이어야 해요. 두 자리 수는 ${ns.join(', ')}, 모두 ${ns.length}개');
      }
      final sum = ns.fold<int>(0, (a, b) => a + b);
      return numQ('√{${k}n}이 자연수가 되도록 하는 두 자리 자연수 n을 모두 더하면?', sum,
          'n = $s × (자연수의 제곱) 꼴인 두 자리 수를 모두 더하면 ${ns.join(' + ')} = $sum');
    }
  },
  speed: (r, i) {
    final n = rnd(r, 2, 20);
    if (i.isEven) return numQ('√{${n * n}}의 값은?', n, '$n^{2} = ${n * n}');
    return numQ('√{(−$n)^{2}}의 값은?', n, '√{${n * n}} = $n');
  },
);

final ElemUnit unitM3Root = ElemUnit(
  id: 'm3-root',
  grade: 9,
  term: 1,
  title: '제곱근과 실수',
  achievementCodes: const ['9수01-07', '9수01-08', '9수01-09'],
  trees: [_m3Root1, _m3Root2, _m3Root3, _m3Root4],
  applied: _m3RootApplied,
);
