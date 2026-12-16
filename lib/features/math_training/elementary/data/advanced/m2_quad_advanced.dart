/// 중2 「사각형의 성질」(대단원 `m2-quad`, 저장 기준 `중2-사각형-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 평행사변형과 각의 이등분선, 평행사변형의 각, 평행사변형의 넓이 나누기, 〈보기〉(평행사변형이 되는 조건), 풀이 비교(이등분선).
/// - Lv 3 심화: 여러 가지 사각형의 대각선, 60°인 등변사다리꼴, 평행선과 넓이, 〈보기〉(여러 가지 사각형이 되는 조건), 풀이 비교(직사각형의 대각선).
/// - Lv 4 최상위: 두 각의 이등분선 사이의 길이, 변을 나눈 점과 넓이, 직사각형 접기, 〈보기〉(중점을 이은 사각형 · 접기), 풀이 비교(두 이등분선).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_quad_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, (1, 2)), qmul(v, qn(2)), qadd(v, (1, 2)), qadd(v, qn(2))], exp);

// ───────────────────────── Lv 2 ─────────────────────────

(int, int) _ab(Random r) => retry(() => (rnd(r, 3, 12), rnd(r, 5, 20)), ((int, int) v) => v.$1 < v.$2 && v.$2 != 2 * v.$1);

ElemAdvancedItem _lv2Bis(Random r) {
  final (a, b) = _ab(r);
  return m1Num('평행사변형 ABCD에서 AB = $a cm, AD = $b cm이고 ∠A의 이등분선이 변 BC와 만나는 점을 E라 할 때, EC의 길이는 몇 cm인가?', b - a,
      trig('AD ∥ BC라서 ∠DAE = ∠AEB(엇각)이고, ∠DAE = ∠BAE라서 △ABE는 BA = BE인 이등변삼각형이에요. BE = $a cm, BC = AD = $b cm라서 EC = $b − $a = ${b - a} cm예요.',
          '평행사변형에서 각의 이등분선을 그으면 엇각 때문에 이등변삼각형이 생겨요.', '평행선의 엇각과 이등분된 두 각이 모두 같아져서 두 각이 같은 삼각형, 곧 이등변삼각형이 생겨요.'));
}

ElemAdvancedItem _lv2Angle(Random r) {
  if (r.nextBool()) {
    final (p, q, a) = retry(() {
      final p = rnd(r, 1, 7), q = rnd(r, 1, 7);
      return (p, q, 180 * p ~/ (p + q));
    }, ((int, int, int) v) => v.$1 != v.$2 && gcd(v.$1, v.$2) == 1 && (180 * v.$1) % (v.$1 + v.$2) == 0);
    return m1Num('평행사변형 ABCD에서 ∠A : ∠B = $p : $q일 때, ∠C의 크기는 몇 도인가?', a,
        trig('이웃한 두 각의 합은 180°라서 ∠A = 180° × {$p/${p + q}} = $a°예요. 마주 보는 각은 같아서 ∠C = ∠A = $a°예요.', '평행사변형은 이웃한 두 각의 합이 180°, 대각의 크기가 같아요.', '평행선과 한 직선이 만나 생기는 같은 쪽 두 내각의 합이 180°라서 이웃한 두 각의 합이 180°이고, 대각은 같아요.'));
  }
  final a = rnd(r, 25, 77) * 2, ans = (180 - a) ~/ 2;
  return m1Num('평행사변형 ABCD에서 ∠A = $a°이고 ∠D의 이등분선이 변 BC와 만나는 점을 E라 할 때, ∠DEC의 크기는 몇 도인가?', ans,
      trig('∠D = 180° − $a° = ${180 - a}°이고 ∠ADE = $ans°예요. AD ∥ BC라서 ∠DEC = ∠ADE = $ans°(엇각)예요.', '평행선의 엇각과 각의 이등분선을 함께 써요.', '평행선이 만드는 엇각과 이등분선이 만드는 같은 각을 이어 붙이면 모르는 각이 차례로 정해져요.'));
}

