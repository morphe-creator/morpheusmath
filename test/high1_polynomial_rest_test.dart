import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

/// 공통수학1 다항식 4차시(항등식과 나머지정리) · 5차시(인수분해) · 유형별 풀이 학습 원고 검사.
const _dir = 'docs/math/공통수학1_01_다항식_나머지';
const _files = {
  '4차시_항등식과나머지정리.txt': '고1-다항식-04',
  '5차시_인수분해.txt': '고1-다항식-05',
};
const _guide = '유형별_풀이학습_나머지정리_인수분해.guide.txt';

void main() {
  for (final e in _files.entries) {
    test('${e.key}: 본편과 마지막 정리를 읽는다', () {
      final src = File('$_dir/${e.key}').readAsStringSync();
      final split = splitConceptRecap(src);
      expect(split.recap, isNotNull);
      final recap = parseConceptRecap(split.recap!, firstLineNo: split.recapStartLine);
      expect(recap.issues, isEmpty, reason: recap.issues.join('\n'));
      expect(recap.recap!.items.length, inInclusiveRange(3, 5));
      final lessons = ElemConceptMarkdown.parseDocument(split.body);
      expect(lessons, hasLength(1));
      expect(lessons.single.unitId, 'h1-polynomial');
      expect(lessons.single.treeId, e.value);
      final prompts = lessons.single.plan!.steps
          .expand((s) => s.beats)
          .map((b) => b.prompt)
          .nonNulls
          .toList();
      expect(prompts.length, greaterThanOrEqualTo(10));
      final pos = <int, int>{};
      for (final p in prompts) {
        expect(p.choices.where(p.accepts), [p.answer], reason: p.answer);
        expect(p.reactions.keys.toSet(), p.choices.toSet(), reason: p.answer);
        expect(p.hint, isNotEmpty, reason: p.question);
        expect(p.reveal, isNotEmpty, reason: p.question);
        final k = p.choices.indexOf(p.answer);
        pos[k] = (pos[k] ?? 0) + 1;
      }
      for (final n in pos.values) {
        expect(n / prompts.length, lessThanOrEqualTo(0.6));
      }
      _checkTypography(src);
      _checkLiteralAnswers(split.body);
    });
  }

  test('$_guide: 유형마다 다른 풀이 · 안 되는 경우가 있다', () {
    final src = File('$_dir/$_guide').readAsStringSync();
    final guides = _readGuide(src);
    expect(guides.keys.toList(), [
      'IDT-1', 'REM-1', 'REM-2', 'REM-3',
      'IDT-2', 'IDT-3', 'REM-4', 'REM-5', 'REM-6', 'REM-7',
      'FAC-1', 'FAC-2', 'FAC-3', 'FAC-4', 'FAC-5',
    ]);
    for (final e in guides.entries) {
      final g = e.value;
      expect(g.tree, anyOf('고1-다항식-04', '고1-다항식-05'), reason: e.key);
      for (final need in ['무엇을 묻나', '중요한 값', '첫 걸음', '예제', '예제정리', '안 되는 경우', '넘기기']) {
        expect(g.fields[need] ?? '', isNotEmpty, reason: '${e.key} $need');
      }
      expect(g.alts, isNotEmpty, reason: e.key);
      for (final a in g.alts) {
        expect(a.contains('|'), isTrue, reason: '${e.key} 다른 풀이: $a');
      }
      expect(g.steps.length, greaterThanOrEqualTo(2), reason: e.key);
      for (final st in g.steps) {
        final choices = st['보기']!.split('|').map((x) => x.trim()).toList();
        expect(choices.length, inInclusiveRange(2, 4), reason: '${e.key} ${st['ask']}');
        expect(choices.toSet().length, choices.length, reason: '${e.key} ${st['ask']}');
        expect(choices, contains(st['정답']), reason: '${e.key} ${st['ask']}');
        for (final need in ['맞으면', '틀리면', '칠판']) {
          expect(st[need] ?? '', isNotEmpty, reason: '${e.key} ${st['ask']} $need');
        }
      }
    }
    _checkTypography(src);
  });

  test('원고의 계산이 맞다', () {
    num p(List<num> c, num x) => c.fold<num>(0, (s, a) => s * x + a);
    for (final x in [-3, -1, 0, 2, 5]) {
      // 4차시
      expect((x - 1) * (x - 1) + 5 * (x - 1) + 5, x * x + 3 * x + 1);
      expect((x - 1) * (x - 2) + 2 * (x - 1) + 4, x * x - x + 4);
      // 5차시
      final u = x * x + x;
      expect(u * u - 8 * u + 12, (x + 2) * (x - 1) * (x + 3) * (x - 2));
      expect(p([1, 0, 1, 0, 1], x), (x * x + x + 1) * (x * x - x + 1));
      expect(p([1, -2, -5, 6], x), (x - 1) * (x - 3) * (x + 2));
      expect(p([2, -3, -3, 2], x), (x + 1) * (2 * x - 1) * (x - 2));
      expect(p([1, 2, -1, -2], x), (x + 2) * (x + 1) * (x - 1));
      // 5차시 Step 3: a³ + b³ + c³ − 3abc
      for (final y in [-2, 1, 3]) {
        for (final z in [-1, 2]) {
          expect(x * x * x + y * y * y + z * z * z - 3 * x * y * z,
              (x + y + z) * (x * x + y * y + z * z - x * y - y * z - z * x));
        }
        expect(x * x * x + 8 * y * y * y + 1 - 6 * x * y,
            (x + 2 * y + 1) * (x * x + 4 * y * y + 1 - 2 * x * y - 2 * y - x));
      }
      // 풀이 학습
      expect(2 * (x + 1) * (x + 1) + (x + 1) - 4, 2 * x * x + 5 * x - 1);
      final w = x * x - 2 * x;
      expect(w * w - 2 * w - 3, (x - 3) * (x + 1) * (x - 1) * (x - 1));
      expect((x + 1) * (x + 2) * (x + 3) * (x + 4) - 24, x * (x + 5) * (x * x + 5 * x + 10));
      expect(p([1, 0, 0, 0, 4], x), (x * x + 2 * x + 2) * (x * x - 2 * x + 2));
      expect(p([1, -1, -7, 1, 6], x), (x - 1) * (x + 1) * (x - 3) * (x + 2));
      expect(p([1, 4, 1, -6], x), (x * x + x - 2) * (x + 3));
    }
    expect(p([4, 4, 5], -0.5), 4); // 2x + 1로 나눈 나머지
    expect(p([1, -1, -1, -2], 2), 0); // k = −1
    expect(p([3, -1, 0, 2], 1 / 3), closeTo(2, 1e-12)); // 3x − 1로 나눈 나머지
    // a + b + c = 0이면 a³ + b³ + c³ = 3abc (원고 1, 1, −2 · 풀이 학습 1, 2, −3)
    expect(1 + 1 - 8, 3 * 1 * 1 * -2);
    expect(1 + 8 - 27, 3 * 1 * 2 * -3);
    // 4차시 심화(Step 9~12 · 풀이 학습 IDT-2~REM-7, 2026-12-11)
    num pw(num b, int e) => List.filled(e, b).fold<num>(1, (s, v) => s * v);
    expect(pw(1 - 2 + 3, 3), 8); // (x² − 2x + 3)³의 계수 총합
    expect((pw(2, 3) + pw(6, 3)) / 2, 112); // 짝수차 계수 합
    for (final x in [-2, 0, 1, 3]) {
      expect(3 * (x - 1) * (x - 1) + x + 3, 3 * x * x - 5 * x + 6); // 삼차식으로 나눈 나머지
      expect((x - 1) * (x - 1) + x + 2, x * x - x + 3);
      expect((x - 1) * (x - 2) * (x - 3) + 2 * x, x * x * x - 6 * x * x + 13 * x - 6);
      expect(pw(x - 1, 3) + 4 * pw(x - 1, 2) + 3 * (x - 1) + 1, p([1, 1, -2, 1], x));
    }
    expect(3 * 4 - 5 * 2 + 6, 8);
    expect((1 - 1) * (1 - 2) * (1 - 3) + 1, 1);
    expect((4 - 1) * (4 - 2) * (4 - 3) + 4, 10);
    expect(BigInt.from(99).modPow(BigInt.from(10), BigInt.from(98)), BigInt.one);
    expect(BigInt.from(99).modPow(BigInt.from(11), BigInt.from(100)), BigInt.from(99));
    expect(BigInt.from(11).modPow(BigInt.from(15), BigInt.from(12)), BigInt.from(11));
    // x²⁰ + x를 x² − 1로 나눈 나머지 x + 1: x = ±1에서 값이 같다.
    for (final x in [1, -1]) {
      expect(p([1, ...List.filled(18, 0), 1, 0], x), x + 1);
    }
  });
}

