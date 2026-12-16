/// 초5 「대응 관계」(대단원 `g5-corr`, 저장 기준 `초5-대응-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 모두 깔끔한 자연수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 대응 표 완성 · 규칙 찾기, 도형 배열 · 식탁 · 도막 같은 생활 대응, 간단한 거꾸로 구하기
/// - Lv 3 심화: 표 빈칸 두 곳 복합, 대응 관계 역산(두 번 적용 · 최소 개수), 두 양이 같아지는 때
/// - Lv 4 최상위: 두 요금제 · 두 사람 비교(대응식 비교), 규칙이 바뀌는 배열, 만나기 · 따라잡기, 다단계 역산
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_corr_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

String _rule(int k, int c) => c == 0 ? '△ = ○ × $k' : (c > 0 ? '△ = ○ × $k + $c' : '△ = ○ × $k − ${-c}');

ElemAdvancedItem g5CorrLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final k = rnd(r, 2, 7), c = rnd(r, 1, 9), s = rnd(r, 1, 4);
      final xs = [s, s + 1, s + 2, s + 3];
      final ask = rnd(r, 12, 30);
      int f(int x) => x * k + c;
      return advNum(
        '표에서 ○와 △ 사이의 대응 관계를 찾아 ○가 $ask일 때 △의 값을 구하시오.',
        f(ask),
        '○가 1씩 커질 때 △는 $k씩 커지고, ○ × $k보다 $c 커요. ${_rule(k, c)}이니 $ask × $k + $c = ${yeyo('${f(ask)}')}.',
        [for (final x in xs) '$x × $k + $c = ${f(x)}', '$ask × $k + $c = ${f(ask)}'],
        figure: ElemTableFigure(['○', for (final x in xs) '$x', '$ask'], [['△', for (final x in xs) '${f(x)}', '?']]),
      );
    case 1:
      final k = rnd(r, 2, 6), c = rnd(r, 1, 8), s = rnd(r, 1, 3);
      final xs = [s, s + 1, s + 2];
      int f(int x) => x * k + c;
      final ans = _rule(k, c);
      final wrongs = <String>[
        '△ = ○ + ${f(s) - s}',
        _rule(k + 1, c - s),
        '△ = ○ × ${k + c}',
        _rule(k, c + 1),
      ].where((w) => w != ans).toList();
      return advChoice(
        r,
        '표의 ○와 △ 사이의 대응 관계를 바르게 나타낸 식을 고르시오.',
        ans,
        wrongs,
        '○가 1씩 커질 때 △는 $k씩 커지니 ○ × ${eulReul(k)} 먼저 생각해요. ○ = $s일 때 $s × $k = ${s * k}이고 △는 ${f(s)}라서 ${eulReul(c)} 더해요.',
        [for (final x in xs) '$x × $k + $c = ${f(x)}', '${s + 1} + ${f(s) - s} != ${f(s + 1)}'],
        figure: ElemTableFigure(['○', for (final x in xs) '$x'], [['△', for (final x in xs) '${f(x)}']]),
      );
    case 2:
      final n = rnd(r, 6, 40);
      return advNum(
        '성냥개비로 정육각형을 옆으로 한 변씩 맞대어 이어 붙인다. 정육각형 1개에는 성냥개비 6개, 하나 늘 때마다 5개씩 더 든다. 정육각형을 $n개 만들 때 성냥개비는 몇 개 필요한지 구하시오.',
        5 * n + 1,
        '(성냥개비 수) = (정육각형 수) × 5 + 1이에요. $n × 5 + 1 = ${5 * n + 1}개예요.',
        ['$n × 5 + 1 = ${5 * n + 1}', '1 × 5 + 1 = 6'],
      );
    case 3:
      final n = rnd(r, 8, 40);
      final m = 3 * n + 1;
      return advNum(
        '성냥개비로 정사각형을 옆으로 한 변씩 맞대어 이어 붙인다. 정사각형 1개에 4개, 하나 늘 때마다 3개씩 더 든다. 성냥개비 $m개를 남김없이 썼다면 정사각형은 몇 개인지 구하시오.',
        n,
        '(성냥개비 수) = (정사각형 수) × 3 + 1이니 (정사각형 수) = ($m − 1) ÷ 3 = $n개예요.',
        ['($m − 1) ÷ 3 = $n', '$n × 3 + 1 = $m'],
      );
    case 4:
      final c = rnd(r, 2, 6), x = rnd(r, 6, 13);
      return advNum(
        '형은 동생보다 $c살 많다. 동생이 $x살일 때 형과 동생의 나이를 더한 값을 구하시오.',
        2 * x + c,
        '(형 나이) = (동생 나이) + $c이니 형은 ${x + c}살이에요. 두 사람 나이의 합은 $x + ${x + c} = ${yeyo('${2 * x + c}')}.',
        ['$x + ($x + $c) = ${2 * x + c}'],
      );
    case 5:
      final c = rnd(r, 5, 40), k = rnd(r, 3, 12), x = rnd(r, 4, 20);
      return advNum(
        '물통에 물이 ${c}L 들어 있다. 이 물통에 1분에 ${k}L씩 물을 더 넣는다. $x분 뒤 물통에 들어 있는 물은 몇 L인지 구하시오.',
        c + k * x,
        '(물의 양) = $c + (시간) × ${yeyo('$k')}. $c + $x × $k = ${c + k * x}L예요.',
        ['$c + $x × $k = ${c + k * x}'],
      );
    case 6:
      final k = rnd(r, 3, 9), c = rnd(r, 1, 9), x = rnd(r, 6, 30);
      final y = k * x - c;
      return advNum(
        '○와 △ 사이에 △ = ○ × $k − $c인 대응 관계가 있다. △가 $y일 때 ○의 값을 구하시오.',
        x,
        '거꾸로 생각해요. ○ × $k = $y + $c = ${y + c}이니 ○ = ${y + c} ÷ $k = ${yeyo('$x')}.',
        ['$x × $k − $c = $y', '($y + $c) ÷ $k = $x'],
      );
    case 7:
      final t = rnd(r, 2, 9), p = rnd(r, 5, 20);
      return advNum(
        '통나무를 한 번 자르는 데 $t분이 걸린다. 쉬지 않고 잘라 통나무를 $p도막으로 만들려면 몇 분이 걸리는지 구하시오.',
        (p - 1) * t,
        '(자르는 횟수) = (도막 수) − 1 = ${p - 1}번이에요. ${p - 1} × $t = ${(p - 1) * t}분이에요.',
        ['($p − 1) × $t = ${(p - 1) * t}'],
      );
    case 8:
      final n = rnd(r, 5, 30);
      return advNum(
        '사각형 식탁 1개에는 4명이 앉을 수 있다. 식탁을 한 줄로 길게 이어 붙이면 식탁이 하나 늘 때마다 앉을 수 있는 사람이 2명씩 늘어난다. 식탁 $n개를 이어 붙이면 몇 명이 앉을 수 있는지 구하시오.',
        2 * n + 2,
        '(사람 수) = (식탁 수) × 2 + 2예요. $n × 2 + 2 = ${2 * n + 2}명이에요.',
        ['$n × 2 + 2 = ${2 * n + 2}', '1 × 2 + 2 = 4'],
      );
    default:
      final k = rnd(r, 3, 8), m = rnd(r, 4, 15), c = rnd(r, 1, k * m - 1);
      return advNum(
        '사탕이 한 봉지에 $k개씩 들어 있다. 사탕을 $m봉지 사서 $c개를 먹었다. 남은 사탕은 몇 개인지 구하시오.',
        k * m - c,
        '(사탕 수) = (봉지 수) × $k이니 $m × $k = ${k * m}개예요. 먹은 $c개를 빼면 ${k * m - c}개예요.',
        ['$m × $k − $c = ${k * m - c}'],
      );
  }
}