ElemAdvancedItem _lv2Area(Random r) {
  final s = rnd(r, 10, 120);
  if (r.nextBool()) {
    final v = qn(s, 4);
    return _ans(r, '넓이가 $s cm²인 평행사변형 ABCD의 두 대각선의 교점을 O라 할 때, △OAB의 넓이는 몇 cm²인가?', v,
        trig('두 대각선은 서로를 이등분해서 평행사변형을 넓이가 같은 네 삼각형으로 나눠요. △OAB = $s ÷ 4 = ${yo(qs(v))}.', '평행사변형의 두 대각선은 넓이를 4등분해요.', '평행사변형의 대각선은 서로를 이등분해서 이웃한 두 삼각형의 밑변과 높이가 같아요. 그래서 네 삼각형의 넓이가 모두 같아요.'));
  }
  final v = qn(s, 2);
  return _ans(r, '넓이가 $s cm²인 평행사변형 ABCD의 내부의 한 점 P에 대하여 △PAB와 △PCD의 넓이의 합은 몇 cm²인가?', v,
      trig('AB, CD를 밑변으로 보면 두 높이의 합이 평행사변형의 높이와 같아요. 그래서 △PAB + △PCD = {1/2} × $s = ${yo(qs(v))}.', '내부의 점 P에 대하여 마주 보는 두 삼각형의 넓이의 합은 전체의 절반이에요.', '마주 보는 두 삼각형은 밑변이 같고 두 높이의 합이 평행사변형의 높이라서, 넓이의 합은 {1/2} × 밑변 × 높이로 전체의 절반이에요.'));
}

const List<(String, bool)> _paraConds = [
  ('AB = DC, AD = BC', true),
  ('AB ∥ DC, AB = DC', true),
  ('∠A = ∠C, ∠B = ∠D', true),
  ('AB ∥ DC, AD ∥ BC', true),
  ('AB ∥ DC, AD = BC', false),
  ('AC = BD', false),
  ('∠A = ∠B', false),
  ('AB = AD, CB = CD', false),
];

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt mk(bool t) {
    final c = pick(r, [for (final e in _paraConds) if (e.$2 == t) e.$1]);
    return (text: '□ABCD에서 $c이면 □ABCD는 평행사변형이다.', truth: t, why: t ? '평행사변형이 되는 조건 중 하나예요' : '이 조건만으로는 평행사변형이 아닌 사각형(등변사다리꼴, 연꼴 등)도 생겨요');
  }

  return m1Hap('다음에 대하여', _uniq(r, [mk, mk, mk, mk]), '평행사변형이 되는 다섯 가지 조건과 비교하고, 등변사다리꼴 같은 반례를 떠올려요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final (a, b) = _ab(r);
  final good = b - a, bad = qn(b, 2);
  final good1 = '△ABE는 BA = BE인 이등변삼각형이므로 BE = $a, EC = $b − $a = $good이다. 따라서 답은 $good이다.';
  final good2 = '∠AEB = ∠DAE = ∠BAE이므로 BE = AB = $a이고 EC = BC − BE = $good이다. 따라서 답은 $good이다.';
  final badS = '각의 이등분선은 변 BC를 이등분하므로 EC = $b ÷ 2 = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('평행사변형 ABCD에서 AB = $a cm, AD = $b cm이고 ∠A의 이등분선이 변 BC와 만나는 점을 E라 할 때, EC의 길이는 몇 cm인가?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : '각의 이등분선이 마주 보는 변을 이등분하는 것은 아니에요. 엇각으로 이등변삼각형을 찾으면 바른 답은 ${yo(good)}.',
          '이등분선 + 평행선 → 이등변삼각형이에요.', '평행선의 엇각과 이등분선의 같은 각이 겹치면 두 각이 같은 삼각형이 생겨서 길이를 옮길 수 있어요.'));
}

