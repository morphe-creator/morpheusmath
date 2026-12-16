/// 중2 1학기 — 유리수와 순환소수 (「중등 수학학습소」 중2 과정, grade 8).
///
/// 개념 화면은 개념 원고(docs/elementary_concepts/m2-rational.md)에서 읽고,
/// 연습 단계만 여기서 만든다. 진행 기록은 `elem_course_v1` 에 `중2-…` ID로 쌓이므로
/// 초등·중1 키와 겹치지 않고, 기존 중등 연산학습소의 M-* 레벨 기록과도 따로 간다.
/// 순환소수는 화면 글에 `0.3\dot{45}`(순환마디 양 끝 숫자 위에 점)로 쓰고,
/// `elem_math_text.dart` 가 점을 찍어 그리며 `elem_speech.dart` 가 「영 점 삼사오사오」로 읽는다.
/// 성취기준: 교육부 고시 제2022-33호 [별책 8] [9수01-06].
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// 받침에 따라 조사를 고른다.
String _j(bool batchim, String withB, String noB) => batchim ? withB : noB;

/// 분수 그대로(약분하지 않은) 화면 표기 {n/d}.
String _raw(int n, int d) => '{$n/$d}';

/// 분수 뒤 조사: 「d분의 n」으로 읽으니 분자의 끝소리로 정한다.
String _frJ(int n, String withB, String noB) => _j(hasBatchim('$n'), withB, noB);

/// 소인수분해 표기 `2^3 × 5` (화면에서 위첨자로 그려진다).
String _fac(int n) {
  final parts = <String>[];
  var m = n;
  for (var p = 2; p * p <= m; p++) {
    var e = 0;
    while (m % p == 0) {
      m ~/= p;
      e++;
    }
    if (e > 0) parts.add(e == 1 ? '$p' : '$p^$e');
  }
  if (m > 1) parts.add('$m');
  return parts.join(' × ');
}

/// 2와 5를 모두 나누어 없앤 나머지. 1이면 그 분모는 유한소수가 된다.
int _strip25(int d) {
  var m = d;
  while (m % 2 == 0) {
    m ~/= 2;
  }
  while (m % 5 == 0) {
    m ~/= 5;
  }
  return m;
}

/// 기약분수 n/d 가 유한소수인지.
bool _finiteFr(int n, int d) => _strip25(midSimp(n, d).$2) == 1;

/// 유한소수가 되는 기약분수 n/d 의 소수 표기(정확한 계산, 끝의 0 없음).
String _finite(int n, int d) {
  final (a, b) = midSimp(n, d);
  var k = 0, p = 1;
  while (p % b != 0) {
    p *= 10;
    k++;
  }
  final big = a * (p ~/ b);
  if (k == 0) return '$big';
  final s = big.toString().padLeft(k + 1, '0');
  return '${s.substring(0, s.length - k)}.${s.substring(s.length - k)}';
}

/// 1부터 셋째까지의 순서 말.
String _nth(int k) => const ['첫째', '둘째', '셋째', '넷째'][k - 1];

// ───────────────────────── 순환소수 도구 ─────────────────────────

/// 순환소수 하나: 정수 부분 · 순환하지 않는 소수 부분 · 순환마디.
class _Rep {
  const _Rep(this.whole, this.head, this.block);

  final int whole;
  final String head;
  final String block;

  /// 화면 표기 `0.3\dot{45}`.
  String get dotted => '$whole.$head\\dot{$block}';

  /// 펼친 표기 `0.3454545…` (마디를 두 번 이상, 소수점 아래 6자리 이상).
  String get expanded {
    final b = StringBuffer(head);
    var reps = 0;
    while (reps < 2 || b.length < 6) {
      b.write(block);
      reps++;
    }
    return '$whole.$b…';
  }

  /// 소수점 아래 [k]번째 자리 숫자(1부터).
  int digitAt(int k) =>
      int.parse(k <= head.length ? head[k - 1] : block[(k - head.length - 1) % block.length]);

  /// 분수 값(약분 전): (전체 − 순환하지 않는 부분) / (9…90…).
  (int, int) get raw {
    final all = int.parse('$whole$head$block');
    final front = int.parse('$whole$head');
    return (all - front, (midPow(10, block.length) - 1) * midPow(10, head.length));
  }