ElemAdvancedItem g5CorrLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final k = rnd(r, 2, 7), c = rnd(r, 1, 12), s = rnd(r, 1, 5);
      int f(int x) => x * k + c;
      final xs = [s, s + 1, s + 3, s + 5];
      // 칸: (○ s, △ ?) (○ s+1, △ f) (○ ?, △ f(s+3)) (○ s+5, △ f)
      final ans = f(s) + (s + 3);
      return advNum(
        '표는 ○와 △ 사이의 대응 관계를 나타낸 것이다. ㉠과 ㉡에 알맞은 수의 합을 구하시오.',
        ans,
        '△는 ○가 1 커질 때마다 $k씩 커지고 ${yeyo(_rule(k, c))}. ㉠ = ${xs[0]} × $k + $c = ${f(s)}, ㉡은 ○ × $k + $c = ${f(s + 3)}에서 ㉡ = ${s + 3}이니 합은 ${yeyo('$ans')}.',
        ['${s + 1} × $k + $c = ${f(s + 1)}', '${s + 5} × $k + $c = ${f(s + 5)}', '$s × $k + $c + ($s + 3) = $ans', '(${f(s + 3)} − $c) ÷ $k = ${s + 3}'],
        figure: ElemTableFigure(['○', '${xs[0]}', '${xs[1]}', '㉡', '${xs[3]}'], [['△', '㉠', '${f(xs[1])}', '${f(xs[2])}', '${f(xs[3])}']]),
      );
    case 1:
      final p = rnd(r, 15, 60);
      final ans = (p - 2 + 1) ~/ 2;
      return advNum(
        '사각형 식탁 1개에는 4명이 앉고, 한 줄로 이어 붙이면 식탁이 하나 늘 때마다 2명씩 더 앉을 수 있다. $p명이 모두 앉으려면 식탁을 적어도 몇 개 이어 붙여야 하는지 구하시오.',
        ans,
        '(사람 수) = (식탁 수) × 2 + 2예요. 식탁 ${ans - 1}개면 ${(ans - 1) * 2 + 2}명, $ans개면 ${ans * 2 + 2}명이 앉으니 적어도 $ans개예요.',
        ['$ans × 2 + 2 >= $p', '($ans − 1) × 2 + 2 < $p'],
      );
    case 2:
      final n = rnd(r, 5, 30), s = rnd(r, 2, 6);
      final per = (2 * n + 2) * s;
      return advNum(
        '한 변이 ${s}cm인 정사각형 종이를 한 줄로 겹치지 않게 이어 붙였더니 전체 도형의 둘레가 ${per}cm가 되었다. 정사각형 종이는 몇 장인지 구하시오.',
        n,
        '정사각형이 ○장이면 둘레는 (○ × 2 + 2) × ${yeyo('$s')}. ○ × 2 + 2 = $per ÷ $s = ${2 * n + 2}이니 ○ = ${yeyo('$n')}.',
        ['($n × 2 + 2) × $s = $per'],
      );
    case 3:
      final p = rnd(r, 2, 6), d = rnd(r, 1, 5), t = rnd(r, 3, 15);
      final q = p + d, a = d * t;
      return advNum(
        '물통 ㉮에는 물이 ${a}L 들어 있고 물통 ㉯는 비어 있다. 두 물통에 동시에 물을 넣는데 ㉮에는 1분에 ${p}L씩, ㉯에는 1분에 ${q}L씩 넣는다. 두 물통의 물의 양이 같아지는 것은 몇 분 뒤인지 구하시오.',
        t,
        '1분마다 ㉯가 ㉮보다 $q − $p = ${d}L씩 더 늘어나요. 처음 차이 ${a}L가 없어지려면 $a ÷ $d = $t분이 걸려요.',
        ['$a + $p × $t = $q × $t'],
      );
    case 4:
      final n = rnd(r, 5, 25);
      final m = 5 * n + 2;
      return advNum(
        '성냥개비로 정사각형을 위아래 2줄로 붙여 가로로 늘여 간다. 한 칸(위아래 정사각형 2개)이면 성냥개비 7개, 한 칸 늘 때마다 5개씩 더 든다. 성냥개비 $m개를 남김없이 썼다면 정사각형은 모두 몇 개인지 구하시오.',
        2 * n,
        '(성냥개비 수) = (칸 수) × 5 + 2이니 칸 수는 ($m − 2) ÷ 5 = ${yeyo('$n')}. 한 칸에 정사각형이 2개라 $n × 2 = ${2 * n}개예요.',
        ['($m − 2) ÷ 5 × 2 = ${2 * n}', '1 × 5 + 2 = 7'],
      );
    case 5:
      final d = pick(r, const [5, 6, 8, 10, 12, 15]), k = rnd(r, 8, 30);
      final l = d * k;
      return advNum(
        '길이가 ${l}m인 길의 양쪽에 처음부터 끝까지 ${d}m 간격으로 가로수를 심으려고 한다. 길의 처음과 끝에도 심을 때 가로수는 모두 몇 그루 필요한지 구하시오.',
        2 * (k + 1),
        '한쪽에 (간격 수) + 1 = $l ÷ $d + 1 = ${k + 1}그루이고, 양쪽이니 × 2 = ${2 * (k + 1)}그루예요.',
        ['($l ÷ $d + 1) × 2 = ${2 * (k + 1)}'],
      );
    case 6:
      final d = pick(r, const [4, 5, 6, 8, 10]), k = rnd(r, 8, 30), c = rnd(r, 2, 3);
      final l = d * k;
      return advNum(
        '둘레가 ${l}m인 원 모양 호수 둘레에 ${d}m 간격으로 가로등을 세우고, 가로등과 가로등 사이마다 의자를 $c개씩 놓으려고 한다. 의자는 모두 몇 개 필요한지 구하시오.',
        k * c,
        '원 모양이라 가로등 수와 간격 수가 같아요. 간격은 $l ÷ $d = $k곳이니 의자는 $k × $c = ${k * c}개예요.',
        ['$l ÷ $d × $c = ${k * c}'],
      );
    case 7:
      final w = rnd(r, 30, 90) * 10, p = rnd(r, 40, 70), n = rnd(r, 3, 12);
      final total = w + p * n;
      return advNum(
        '빈 엘리베이터의 무게는 ${w}kg이다. 몸무게가 ${p}kg인 사람이 한 명씩 탈 때마다 무게가 늘어나 전체 무게가 ${total}kg이 되었다. 엘리베이터에 탄 사람은 몇 명인지 구하시오.',
        n,
        '(전체 무게) = $w + (사람 수) × ${yeyo('$p')}. ($total − $w) ÷ $p = $n명이에요.',
        ['($total − $w) ÷ $p = $n'],
      );
    case 8:
      final k = rnd(r, 2, 4), c = rnd(r, 1, 6), x = rnd(r, 2, 9);
      final m = x * k + c, y = m * k + c;
      return advNum(
        '어떤 수를 넣으면 「$k배 한 다음 ${eulReul(c)} 더한 수」가 나오는 상자가 있다. 어떤 수를 넣어 나온 수를 다시 이 상자에 넣었더니 ${iGa(y)} 나왔다. 처음 넣은 수를 구하시오.',
        x,
        '거꾸로 풀어요. 두 번째로 넣은 수는 ($y − $c) ÷ $k = ${yeyo('$m')}. 처음 넣은 수는 ($m − $c) ÷ $k = ${yeyo('$x')}.',
        ['$x × $k + $c = $m', '$m × $k + $c = $y'],
      );
    default:
      final k = rnd(r, 2, 6), c = rnd(r, 3, 15), x = rnd(r, 4, 20);
      final tri = x * k, dia = tri + c;
      return advNum(
        '세 양 ○, △, ◇ 사이에 △ = ○ × $k, ◇ = △ + $c인 대응 관계가 있다. ◇가 $dia일 때 ○의 값을 구하시오.',
        x,
        '◇ = △ + $c에서 △ = $dia − $c = ${yeyo('$tri')}. △ = ○ × $k에서 ○ = $tri ÷ $k = ${yeyo('$x')}.',
        ['$x × $k + $c = $dia'],
      );
  }
}