ElemAdvancedItem m2QuadLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Bis(r),
      1 => _lv2Angle(r),
      2 => _lv2Area(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _rectO(Random r, int t) => m1Num('직사각형 ABCD의 두 대각선의 교점을 O라 하자. ∠AOB = $t°일 때, ∠OBC의 크기는 몇 도인가?', t ~/ 2,
    trig('직사각형의 두 대각선은 길이가 같고 서로를 이등분해서 OB = OC예요. ∠BOC = 180° − $t° = ${180 - t}°라서 ∠OBC = (180° − ${180 - t}°) ÷ 2 = ${t ~/ 2}°예요.',
        '직사각형의 대각선은 OA = OB = OC = OD를 만들어요.', '직사각형은 평행사변형이라 대각선이 서로를 이등분하고, 두 대각선의 길이까지 같아서 네 선분이 모두 같아요.'));

ElemAdvancedItem _lv3Special(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 15, 80) * 2;
    if (a == 90) return _lv3Special(r);
    final ans = (180 - a) ~/ 2;
    return m1Num('마름모 ABCD에서 ∠A = $a°일 때, ∠ABD의 크기는 몇 도인가?', ans,
        trig('마름모는 AB = AD라서 △ABD는 이등변삼각형이에요. ∠ABD = (180° − $a°) ÷ 2 = $ans°예요.', '마름모는 네 변의 길이가 같아 대각선으로 이등변삼각형이 생겨요.', '마름모는 네 변이 같아서 대각선으로 나눈 삼각형의 두 변이 같고, 그래서 밑각도 같아요.'));
  }
  return _rectO(r, retry(() => rnd(r, 15, 80) * 2, (int v) => v != 90));
}

ElemAdvancedItem _lv3Trap(Random r) {
  final s = rnd(r, 2, 12), d = rnd(r, 2, 12);
  if (r.nextBool()) {
    return m1Num('AD ∥ BC인 등변사다리꼴 ABCD에서 AB = DC = $s cm, AD = $d cm이고 ∠B = 60°일 때, BC의 길이는 몇 cm인가?', s + d,
        trig('점 D를 지나고 AB에 평행한 직선이 BC와 만나는 점을 E라 하면 ABED는 평행사변형이고 △DEC는 정삼각형이에요. BE = $d cm, EC = $s cm라서 BC = ${s + d} cm예요.',
            '60°인 등변사다리꼴은 평행사변형 + 정삼각형으로 나눠요.', 'D를 지나 AB에 평행한 선을 그으면 마주 보는 변이 평행한 평행사변형이 생기고, 남은 삼각형은 두 각이 60°라 정삼각형이에요.'));
  }
  final per = 3 * s + 2 * d;
  return m1Num('AD ∥ BC인 등변사다리꼴 ABCD에서 AB = DC = $s cm, AD = $d cm이고 ∠B = 60°일 때, 사다리꼴 ABCD의 둘레의 길이는 몇 cm인가?', per,
      trig('D에서 AB에 평행하게 그으면 △DEC는 한 변이 $s cm인 정삼각형이라 BC = $d + $s = ${s + d} cm예요. 둘레는 $s + $d + $s + ${s + d} = $per cm예요.',
          '60°인 등변사다리꼴은 평행사변형 + 정삼각형으로 나눠요.', 'D를 지나 AB에 평행한 선을 그으면 마주 보는 변이 평행한 평행사변형이 생기고, 남은 삼각형은 두 각이 60°라 정삼각형이에요.'));
}