  /// 기약분수 값.
  (int, int) get value => midSimp(raw.$1, raw.$2);

  /// 소수 부분을 없애는 식: `100x − 10x`, `10x − x`.
  String get subtract => _subtract(head.length, block.length);

  /// 끝 숫자(읽는 소리의 마지막 글자)에 받침이 있는지.
  bool get batchim => hasBatchim(block[block.length - 1]);

  /// 「…로/으로」: 끝 숫자가 영·삼·육이면 「으로」.
  String get ro => const {'0', '3', '6'}.contains(block[block.length - 1]) ? '으로' : '로';
}

String _subtract(int headLen, int blockLen) {
  final hi = midPow(10, headLen + blockLen);
  final lo = midPow(10, headLen);
  return '${hi}x − ${lo == 1 ? '' : lo}x';
}

/// 순환마디가 가장 짧고, 마디가 가장 앞에서 시작하는 표기인지.
bool _canonical(String head, String block) {
  if (RegExp(r'^0+$').hasMatch(block) || RegExp(r'^9+$').hasMatch(block)) return false;
  for (var p = 1; p < block.length; p++) {
    if (block.length % p == 0 && block.substring(0, p) * (block.length ~/ p) == block) return false;
  }
  // 앞부분 끝 숫자가 마디 끝 숫자와 같으면 마디를 한 칸 앞에서 시작해야 한다(0.1\dot{21} → 0.\dot{12}).
  if (head.isNotEmpty && head[head.length - 1] == block[block.length - 1]) return false;
  return true;
}

String _digits(Random r, int n) => [for (var k = 0; k < n; k++) r.nextInt(10)].join();

_Rep _rndRep(Random r, {int maxWhole = 0, int minHead = 0, int maxHead = 1, int minBlock = 1, int maxBlock = 2, bool lead0 = true}) {
  while (true) {
    final head = _digits(r, rnd(r, minHead, maxHead));
    final block = _digits(r, rnd(r, minBlock, maxBlock));
    if (!_canonical(head, block)) continue;
    if (!lead0 && block.startsWith('0')) continue;
    return _Rep(rnd(r, 0, maxWhole), head, block);
  }
}

/// n/d 를 나누어 순환소수로. 유한소수면 null.
_Rep? _expand(int n, int d) {
  final whole = n ~/ d;
  var rem = n % d;
  final seen = <int, int>{};
  final ds = StringBuffer();
  while (rem != 0 && !seen.containsKey(rem)) {
    seen[rem] = ds.length;
    rem *= 10;
    ds.write(rem ~/ d);
    rem %= d;
  }
  if (rem == 0) return null;
  final s = ds.toString();
  final st = seen[rem]!;
  return _Rep(whole, s.substring(0, st), s.substring(st));
}

/// 순환소수가 되는 진분수 n/d (마디 [maxBlock] 자리 이하, 앞부분 [maxHead] 자리 이하).
(int, int, _Rep) _repFraction(Random r, List<int> dens, {int minBlock = 1, int maxBlock = 3, int maxHead = 2}) {
  while (true) {
    final d = _pick(r, dens);
    final n = rnd(r, 1, d - 1);
    if (gcdInt(n, d) != 1) continue;
    final e = _expand(n, d);
    if (e == null || e.block.length < minBlock || e.block.length > maxBlock || e.head.length > maxHead) continue;
    return (n, d, e);
  }
}

const _repDens = [3, 6, 9, 11, 12, 15, 18, 22, 27, 30, 33, 36, 37, 44, 45, 55, 60, 66, 74, 90, 111];
const _longDens = [3, 7, 9, 11, 13, 27, 33, 37, 41, 101];