ElemAdvancedItem g5CorrLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 1, 5) * 1000, b = a + rnd(r, 2, 10) * 1000;
        final p = rnd(r, 5, 20) * 10, q = p - rnd(r, 1, 8) * 10;
        if (q <= 0) continue;
        // b + q t < a + p t ⇔ t > (b − a) / (p − q)
        final ans = (b - a) ~/ (p - q) + 1;
        if (ans > 300) continue;
        return advNum(
          '휴대 전화 요금제 ㉮는 기본요금 $a원에 1분마다 $p원, 요금제 ㉯는 기본요금 $b원에 1분마다 $q원이다. 통화 시간이 적어도 몇 분이어야 요금제 ㉯가 ㉮보다 싸지는지 구하시오.',
          ans,
          '1분마다 ㉯가 $p − $q = ${p - q}원씩 덜 내요. 기본요금 차이 ${b - a}원을 넘어서야 하니 ${b - a} ÷ ${p - q}보다 큰 가장 작은 자연수 $ans분이에요.',
          ['$b + $q × $ans < $a + $p × $ans', '$b + $q × ($ans − 1) >= $a + $p × ($ans − 1)'],
        );
      }
      return g5CorrLv4(r, 1);
    case 1:
      final n = rnd(r, 3, 12);
      return advNum(
        '성냥개비로 가로 $n칸, 세로 $n칸인 정사각형 격자 모양을 만들려고 한다. 가로 1칸, 세로 1칸이면 4개, 가로 2칸, 세로 2칸이면 12개가 든다. 성냥개비는 모두 몇 개 필요한지 구하시오.',
        2 * n * (n + 1),
        '가로로 놓이는 성냥개비는 한 줄에 $n개씩 ${n + 1}줄, 세로로 놓이는 것도 $n개씩 ${n + 1}줄이에요. $n × ${n + 1} × 2 = ${2 * n * (n + 1)}개예요.',
        ['2 × $n × ($n + 1) = ${2 * n * (n + 1)}', '2 × 1 × 2 = 4', '2 × 2 × 3 = 12'],
      );
    case 2:
      final n = rnd(r, 5, 20);
      final m = 4 * n - 4;
      return advNum(
        '바둑돌을 빈틈없이 정사각형 모양으로 늘어놓았더니 가장 바깥쪽 둘레에 놓인 바둑돌이 $m개였다. 정사각형 모양으로 놓인 바둑돌은 모두 몇 개인지 구하시오.',
        n * n,
        '한 변에 놓인 바둑돌이 ○개면 둘레의 바둑돌은 ○ × 4 − 4개예요. ($m + 4) ÷ 4 = $n개씩이니 전체는 $n × $n = ${n * n}개예요.',
        ['$n × 4 − 4 = $m', '$n × $n = ${n * n}'],
      );
    case 3:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 5, 12), b = rnd(r, 20, 80), c = rnd(r, 1, a - 2);
        // a × d > b + c × d 인 가장 작은 d
        final ans = b ~/ (a - c) + 1;
        if (ans > 40) continue;
        return advNum(
          '형은 우표가 한 장도 없고 동생은 $b장 가지고 있다. 오늘부터 형은 하루에 $a장씩, 동생은 하루에 $c장씩 모은다. 형의 우표가 동생보다 처음으로 많아지는 것은 며칠째인지 구하시오.',
          ans,
          '하루에 형이 $a − $c = ${a - c}장씩 따라잡아요. 차이 $b장을 넘어서야 하니 $b ÷ ${a - c}보다 큰 가장 작은 자연수 $ans일째예요.',
          ['$a × $ans > $b + $c × $ans', '$a × ($ans − 1) <= $b + $c × ($ans − 1)'],
        );
      }
      return g5CorrLv4(r, 2);
    case 4:
      final k = rnd(r, 3, 15);
      return advNum(
        '성냥개비로 계단 모양을 만든다. 1층 계단은 정사각형 1개로 성냥개비 4개, 2층 계단은 정사각형 3개로 10개, 3층 계단은 정사각형 6개로 18개가 든다. $k층 계단을 만들 때 성냥개비는 몇 개 필요한지 구하시오.',
        k * (k + 3),
        '4, 10, 18…은 6, 8, 10…씩 늘어나요. (층수) × (층수 + 3)으로 쓰면 1 × 4, 2 × 5, 3 × 6이 맞으니 $k × ${k + 3} = ${k * (k + 3)}개예요.',
        ['$k × ($k + 3) = ${k * (k + 3)}', '1 × 4 = 4', '2 × 5 = 10', '3 × 6 = 18'],
      );
    case 5:
      final a = rnd(r, 50, 90), b = rnd(r, 40, 80), t = rnd(r, 4, 20);
      final dd = (a + b) * t;
      final diff = (a - b).abs();
      if (diff == 0) return g5CorrLv4(r, i + 1);
      final faster = a > b ? '지호' : '수아';
      return advNum(
        '거리가 ${dd}m 떨어진 두 곳에서 지호와 수아가 서로를 향해 동시에 출발했다. 지호는 1분에 ${a}m, 수아는 1분에 ${b}m씩 걷는다. 두 사람이 만날 때까지 걸은 거리의 차는 몇 m인지 구하시오.',
        diff * t,
        '1분마다 두 사람 사이가 $a + $b = ${a + b}m씩 줄어 $dd ÷ ${a + b} = $t분 뒤에 만나요. ${iGa(faster)} 1분에 ${diff}m씩 더 걸으니 $diff × $t = ${diff * t}m 더 걸었어요.',
        ['$dd ÷ ($a + $b) = $t', '${max(a, b)} × $t − ${min(a, b)} × $t = ${diff * t}'],
      );
    case 6:
      final a = rnd(r, 40, 70), d = rnd(r, 5, 25), t = rnd(r, 4, 20);
      final b = a + d, gap = d * t;
      return advNum(
        '형이 집에서 출발한 뒤 형보다 ${gap}m 뒤에서 동생이 같은 방향으로 자전거를 타고 동시에 출발했다. 형은 1분에 ${a}m, 동생은 1분에 ${b}m씩 간다. 동생이 형을 따라잡는 것은 몇 분 뒤인지 구하시오.',
        t,
        '1분마다 동생이 $b − $a = ${d}m씩 따라잡아요. 처음 차이 ${gap}m를 따라잡으려면 $gap ÷ $d = $t분이 걸려요.',
        ['$gap + $a × $t = $b × $t'],
      );
    case 7:
      final k = rnd(r, 2, 5), c = rnd(r, 1, 9), m = rnd(r, 2, 4), e = rnd(r, 1, 9), x = rnd(r, 3, 15);
      final tri = x * k + c, dia = tri * m - e;
      if (dia <= 0) return g5CorrLv4(r, i + 10);
      return advNum(
        '세 양 ○, △, ◇ 사이에 △ = ○ × $k + $c, ◇ = △ × $m − $e인 대응 관계가 있다. ◇가 $dia일 때 ○의 값을 구하시오.',
        x,
        '거꾸로 풀어요. △ = ($dia + $e) ÷ $m = ${yeyo('$tri')}. ○ = ($tri − $c) ÷ $k = ${yeyo('$x')}.',
        ['($x × $k + $c) × $m − $e = $dia'],
      );
    case 8:
      for (var t = 0; t < 400; t++) {
        final p = rnd(r, 3, 6), q = rnd(r, 1, p - 1), tm = rnd(r, 3, 12);
        final l2 = rnd(r, 20, 40), l1 = l2 + (p - q) * tm;
        final left = l1 - p * tm;
        if (left <= 0) continue;
        return advNum(
          '길이가 ${l1}cm인 양초 ㉮는 1분에 ${p}cm씩, 길이가 ${l2}cm인 양초 ㉯는 1분에 ${q}cm씩 탄다. 두 양초에 동시에 불을 붙였을 때, 두 양초의 길이가 같아지는 순간 양초 ㉮의 길이는 몇 cm인지 구하시오.',
          left,
          '1분마다 ㉮가 $p − $q = ${p - q}cm씩 더 짧아져요. 처음 차이 ${l1 - l2}cm가 없어지는 것은 ${l1 - l2} ÷ ${p - q} = $tm분 뒤이고, 그때 ㉮는 $l1 − $p × $tm = ${left}cm예요.',
          ['$l1 − $p × $tm = $l2 − $q × $tm', '$l1 − $p × $tm = $left'],
        );
      }
      return g5CorrLv4(r, 6);
    default:
      final p = rnd(r, 20, 70);
      final sq = _cdiv(p - 2, 2), hx = _cdiv(p - 2, 4);
      return advNum(
        '사각형 식탁은 한 줄로 이어 붙이면 (식탁 수) × 2 + 2명, 육각형 식탁은 한 줄로 이어 붙이면 (식탁 수) × 4 + 2명이 앉을 수 있다. $p명이 모두 앉으려면 육각형 식탁은 사각형 식탁보다 적어도 몇 개 적게 필요한지 구하시오.',
        sq - hx,
        '사각형 식탁은 적어도 $sq개(${sq * 2 + 2}명), 육각형 식탁은 적어도 $hx개(${hx * 4 + 2}명)가 필요해요. $sq − $hx = ${sq - hx}개 적어요.',
        ['cdiv($p − 2, 2) − cdiv($p − 2, 4) = ${sq - hx}'],
      );
  }
}