ElemAdvancedItem _lv3Par(Random r) {
  final q = rnd(r, 3, 30), p = q + rnd(r, 2, 40);
  final askDOC = r.nextBool();
  return m1Num('AD ∥ BC인 사다리꼴 ABCD의 두 대각선의 교점을 O라 하자. △ABC의 넓이가 $p cm², △OBC의 넓이가 $q cm²일 때, ${askDOC ? '△DOC' : '△ABO'}의 넓이는 몇 cm²인가?', p - q,
      trig(askDOC ? '밑변 BC가 같고 높이가 같아서 △DBC = △ABC = ${yo(p)}. 그래서 △DOC = △DBC − △OBC = $p − $q = ${yo(p - q)}.' : '△ABO = △ABC − △OBC = $p − $q = ${yo(p - q)}.',
          'AD ∥ BC이면 △ABC = △DBC, 그래서 △ABO = △DOC예요.', 'AD ∥ BC이면 A와 D에서 BC까지의 거리가 같아 밑변이 같은 두 삼각형의 넓이가 같고, 공통 부분을 빼도 같아요.'));
}

const List<(String, String, bool)> _specConds = [
  ('AC = BD', '직사각형', true),
  ('AC ⊥ BD', '마름모', true),
  ('AB = BC', '마름모', true),
  ('∠A = 90°', '직사각형', true),
  ('∠A = 90°', '마름모', false),
  ('AC ⊥ BD', '직사각형', false),
  ('AC = BD', '마름모', false),
  ('AB = BC', '정사각형', false),
];

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt mk(bool t) {
    final c = pick(r, [for (final e in _specConds) if (e.$3 == t) e]);
    return (text: '평행사변형 ABCD에서 ${c.$1}이면 평행사변형 ABCD는 ${c.$2}이다.', truth: t,
        why: t ? '평행사변형이 ${m1I(c.$2)} 되는 조건이에요' : '이 조건만으로는 ${m1I(c.$2)} 된다고 할 수 없어요');
  }

  return m1Hap('다음에 대하여', _uniq(r, [mk, mk, mk, mk]), '대각선의 길이가 같으면 직사각형, 대각선이 수직이거나 이웃한 변이 같으면 마름모예요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final t = retry(() => rnd(r, 15, 80) * 2, (int v) => v != 90);
  final good = t ~/ 2, bad = 90 - t ~/ 2;
  final good1 = 'OB = OC이고 ∠BOC = ${180 - t}°이므로 ∠OBC = (180° − ${180 - t}°) ÷ 2 = $good°이다. 따라서 답은 $good°이다.';
  final good2 = 'OA = OB이므로 ∠OBA = (180° − $t°) ÷ 2 = $bad°이고 ∠OBC = 90° − $bad° = $good°이다. 따라서 답은 $good°이다.';
  final badS = 'OA = OB이므로 ∠OBC = (180° − $t°) ÷ 2 = $bad°이다. 따라서 답은 $bad°이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('직사각형 ABCD의 두 대각선의 교점을 O라 하자. ∠AOB = $t°일 때, ∠OBC의 크기는 몇 도인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good°',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $good°예요.' : '(180° − ∠AOB) ÷ 2는 ∠OBA예요. ∠OBC는 그 나머지라서 바른 답은 $good°예요.', '구하는 각이 어느 삼각형의 밑각인지 먼저 정해요.', '이등변삼각형의 두 밑각이 같다는 성질을 쓰려면 그 각이 어느 삼각형의 밑각인지 먼저 알아야 해요.'));
}