/// 순환소수 점 표기 보기: 정답과 값이 다른 표기만 오답으로 쓴다.
List<String> _dotWrongs(_Rep e) {
  final v = e.value;
  final out = <String>[];
  void add(_Rep x) {
    if (x.value != v && !out.contains(x.dotted) && x.dotted != e.dotted) out.add(x.dotted);
  }

  if (e.head.isNotEmpty) add(_Rep(e.whole, '', e.head + e.block));
  if (e.block.length >= 2) {
    add(_Rep(e.whole, e.head + e.block.substring(0, e.block.length - 1), e.block[e.block.length - 1]));
    add(_Rep(e.whole, e.head + e.block[0], e.block.substring(1)));
  }
  final rev = e.block.split('').reversed.join();
  if (rev != e.block && _canonical(e.head, rev)) add(_Rep(e.whole, e.head, rev));
  out.add('${e.whole}.${e.head}${e.block}'); // 점을 빼먹음
  add(_Rep(e.whole + 1, e.head, e.block)); // 정수 부분을 하나 더함
  if (e.whole > 0) add(_Rep(e.whole - 1, e.head, e.block));
  if (e.head.isNotEmpty && e.head != e.block) add(_Rep(e.whole, e.block, e.head)); // 순환마디를 바꿈
  if (e.block.length == 1) add(_Rep(e.whole, e.head, '${e.block}${e.block}'));
  return out;
}

ElemProblem _dotChoice(Random r, String prompt, _Rep e, String explanation) {
  final wrongs = _dotWrongs(e)..shuffle(r);
  return midChoiceQ(r, prompt, e.dotted, wrongs, explanation);
}

/// 순환소수를 분수로 고치는 문항(답은 기약분수).
ElemProblem _toFraction(_Rep e) {
  final (n, d) = e.raw;
  final (a, b) = e.value;
  final reduced = a != n ? ' = ${midFr(a, b)}' : '';
  return frQ('${e.dotted}${_j(e.batchim, '을', '를')} 기약분수로 나타내면?', a, b,
      'x = ${e.expanded}${e.ro} 놓고 ${e.subtract}를 계산하면 끝없는 부분이 사라져요. ${d}x = $n, x = ${_raw(n, d)}$reduced');
}

/// k번째 자리 숫자 풀이.
String _digitWhy(_Rep e, int k) {
  final p = e.block.length, l = e.head.length;
  final q = (k - l) ~/ p, rem = (k - l) % p;
  final pos = rem == 0 ? p : rem;
  final lead = l == 0 ? '' : '소수점 아래 $l자리는 되풀이되지 않으니 $k − $l = ${k - l}. ';
  return '$lead마디 ${e.block}의 숫자는 $p개, ${k - l} ÷ $p = $q … $rem → 마디의 $pos번째 숫자 ${e.digitAt(k)}';
}

// ───────────────────────── 1. 유한소수와 무한소수 ─────────────────────────

const _finDens = [4, 5, 8, 16, 20, 25, 40, 50];

/// 기약분수의 분모에 3·7·11 같은 소인수가 남는 분수.
(int, int) _infiniteFr(Random r) {
  while (true) {
    final d = _pick<int>(r, const [1, 2, 4, 5, 8, 10]) * _pick<int>(r, const [3, 7, 9, 11]);
    final n = rnd(r, 1, d - 1);
    if (gcdInt(n, d) == 1 && d > 3) return (n, d);
  }
}

String _whyFinite(int n, int d) {
  final (a, b) = midSimp(n, d);
  final reduce = (a != n) ? '${_raw(n, d)} = ${midFr(a, b)}, ' : '';
  final s = _strip25(b);
  return s == 1
      ? '$reduce기약분수의 분모 $b = ${_fac(b)}에는 2와 5뿐이라 유한소수예요. ${midFr(a, b)} = ${_finite(a, b)}'
      : '$reduce기약분수의 분모 $b = ${_fac(b)}에 2와 5가 아닌 소인수가 있어 무한소수예요.';
}