/// 글자식 거듭제곱(x^2) · 하이픈 마이너스 · 외톨이 √를 쓰지 않는다.
void _checkTypography(String src) {
  expect(src.contains('^'), isFalse);
  expect(src.contains('√'), isFalse);
  final lines = src.replaceAll('\r\n', '\n').split('\n');
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i].trim();
    if (l.startsWith('@') || l.startsWith('#') || l.startsWith('정리그림')) continue;
    expect(l.contains('-'), isFalse, reason: '${i + 1}번째 줄: $l');
  }
}

/// 「정답:」은 숫자 번호가 아니라 보기 글 그대로 적는다(숫자 정답이 번호로 읽히는 사고 방지).
void _checkLiteralAnswers(String body) {
  List<String>? choices;
  for (final raw in body.split('\n')) {
    final l = raw.trim();
    if (l.startsWith('보기:')) {
      choices = l.substring(3).split('|').map((s) => s.trim()).toList();
    } else if (l.startsWith('정답:')) {
      final a = l.substring(3).trim();
      expect(choices, isNotNull, reason: l);
      expect(choices!.contains(a), isTrue, reason: l);
      final n = int.tryParse(a);
      if (n != null && n >= 0 && n < choices.length) {
        expect(choices[n], a, reason: '숫자 정답 $a 이 다른 보기 번호로 읽혀요.');
      }
      choices = null;
    }
  }
}