ElemAdvancedItem m2QuadLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Special(r),
      1 => _lv3Trap(r),
      2 => _lv3Par(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

(int, int) _ab4(Random r) => retry(() => (rnd(r, 3, 12), rnd(r, 4, 22)), ((int, int) v) => v.$1 < v.$2 && v.$2 != 2 * v.$1 && 2 * v.$2 != 3 * v.$1);

ElemAdvancedItem _lv4EF(Random r) {
  final (a, b) = _ab4(r);
  final ef = (b - 2 * a).abs();
  return m1Num('평행사변형 ABCD에서 AB = $a cm, BC = $b cm이고 ∠A, ∠D의 이등분선이 변 BC와 만나는 점을 각각 E, F라 할 때, EF의 길이는 몇 cm인가?', ef,
      trig('엇각 때문에 BE = BA = $a cm, CF = CD = $a cm예요. ${b > 2 * a ? 'EF = BC − BE − CF = $b − $a − $a' : '두 선분 BE, CF가 겹쳐서 EF = BE + CF − BC = $a + $a − $b'} = $ef cm예요.',
          '두 이등분선이 만드는 두 이등변삼각형의 겹침을 확인해요.', '평행선 + 각의 이등분선이 각각 이등변삼각형을 만들어서, 두 선분의 길이를 이웃한 변의 길이로 옮길 수 있어요.'));
}

ElemAdvancedItem _lv4Ratio(Random r) {
  final p = rnd(r, 1, 6), q = retry(() => rnd(r, 1, 6), (int v) => gcd(v, p) == 1 && v != p);
  final s = rnd(r, 4, 30) * 2;
  final askABE = r.nextBool();
  final v = simp(s * (askABE ? p : q), 2 * (p + q));
  return _ans(r, '넓이가 $s cm²인 평행사변형 ABCD의 변 BC 위의 점 E에 대하여 BE : EC = $p : $q일 때, ${askABE ? '△ABE' : '△DEC'}의 넓이는 몇 cm²인가?', v,
      trig('△ABC = △DBC = $s ÷ 2 = ${yo(s ~/ 2)}. 높이가 같아 넓이는 밑변의 비를 따라서 ${askABE ? '△ABE' : '△DEC'} = ${s ~/ 2} × {${askABE ? p : q}/${p + q}} = ${yo(qs(v))}.',
          '높이가 같은 삼각형의 넓이의 비는 밑변의 비예요.', '높이가 같은 삼각형은 넓이가 {1/2} × 밑변 × 높이라서 넓이의 비가 밑변의 비와 같아요.'));
}

ElemAdvancedItem _lv4Fold(Random r) {
  final x = rnd(r, 10, 44);
  return m1Num('직사각형 ABCD를 대각선 BD를 접는 선으로 하여 접었을 때 점 C가 옮겨진 점을 E, BE와 AD의 교점을 F라 하자. ∠ADB = $x°일 때, ∠BFD의 크기는 몇 도인가?', 180 - 2 * x,
      trig('AD ∥ BC라서 ∠DBC = ∠ADB = $x°(엇각)이고, 접었으니 ∠DBE = ∠DBC = $x°예요. △FBD에서 ∠FBD = ∠FDB = $x°라서 ∠BFD = 180° − ${2 * x}° = ${180 - 2 * x}°예요.',
          '접은 각은 같고, 평행선의 엇각까지 더하면 이등변삼각형이 보여요.', '접으면 접힌 각과 원래 각이 같고, 평행선의 엇각도 같아서 세 각이 같아지니 이등변삼각형이 생겨요.'));
}

const List<(String, String, bool)> _varignon = [
  ('사각형', '평행사변형', true),
  ('직사각형', '마름모', true),
  ('마름모', '직사각형', true),
  ('정사각형', '정사각형', true),
  ('직사각형', '직사각형', false),
  ('마름모', '마름모', false),
  ('평행사변형', '직사각형', false),
  ('등변사다리꼴', '직사각형', false),
];

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final c = pick(r, [for (final e in _varignon) if (e.$3 == t) e]);
      return (text: '${c.$1}의 네 변의 중점을 차례로 이은 사각형은 항상 ${c.$2}이다.', truth: t, why: '중점을 이은 사각형의 변은 원래 사각형의 대각선과 평행하고 길이는 절반이에요');
    },
    (t) {
      final x = rnd(r, 10, 44), v = 180 - 2 * x;
      final shown = t ? v : pick<int>(r, [2 * x == v ? v + 10 : 2 * x, 90 - x == v ? v + 20 : 90 - x]);
      return (text: '직사각형 ABCD를 대각선 BD로 접어 C가 옮겨진 점을 E, BE와 AD의 교점을 F라 할 때, ∠ADB = $x°이면 ∠BFD = $shown°이다.', truth: t, why: '△FBD의 두 밑각이 $x°라서 ∠BFD = $v°예요');
    },
    (t) {
      final (a, b) = _ab4(r);
      final v = (b - 2 * a).abs();
      final shown = t ? v : b - a;
      return (text: 'AB = $a cm, BC = $b cm인 평행사변형 ABCD에서 ∠A, ∠D의 이등분선이 변 BC와 만나는 점을 E, F라 하면 EF = $shown cm이다.', truth: t, why: 'BE = CF = $a cm라서 EF = $v cm예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '중점을 이은 사각형은 대각선을 보고, 접기 · 이등분선은 엇각으로 이등변삼각형을 찾아요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (a, b) = _ab4(r);
  final good = (b - 2 * a).abs(), bad = b - a;
  final good1 = 'BE = $a, CF = $a이므로 EF = |$b − 2 × $a| = $good이다. 따라서 답은 $good이다.';
  final good2 = '△ABE, △DFC가 모두 이등변삼각형이므로 BE = CF = $a이고 ${m1Wa('BC = $b')} 비교하면 EF = $good이다. 따라서 답은 $good이다.';
  final badS = 'BE = AB = $a이므로 EF = BC − BE = $b − $a = $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('평행사변형 ABCD에서 AB = $a cm, BC = $b cm이고 ∠A, ∠D의 이등분선이 변 BC와 만나는 점을 각각 E, F라 할 때, EF의 길이는 몇 cm인가?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : '∠D의 이등분선도 이등변삼각형 DFC를 만들어서 CF = $a cm예요. 바른 답은 ${yo(good)}.', '이등분선이 두 개면 이등변삼각형도 두 개예요.', '이등분선마다 평행선과 함께 이등변삼각형을 하나씩 만들어서 두 개를 각각 써야 해요.'));
}