final ElemTree _m2Rat1 = manuscriptTree(
  id: '중2-순환-01',
  title: '유한소수와 무한소수',
  codes: const ['9수01-06'],
  summary: '기약분수의 분모를 소인수분해했을 때 2와 5뿐이면 유한소수, 다른 소인수가 있으면 무한소수예요.',
  stages: [
    stage('중2-순환-01', 'compute', _c, '분수를 소수로 · 유한소수 판별', 12, 'M2-RAT-01-C', (r, i) {
      switch (i % 3) {
        case 0:
          // 분수 → 유한소수
          while (true) {
            final d = _pick(r, _finDens);
            final n = rnd(r, 1, d - 1);
            if (gcdInt(n, d) != 1) continue;
            var p = 1;
            while (p % d != 0) {
              p *= 10;
            }
            return strQ('${midFr(n, d)}${_frJ(n, '을', '를')} 소수로 나타내면?', _finite(n, d),
                '분모를 10의 거듭제곱으로 바꿔요. ${midFr(n, d)} = ${_raw(n * (p ~/ d), p)} = ${_finite(n, d)}');
          }
        case 1:
          // {n/d} = {□/100}
          while (true) {
            final p = r.nextBool() ? 100 : 1000;
            final d = _pick(r, p == 100 ? const [4, 20, 25, 50] : const [8, 40, 125, 200, 250]);
            final n = rnd(r, 1, d - 1);
            if (gcdInt(n, d) != 1) continue;
            final k = p ~/ d;
            return numQ('${midFr(n, d)} = {□/$p}에서 □에 알맞은 수는?', n * k,
                '분모 $d에 ${eulReul(k)} 곱하면 $p이니 분자에도 곱해요. $n × $k = ${n * k}, ${_raw(n * k, p)} = ${_finite(n, d)}');
          }
        default:
          // 유한소수 / 무한소수 판정 (약분해야 보이는 경우 포함)
          final finite = r.nextBool();
          final int n, d;
          if (finite) {
            final b = _pick(r, _finDens);
            var a = rnd(r, 1, b - 1);
            while (gcdInt(a, b) != 1) {
              a = rnd(r, 1, b - 1);
            }
            final k = _pick<int>(r, const [1, 3, 3, 7]);
            n = a * k;
            d = b * k;
          } else {
            final (a, b) = _infiniteFr(r);
            final k = _pick<int>(r, const [1, 1, 2, 5]);
            n = a * k;
            d = b * k;
          }
          return choiceQ(r, '${_raw(n, d)}${_frJ(n, '을', '를')} 소수로 나타내면 유한소수와 무한소수 중 어느 것일까요?',
              finite ? '유한소수' : '무한소수', [finite ? '무한소수' : '유한소수'], _whyFinite(n, d), count: 2);
      }
    }),
    stage('중2-순환-01', 'compute2', _c, '유한소수가 되는 조건', 14, 'M2-RAT-01-C2', (r, i) {
      switch (i % 3) {
        case 0:
          // 셋 중 유한소수로 나타낼 수 있는 것 (약분하면 유한소수가 되는 함정 포함)
          final b = _pick<int>(r, const [4, 5, 8, 20, 25, 40]);
          var a = rnd(r, 1, b - 1);
          while (gcdInt(a, b) != 1) {
            a = rnd(r, 1, b - 1);
          }
          final k = _pick<int>(r, const [1, 3, 7]);
          final right = _raw(a * k, b * k);
          final wrongs = <String>[];
          final notes = <String>[];
          while (wrongs.length < 2) {
            final (n, d) = _infiniteFr(r);
            final s = _raw(n, d);
            if (s == right || wrongs.contains(s)) continue;
            wrongs.add(s);
            notes.add('$s의 분모 $d = ${_fac(d)}');
          }
          return midChoiceQ(r, '다음 중 유한소수로 나타낼 수 있는 것은?', right, wrongs,
              '${_whyFinite(a * k, b * k)} ${notes.join(', ')}에는 2와 5가 아닌 소인수가 있어요.');
        case 1:
          // {a/den} 이 유한소수가 되는 가장 작은 a
          final q = _pick<int>(r, const [3, 7, 9, 11, 13, 21]);
          final den = q * _pick<int>(r, const [2, 4, 5, 8, 10, 20, 40]);
          return numQ('{a/$den}를 소수로 나타내면 유한소수예요. a에 알맞은 가장 작은 자연수는?', q,
              '$den = ${_fac(den)}. 분모에서 2와 5가 아닌 ${_fac(q)}을 약분해 없애야 하니 a는 $q의 배수예요. 가장 작은 수는 $q');
        default:
          // 유한소수가 되게 하는 두 자리 자연수의 개수
          final q = _pick<int>(r, const [3, 7, 9, 11, 13, 21]);
          final den = q * _pick<int>(r, const [2, 4, 5, 8, 10, 20, 40]);
          final cnt = 99 ~/ q - 9 ~/ q;
          return numQ('{a/$den}를 소수로 나타내면 유한소수예요. a가 될 수 있는 두 자리 자연수는 모두 몇 개일까요?', cnt,
              '$den = ${_fac(den)}이라서 a는 $q의 배수여야 해요. 10부터 99까지 $q의 배수는 ${99 ~/ q} − ${9 ~/ q} = $cnt개');
      }
    }),
  ],
);