class _Guide {
  String tree = '';
  final fields = <String, String>{};
  final alts = <String>[];
  final steps = <Map<String, String>>[];
}

/// 「유형별 풀이 학습」 txt 양식(elem_two_pass_txt.dart 로더와 같은 줄 이름)을 읽는다.
/// 로더가 공용 템플릿 작업 중이라 이 시험은 양식 규칙만 따로 확인한다.
Map<String, _Guide> _readGuide(String src) {
  const typeTags = {'무엇을 묻나', '중요한 값', '첫 걸음', '예제', '예제정리', '비교', '안 되는 경우', '넘기기'};
  const stepTags = {'설명', '보기', '정답', '맞으면', '틀리면', '칠판'};
  final heading = RegExp(r'^##\s*유형\s+([A-Za-z0-9\-]+)\s*(.*)$');
  final stepRe = RegExp(r'^걸음\s*(\d+)\s*[:：]\s*(.*)$');
  final tagRe = RegExp(r'^([가-힣 ]+?)\s*[:：]\s*(.*)$');
  final out = <String, _Guide>{};
  _Guide? cur;
  Map<String, String>? step;
  for (final raw in src.replaceAll('\r\n', '\n').split('\n')) {
    final t = raw.trim();
    if (t.isEmpty) continue;
    final h = heading.firstMatch(t);
    if (h != null) {
      expect(out.containsKey(h.group(1)), isFalse, reason: t);
      cur = out[h.group(1)!] = _Guide();
      step = null;
      continue;
    }
    expect(t.startsWith('##'), isFalse, reason: t);
    if (t.startsWith('#') || t.startsWith('@unit')) continue;
    if (t.startsWith('@tree ')) {
      cur!.tree = t.substring(6).trim();
      continue;
    }
    final sm = stepRe.firstMatch(t);
    if (sm != null) {
      expect(int.parse(sm.group(1)!), cur!.steps.length + 1, reason: t);
      step = {'ask': sm.group(2)!.trim()};
      cur.steps.add(step);
      continue;
    }
    final m = tagRe.firstMatch(t);
    expect(m, isNotNull, reason: t);
    final tag = m!.group(1)!.trim();
    final value = m.group(2)!.trim();
    if (cur == null) {
      expect(tag, anyOf('진입', '진입보기'), reason: t);
      continue;
    }
    if (stepTags.contains(tag)) {
      expect(step, isNotNull, reason: t);
      step![tag] = value;
    } else if (tag == '다른 풀이') {
      cur.alts.add(value);
    } else {
      expect(typeTags, contains(tag), reason: t);
      expect(cur.fields.containsKey(tag), isFalse, reason: t);
      cur.fields[tag] = value;
    }
  }
  return out;
}