ElemAdvancedItem m2QuadLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4EF(r),
      1 => _lv4Ratio(r),
      2 => _lv4Fold(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2QuadLadder = ElemAdvancedLadder(
  unitId: 'm2-quad',
  treeId: '중2-사각형-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '평행사변형의 성질 · 각의 이등분선 · 넓이',
      summary: '평행사변형의 변 · 각 · 대각선의 성질로 길이와 각을 구하고, 평행사변형이 되는 조건을 판단해요.',
      typeTitles: const ['각의 이등분선과 길이', '평행사변형의 각', '평행사변형의 넓이 나누기', '〈보기〉 평행사변형이 되는 조건', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2QuadLv2,
      guideSource: m2QuadGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '여러 가지 사각형 · 등변사다리꼴 · 평행선과 넓이',
      summary: '직사각형 · 마름모의 대각선 성질, 60°인 등변사다리꼴, 평행선 사이의 넓이가 같은 삼각형을 다뤄요.',
      typeTitles: const ['여러 가지 사각형의 대각선', '60°인 등변사다리꼴', '평행선과 넓이', '〈보기〉 여러 가지 사각형', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2QuadLv3,
      guideSource: m2QuadGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '두 이등분선 · 넓이의 비 · 접기 · 중점을 이은 사각형',
      summary: '두 각의 이등분선이 만드는 길이, 밑변의 비로 넓이 나누기, 직사각형 접기, 중점을 이은 사각형의 모양을 따져요.',
      typeTitles: const ['두 이등분선 사이의 길이', '변을 나눈 점과 넓이', '직사각형 접기', '〈보기〉 중점 · 접기 · 이등분선', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2QuadLv4,
      guideSource: m2QuadGuideLv4,
    ),
  ],
);