int _cdiv(int a, int b) => (a + b - 1) ~/ b;

final ElemAdvancedLadder g5CorrLadder = ElemAdvancedLadder(
  unitId: 'g5-corr',
  treeId: '초5-대응-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '대응 표 완성 · 규칙 찾기 · 생활 속 대응',
      summary: '표에서 규칙을 찾아 식으로 쓰고, 도형 배열 · 식탁 · 도막 같은 생활 속 대응을 풀어요.',
      typeTitles: const ['대응 표 완성 · 규칙 찾기', '도형 배열 · 생활 속 대응', '간단히 거꾸로 구하기'],
      seconds: 50,
      gen: g5CorrLv2,
      guideSource: g5CorrGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '표 빈칸 복합 · 대응 역산 · 같아지는 때',
      summary: '빈칸이 여러 곳인 표를 채우고, 두 번 적용된 대응을 거꾸로 풀고, 두 양이 같아지는 때를 구해요.',
      typeTitles: const ['표 빈칸 복합', '대응 관계 역산 · 최소 개수', '두 양이 같아지는 때'],
      seconds: 80,
      gen: g5CorrLv3,
      guideSource: g5CorrGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '두 대응식 비교 · 규칙 변화 · 다단계 역산',
      summary: '두 요금제 · 두 사람처럼 대응식 두 개를 비교하고, 규칙이 바뀌는 배열과 여러 단계 역산에 도전해요.',
      typeTitles: const ['두 대응식 비교', '규칙이 바뀌는 배열', '만나기 · 따라잡기 · 다단계 역산'],
      seconds: 100,
      gen: g5CorrLv4,
      guideSource: g5CorrGuideLv4,
    ),
  ],
);