// ───────────────────────── 2. 순환소수와 순환마디 ─────────────────────────

final ElemTree _m2Rat2 = manuscriptTree(
  id: '중2-순환-02',
  title: '순환소수와 순환마디',
  codes: const ['9수01-06'],
  summary: '같은 숫자 배열이 끝없이 되풀이되는 소수가 순환소수, 되풀이되는 배열이 순환마디예요. 마디의 양 끝 숫자 위에 점을 찍어 나타내요.',
  stages: [
    stage('중2-순환-02', 'compute', _c, '순환마디 · 점 표기', 12, 'M2-RAT-02-C', (r, i) {
      switch (i % 3) {
        case 0:
          // 펼친 표기에서 순환마디 찾기
          final e = _rndRep(r, maxWhole: 2, maxHead: 2, maxBlock: 3, lead0: false);
          final from = e.head.isEmpty ? '첫째' : _nth(e.head.length + 1);
          return numQ('순환소수 ${e.expanded}의 순환마디는?', int.parse(e.block),
              '소수점 아래 $from 자리부터 ${e.block}${_j(e.batchim, '이', '가')} 되풀이돼요. 점으로 나타내면 ${e.dotted}');
        case 1:
          // 펼친 표기 → 점 표기 고르기
          _Rep e;
          do {
            e = _rndRep(r, maxWhole: 3, maxHead: 2, maxBlock: 3);
          } while (e.head.isEmpty && e.block.length == 1);
          return _dotChoice(r, '${e.expanded}${_j(e.batchim, '을', '를')} 순환마디에 점을 찍어 바르게 나타낸 것은?', e,
              '되풀이되는 ${e.block}의 양 끝 숫자 위에만 점을 찍어요. ${e.expanded} = ${e.dotted}');
        default:
          // 분수 → 순환소수 고르기
          final (n, d, e) = _repFraction(r, _repDens);
          return _dotChoice(r, '${midFr(n, d)}${_frJ(n, '을', '를')} 순환소수로 나타낸 것은?', e,
              '$n ÷ $d = ${e.expanded}라서 ${e.dotted}');
      }
    }),
    stage('중2-순환-02', 'compute2', _c, '먼 자리의 숫자 · 마디의 길이', 14, 'M2-RAT-02-C2', (r, i) {
      switch (i % 3) {
        case 0:
          // 점 표기에서 k번째 자리 숫자
          final e = _rndRep(r, maxWhole: 1, maxHead: 2, minBlock: 2, maxBlock: 3);
          final k = rnd(r, 10, 40);
          return numQ('순환소수 ${e.dotted}에서 소수점 아래 $k번째 자리의 숫자는?', e.digitAt(k), _digitWhy(e, k));
        case 1:
          // 분수의 순환마디 숫자 개수
          final (n, d, e) = _repFraction(r, _longDens, maxBlock: 6, maxHead: 1);
          return numQ('${midFr(n, d)}${_frJ(n, '을', '를')} 소수로 나타낼 때 순환마디를 이루는 숫자는 몇 개일까요?', e.block.length,
              '$n ÷ $d = ${e.expanded}라서 순환마디는 ${e.block}, 숫자 ${e.block.length}개예요.');
        default:
          // 분수 → k번째 자리 숫자
          final (n, d, e) = _repFraction(r, _longDens, minBlock: 2, maxBlock: 6, maxHead: 1);
          final k = rnd(r, 10, 50);
          return numQ('${midFr(n, d)}${_frJ(n, '을', '를')} 소수로 나타낼 때, 소수점 아래 $k번째 자리의 숫자는?', e.digitAt(k),
              '${midFr(n, d)} = ${e.dotted}. ${_digitWhy(e, k)}');
      }
    }),
  ],
);

// ───────────────────────── 3. 순환소수를 분수로 ─────────────────────────

