import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemProblem _q(List<String> choices, String answer, {String prompt = '다음 식의 값은?', bool ox = false}) =>
    ElemProblem(prompt: prompt, answer: answer, explanation: '', choices: choices, ox: ox);

void main() {
  group('보기 값 읽기', () {
    const cases = <String, double>{
      '3': 3,
      '−7': -7,
      '-2': -2,
      '0.25': 0.25,
      '{3/4}': 0.75,
      '−{1/2}': -0.5,
      '{π/2}': pi / 2,
      '−{π/2}': -pi / 2,
      '3π': 3 * pi,
      '{3π/2}': 3 * pi / 2,
      '√2': 1.4142135623730951,
      '√{12}': 3.4641016151377544,
      '2√3': 3.4641016151377544,
      '−2√3': -3.4641016151377544,
      '{√3/2}': 0.8660254037844386,
      '³√{8}': 2,
      'log_{2} 3': 1.584962500721156,
      'log_{2} 8': 3,
      'log 100': 2,
      '2^{3}': 8,
      '2^{−1}': 0.5,
      '3²': 9,
      '2 + √3': 3.732050807568877,
      '1 − √2': -0.41421356237309515,
      '{1 + √5/2}': 1.618033988749895,
      '({1/2})³': 0.125,
    };
    cases.forEach((s, v) {
      test(s, () => expect(elemChoiceValue(s), closeTo(v, 1e-9)));
    });
    for (final s in ['x + 1', '2x', 'a', '{1, 2}', '1 + i', '2i', '3개', '2{1/3}', 'ㄱ, ㄴ', 'O', '잘 모르겠다', 'y = 2ˣ', 'f(x)', '(1, 2)', '1, 2', '∞', '30°', '', 'log_{x} 2', '√{−1}', '{1/0}']) {
      test('읽지 않음: "$s"', () => expect(elemChoiceValue(s), isNull));
    }
  });

  group('오름차순 정렬', () {
    test('음수 분수 · −π/2 · √2 · 2√3 · log₂3 섞임', () {
      final p = elemOrderChoices(_q(['√2', '−{π/2}', 'log_{2} 3', '−{1/2}', '2√3'], 'log_{2} 3'));
      expect(p.choices, ['−{π/2}', '−{1/2}', '√2', 'log_{2} 3', '2√3']);
      expect(p.choices!.indexOf(p.answer), 3);
    });
    test('정답 번호는 정답 글의 새 자리', () {
      final p = elemOrderChoices(_q(['5', '−1', '{7/2}', '0', '2'], '0'), slide: false);
      expect(p.choices, ['−1', '0', '2', '{7/2}', '5']);
      expect(p.answer, '0');
      expect(p.choices!.indexOf(p.answer), 1);
    });
    test('문자식이 하나라도 섞이면 그대로', () {
      final c = ['3', 'a + 1', '2', '1', '5'];
      expect(elemOrderChoices(_q(c, '2')).choices, c);
    });
    test('복소수 · 집합 · 문장 · 함수식은 그대로', () {
      for (final c in [
        ['1 + i', '2', '3', '1', '−1'],
        ['{1, 2}', '{1}', '∅', '{2}', '{1, 2, 3}'],
        ['y = 2ˣ', 'y = 3ˣ', 'y = 4ˣ', 'y = 5ˣ', 'y = 6ˣ'],
      ]) {
        expect(elemOrderChoices(_q(c, c[0])).choices, c);
      }
    });
    test('합답형 고정 순서는 그대로', () {
      const c = ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'];
      expect(elemOrderChoices(_q(c, 'ㄴ, ㄷ')).choices, c);
    });
    test('O/X 는 그대로', () {
      expect(elemOrderChoices(_q(ElemProblem.oxChoices, 'O', ox: true)).choices, ElemProblem.oxChoices);
    });
    test('같은 값({1/2}와 0.5)이 있으면 그대로', () {
      final c = ['{1/2}', '3', '0.5', '1', '2'];
      expect(elemOrderChoices(_q(c, '3')).choices, c);
    });
    test('대분수처럼 읽기 애매하면 그대로', () {
      final c = ['2{1/3}', '1', '3', '4', '5'];
      expect(elemOrderChoices(_q(c, '1')).choices, c);
    });
  });

  group('연속 정수 보기 좌우 밀기', () {
    Map<int, int> positions(List<String> c, String ans, {String prompt = '다음 식의 값은?'}) {
      final m = <int, int>{};
      for (var seed = 0; seed < 400; seed++) {
        // 미는 칸 수는 문제 글로 정해지므로 문제 글만 바꿔 400문항을 본다.
        final p = elemOrderChoices(_q(c, ans, prompt: '$prompt ($seed)'));
        final ch = p.choices!;
        expect(ch.contains(ans), isTrue);
        expect(ch.toSet().length, ch.length);
        final v = [for (final s in ch) elemChoiceValue(s)!];
        for (var i = 1; i < v.length; i++) {
          expect(v[i] - v[i - 1], closeTo(v[1] - v[0], 1e-9)); // 간격 그대로
          expect(v[i] > v[i - 1], isTrue); // 오름차순
        }
        m[ch.indexOf(ans)] = (m[ch.indexOf(ans)] ?? 0) + 1;
      }
      return m;
    }

    test('부호가 섞인 보기(−3 ~ 1, 정답 −1)는 ①~⑤ 모두 나온다', () {
      final m = positions(['1', '−3', '−1', '0', '−2'], '−1');
      expect(m.keys.toSet(), {0, 1, 2, 3, 4});
      for (final v in m.values) {
        expect(v, greaterThan(40));
      }
    });
    test('모두 양수(1 ~ 5, 정답 2)면 밀어도 양수 — 정답은 ① · ②만', () {
      final m = positions(['3', '1', '2', '5', '4'], '2');
      expect(m.keys.toSet(), {0, 1});
      for (var seed = 0; seed < 50; seed++) {
        final p = elemOrderChoices(_q(['3', '1', '2', '5', '4'], '2', prompt: '값은? $seed'));
        expect(p.choices!.every((s) => elemChoiceValue(s)! > 0), isTrue);
      }
    });
    test('모두 0 이상(0 ~ 4, 정답 0)이면 0 이상 — 정답은 ①', () {
      final m = positions(['2', '0', '4', '1', '3'], '0');
      expect(m.keys.toSet(), {0});
    });
    test('모두 음수(−5 ~ −1, 정답 −2)면 음수 안에서만', () {
      for (var seed = 0; seed < 50; seed++) {
        final p = elemOrderChoices(_q(['−1', '−3', '−5', '−2', '−4'], '−2', prompt: '값은? $seed'));
        expect(p.choices!.every((s) => elemChoiceValue(s)! < 0), isTrue);
      }
      expect(positions(['−1', '−3', '−5', '−2', '−4'], '−2').keys.toSet(), {3, 4}); // 가장 큰 보기 ≤ −1
    });
    test('간격 2인 보기(2, 4, …, 10)도 간격을 지킨다', () {
      final m = positions(['10', '2', '6', '4', '8'], '6');
      expect(m.keys.toSet(), {0, 1, 2});
    });
    test('「될 수 있는/없는 것 · 아닌 것 · 모두 · 자리」 문항은 밀지 않는다', () {
      for (final pr in [
        '다음 중 x의 값이 될 수 있는 것은?',
        '다음 중 어떤 사건의 확률이 될 수 없는 것은?',
        '다음 중 해가 아닌 것은?',
        '일의 자리 숫자는?',
      ]) {
        final p = elemOrderChoices(_q(['3', '1', '2', '5', '4'], '3', prompt: pr));
        expect(p.choices, ['1', '2', '3', '4', '5']);
      }
    });
    test('간격이 고르지 않으면(정답 3, 오답 1 · 2 · 5 · 7) 오답을 정답에 대해 대칭으로 옮겨 번호를 고르게 — |오답 − 정답| 유지', () {
      final pos = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final p = elemOrderChoices(_q(['7', '1', '2', '3', '5'], '3', prompt: '값은? $seed'));
        final v = [for (final s in p.choices!) elemChoiceValue(s)!];
        expect([...v]..sort(), v); // 오름차순
        final dist = [for (final x in v) if (x != 3) (x - 3).abs()]..sort();
        expect(dist, [1.0, 2.0, 2.0, 4.0]);
        expect(v.every((x) => x > 0), isTrue); // 모두 양수였으니 양수
        pos.add(p.choices!.indexOf('3'));
      }
      expect(pos, {1, 2}); // 양수 · 서로 다름을 지키는 자리는 ② · ③뿐
    });
    test('분수 보기(넓이 {4/3}: −{4/3} · {2/3} · {7/3} · {8/3})도 대칭 옮기기, 옮기지 않은 보기 글은 그대로', () {
      final pos = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final p = elemOrderChoices(_q(['{4/3}', '{7/3}', '−{4/3}', '{2/3}', '{8/3}'], '{4/3}', prompt: '넓이는? $seed'));
        final v = [for (final s in p.choices!) elemChoiceValue(s)!];
        expect([...v]..sort(), v);
        final dist = [for (final x in v) if ((x - 4 / 3).abs() > 1e-9) ((x - 4 / 3).abs() * 3).round()]..sort();
        expect(dist, [2, 3, 4, 8]);
        for (final s in p.choices!) {
          expect(RegExp(r'^−?(\d+|\{\d+/\d+\})$').hasMatch(s), isTrue, reason: s);
        }
        pos.add(p.choices!.indexOf('{4/3}'));
      }
      expect(pos.length, greaterThanOrEqualTo(3));
    });
    test('π의 유리수배 보기(모든 해의 합)도 번호를 고르게 — 모두 양수면 양수, 글 모양은 {kπ/d}', () {
      final pos = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final p = elemOrderChoices(_q(['{3π/2}', '{2π/3}', 'π', '2π', '{π/6}'], 'π', prompt: '모든 해의 합은? $seed'));
        final v = [for (final s in p.choices!) elemChoiceValue(s)!];
        expect([...v]..sort(), v);
        expect(v.every((x) => x > 0), isTrue, reason: '${p.choices}');
        for (final s in p.choices!) {
          expect(RegExp(r'^(\d*π|\{\d*π/\d+\})$').hasMatch(s), isTrue, reason: s);
        }
        final dist = [for (final x in v) if ((x - pi).abs() > 1e-9) ((x - pi).abs() / pi * 6).round()]..sort();
        expect(dist, [2, 3, 5, 6]);
        pos.add(p.choices!.indexOf('π'));
      }
      expect(pos.length, greaterThanOrEqualTo(3));
    });
    test('같은 √n 의 정수배가 같은 간격이면(√{2} ~ 5√{2}) 간격을 지켜 밀기, 양수 유지', () {
      final pos = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final p = elemOrderChoices(_q(['3√{2}', '√{2}', '5√{2}', '2√{2}', '4√{2}'], '3√{2}', prompt: '길이는? $seed'));
        final v = [for (final s in p.choices!) elemChoiceValue(s)!];
        for (var i = 1; i < v.length; i++) {
          expect(v[i] - v[i - 1], closeTo(sqrt2, 1e-9));
        }
        expect(p.choices!.every((s) => RegExp(r'^\d*√\{2\}$').hasMatch(s)), isTrue, reason: '${p.choices}');
        pos.add(p.choices!.indexOf('3√{2}'));
      }
      expect(pos, {0, 1, 2});
    });
    test('√ 안의 수가 다르면(2√{5} · 4√{13} …) 정렬만', () {
      final c = ['12', '2√{5}', '4√{13}', '4√{5}', '2√{10}'];
      expect(elemOrderChoices(_q(c, '4√{5}', prompt: '현의 길이는?')).choices, elemSortedChoices(c));
    });
    test('(0, 1] 안의 확률 보기는 옮겨도 (0, 1] 안', () {
      for (var seed = 0; seed < 100; seed++) {
        final p = elemOrderChoices(_q(['{1/2}', '{1/4}', '{3/4}', '{1/8}', '1'], '{1/4}', prompt: '확률은? $seed'));
        expect(p.choices!.every((s) => elemChoiceValue(s)! > 0 && elemChoiceValue(s)! <= 1), isTrue, reason: '${p.choices}');
      }
    });
    test('계산하지 않은 식 보기(895 − 402 …)는 정렬하지 않는다', () {
      final c = ['795 − 402', '895 − 412', '895 − 402', '−895 - 402', '895 + 402'];
      expect(elemOrderChoices(_q(c, '895 − 402')).choices, c);
      // 유리수 항이 하나뿐인 값(1 + √2, 3 − 2√2)은 정렬한다.
      expect(elemSortedChoices(['1 + √2', '3 − 2√2', '2', '√2', '0']), ['0', '3 − 2√2', '√2', '2', '1 + √2']);
    });
    test('「중에서 더 큰 · 가장 작은 수」처럼 크기 비교를 묻는 문항은 정렬하지 않는다', () {
      final c = ['3', '−√{68}', '√{69}', '√{55}', '√{68}'];
      expect(elemOrderChoices(_q(c, '√{68}', prompt: '3, √{68}, √{55} 중에서 가장 큰 수는?')).choices, c);
    });
    test('slide: false 면 정렬만', () {
      expect(elemOrderChoices(_q(['3', '1', '2', '5', '4'], '3'), slide: false).choices, ['1', '2', '3', '4', '5']);
    });
    test('같은 문항은 늘 같은 모양(세션 난수와 무관)', () {
      final a = elemOrderChoices(_q(['3', '1', '2', '5', '4'], '3', prompt: '어떤 값은?'));
      final b = elemOrderChoices(_q(['5', '4', '3', '2', '1'], '3', prompt: '어떤 값은?'));
      expect(a.choices, b.choices);
    });
  });

  test('buildSet 이 보기 순서를 정리한다(정답 글 · 문항 수 그대로)', () {
    final stage = ElemStage(
      id: 't',
      kind: ElemStageKind.compute,
      title: 't',
      seconds: 10,
      typeId: 't',
      gen: (r, i) {
        final a = r.nextInt(50) + 10;
        final c = ['${a + 3}', '$a', '{${2 * a + 1}/2}', '${a - 4}', '√{${a * a + 1}}']..shuffle(r);
        return ElemProblem(prompt: '문제 $a의 값은?', answer: '$a', explanation: '', choices: c);
      },
    );
    final set = stage.buildSet(Random(7), count: 10);
    expect(set.length, 10);
    for (final p in set) {
      final v = [for (final s in p.choices!) elemChoiceValue(s)!];
      for (var i = 1; i < v.length; i++) {
        expect(v[i] > v[i - 1], isTrue);
      }
      expect(p.choices!.indexOf(p.answer), 1);
    }
  });

  test('buildSet 의 세션 난수 흐름은 예전과 같다(정렬 · 밀기가 난수를 쓰지 않음)', () {
    var calls = 0;
    final stage = ElemStage(
      id: 't2',
      kind: ElemStageKind.compute,
      title: 't2',
      seconds: 10,
      typeId: 't2',
      gen: (r, i) {
        calls++;
        final a = r.nextInt(1000);
        return ElemProblem(prompt: '값 $a은?', answer: '$a', explanation: '', choices: ['${a + 2}', '${a + 1}', '$a', '${a - 1}', '${a - 2}']);
      },
    );
    final x = stage.buildSet(Random(11), count: 10).map((p) => p.answer).toList();
    final r = Random(11);
    final y = [for (var i = 0; i < 10; i++) '${r.nextInt(1000)}'];
    expect(x, y);
    expect(calls, 10);
  });
}