final ElemTree _m2Rat3 = manuscriptTree(
  id: '중2-순환-03',
  title: '순환소수를 분수로',
  codes: const ['9수01-06'],
  summary: 'x로 놓고 10, 100, 1000을 곱해 소수 부분이 같은 두 식을 만들어 빼면 분수가 돼요. 그래서 순환소수는 유리수예요.',
  legacy: const ['M-ADD-12'],
  stages: [
    stage('중2-순환-03', 'compute', _c, '순환소수를 분수로 · 기본', 14, 'M2-RAT-03-C', (r, i) {
      switch (i % 3) {
        case 0:
          // 0.\dot{a}, 2.\dot{a}
          final a = rnd(r, 1, 8);
          return _toFraction(_Rep(_pick<int>(r, const [0, 0, 1, 2, 3]), '', '$a'));
        case 1:
          // 0.\dot{ab}
          return _toFraction(_rndRep(r, maxHead: 0, minBlock: 2, maxBlock: 2));
        default:
          // 소수 부분을 없애는 식 고르기
          final e = _rndRep(r, maxWhole: 1, maxHead: 2, maxBlock: 3);
          final right = e.subtract;
          final near = <String>[];
          final far = <String>[];
          for (var h = 0; h <= 2; h++) {
            for (var b = 1; b <= 3; b++) {
              final s = _subtract(h, b);
              if (s == right) continue;
              ((h - e.head.length).abs() + (b - e.block.length).abs() <= 1 ? near : far).add(s);
            }
          }
          near.shuffle(r);
          far.shuffle(r);
          return midChoiceQ(r, '순환소수 ${e.dotted}${_j(e.batchim, '을', '를')} x로 놓고 분수로 고칠 때, 소수 부분이 없어지는 식은?',
              right, [...near, ...far],
              '${e.head.isEmpty ? '소수점 바로 뒤부터' : '순환하지 않는 숫자 ${e.head.length}개 뒤에'} 마디 ${e.block.length}자리가 되풀이돼요. $right를 계산하면 소수 부분이 같아져 사라져요.');
      }
    }),
    stage('중2-순환-03', 'compute2', _c, '순환소수를 분수로 · 변형', 16, 'M2-RAT-03-C2', (r, i) {
      switch (i % 3) {
        case 0:
          // 0.a\dot{b}
          return _toFraction(_rndRep(r, minHead: 1, maxHead: 1, maxBlock: 1));
        case 1:
          // 0.\dot{abc}, 0.a\dot{bc}
          return r.nextBool()
              ? _toFraction(_rndRep(r, maxHead: 0, minBlock: 3, maxBlock: 3))
              : _toFraction(_rndRep(r, minHead: 1, maxHead: 1, minBlock: 2, maxBlock: 2));
        default:
          // 정수 부분이 있는 순환소수
          final e = _rndRep(r, maxWhole: 3, minHead: r.nextBool() ? 1 : 0, maxHead: 1, maxBlock: 2);
          return _toFraction(e.whole == 0 ? _Rep(1, e.head, e.block) : e);
      }
    }),
  ],
);

// ───────────────────────── 응용·심화 ─────────────────────────

final ElemTree _m2RatApplied = appliedTree(
  id: '중2-순환-응용',
  title: '유리수와 순환소수 응용·심화',
  codes: const ['9수01-06'],
  summary: '순환소수를 분수로 고쳐 계산하고, 유한소수가 되는 조건을 두 가지 함께 따져요.',
  legacy: const ['M-ADD-12'],
  remember: '기약분수의 분모가 2와 5뿐이면 유한소수, 아니면 순환소수',
  core: '순환소수 = 분수로 나타낼 수 있는 수 = 유리수',
  typePrefix: 'M2-RATX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '순환소수의 계산', '두 조건 함께 따지기', '시간 단축 도전'],
  blank: (r, i) {
    // 0.\dot{ab} = {□/d} (약분되는 것만)
    while (true) {
      final e = i.isEven
          ? _rndRep(r, maxHead: 0, minBlock: 2, maxBlock: 2)
          : _rndRep(r, minHead: 1, maxHead: 1, maxBlock: 1);
      final (n, d) = e.raw;
      final (a, b) = e.value;
      if (a == n) continue;
      return numQ('${e.dotted} = {□/$b}에서 □에 알맞은 수는?', a,
          '${e.dotted} = ${_raw(n, d)} = ${midFr(a, b)}');
    }
  },
  reverse: (r, i) {
    // 순환소수가 되는 기약분수의 분모 찾기
    final e = i.isEven
        ? _rndRep(r, maxHead: 0, minBlock: 1, maxBlock: 2)
        : _rndRep(r, minHead: 1, maxHead: 1, maxBlock: 1);
    final (n, d) = e.raw;
    final (a, b) = e.value;
    final reduced = a != n ? ' = ${midFr(a, b)}' : '';
    return numQ('기약분수 {p/q}를 소수로 나타내면 ${e.dotted}${_j(e.batchim, '이에요', '예요')}. q의 값은?', b,
        '${e.dotted} = ${_raw(n, d)}$reduced${_frJ(a, '이라서', '라서')} q = $b');
  },
  mix: (r, i) {
    if (i.isEven) {
      // 0.\dot{a} + 0.\dot{b}
      final a = rnd(r, 1, 8);
      var b = rnd(r, 1, 8);
      while (a + b == 9) {
        b = rnd(r, 1, 8);
      }
      final (x, y) = midSimp(a + b, 9);
      return frQ('0.\\dot{$a} + 0.\\dot{$b} = ? (기약분수)', x, y,
          '0.\\dot{$a} = {$a/9}, 0.\\dot{$b} = {$b/9}. 더하면 {${a + b}/9}${a + b == x && y == 9 ? '' : ' = ${midFr(x, y)}'}');
    }
    // 0.\dot{bc} − 0.\dot{a} (양수)
    while (true) {
      final e = _rndRep(r, maxHead: 0, minBlock: 2, maxBlock: 2);
      final bc = int.parse(e.block);
      final a = rnd(r, 1, 8);
      if (bc - 11 * a <= 0) continue;
      final (x, y) = midSimp(bc - 11 * a, 99);
      return frQ('${e.dotted} − 0.\\dot{$a} = ? (기약분수)', x, y,
          '${e.dotted} = {$bc/99}, 0.\\dot{$a} = {$a/9} = {${11 * a}/99}. 빼면 {${bc - 11 * a}/99}${bc - 11 * a == x && y == 99 ? '' : ' = ${midFr(x, y)}'}');
    }
  },
  twoStep: (r, i) {
    // {a/den} 이 유한소수이고 기약분수로 {1/b} 가 될 때 (a는 가장 작은 두 자리 수)
    while (true) {
      final q = _pick<int>(r, const [3, 7, 9, 11, 13, 21]);
      final m = _pick<int>(r, const [4, 5, 8, 10, 16, 20, 25, 40, 50]);
      final den = q * m;
      int? best;
      for (var t = 1; t < m; t++) {
        if (m % t == 0 && q * t >= 10 && q * t <= 99) {
          best = q * t;
          break;
        }
      }
      if (best == null) continue;
      final b = den ~/ best;
      return numQ('{a/$den}를 소수로 나타내면 유한소수이고, 기약분수로 나타내면 {1/b}예요. a가 가장 작은 두 자리 자연수일 때, b의 값은?', b,
          '$den = ${_fac(den)}이라서 a는 $q의 배수이고, {1/b}가 되려면 a가 $den의 약수여야 해요. 둘 다 맞는 가장 작은 두 자리 수는 $best, {$best/$den} = {1/$b}');
    }
  },
  speed: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 1, 8);
      return _toFraction(_Rep(rnd(r, 0, 3), '', '$a'));
    }
    final (n, d) = _infiniteFr(r);
    final finite = r.nextBool();
    final (fn, fd) = finite ? (rnd(r, 1, 3) * 3, 3 * _pick<int>(r, const [4, 5, 8, 10, 20])) : (n, d);
    return choiceQ(r, '${_raw(fn, fd)}${_frJ(fn, '은', '는')} 유한소수일까요, 무한소수일까요?',
        _finiteFr(fn, fd) ? '유한소수' : '무한소수', [_finiteFr(fn, fd) ? '무한소수' : '유한소수'], _whyFinite(fn, fd), count: 2);
  },
  speedSeconds: 8,
);

final ElemUnit unitM2Rational = ElemUnit(
  id: 'm2-rational',
  grade: 8,
  term: 1,
  title: '유리수와 순환소수',
  achievementCodes: const ['9수01-06'],
  trees: [_m2Rat1, _m2Rat2, _m2Rat3],
  applied: _m2RatApplied,
);
