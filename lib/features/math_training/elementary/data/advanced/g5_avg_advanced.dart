/// 초5 「평균과 가능성」(대단원 `g5-avg`, 저장 기준 `초5-평균-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 평균 답은 모두 깔끔한 자연수이고, 가능성은 말(불가능하다~확실하다)
/// 이나 수(0, 1/2, 1)로 고른다. 검증식을 함께 낸다.
/// - Lv 2 응용: 평균으로 합계 · 빠진 값 구하기, 표의 평균, 평균 비교, 새 자료를 더한 평균, 가능성을 말 · 수로
/// - Lv 3 심화: 한 명이 빠지거나 더해질 때의 평균 변화, 목표 평균에 필요한 점수, 잘못 본 자료, 세 수 · 두 수의 평균
/// - Lv 4 최상위: 두 집단의 가중평균 · 역산, 목표 평균까지 필요한 횟수, 놀이의 공정성 비교, 옮겨서 고르게 하기, 평균의 최대
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_avg_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _names = ['민지', '준호', '서연', '도윤', '하은', '지우', '예준', '수아'];
const _words = ['불가능하다', '~아닐 것 같다', '반반이다', '~일 것 같다', '확실하다'];

/// 평균이 [avg]인 자연수 [n]개(서로 다르게, [lo]~[hi]).
List<int> _withAvg(Random r, int n, int avg, int lo, int hi) {
  while (true) {
    final xs = [for (var k = 0; k < n - 1; k++) rnd(r, max(lo, avg - 15), min(hi, avg + 15))];
    final last = avg * n - xs.fold<int>(0, (a, b) => a + b);
    if (last >= lo && last <= hi && !xs.contains(last) && xs.toSet().length == xs.length) return [...xs, last];
  }
}

String _sum(List<int> xs) => xs.join(' + ');

/// 주머니 속 빨간 공 [red]개, 전체 [all]개일 때 빨간 공을 꺼낼 가능성(말).
String _word(int red, int all) => red == 0
    ? '불가능하다'
    : red == all
        ? '확실하다'
        : red * 2 == all
            ? '반반이다'
            : red * 2 > all
                ? '~일 것 같다'
                : '~아닐 것 같다';

ElemAdvancedItem g5AvgLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 3, 6), avg = rnd(r, 70, 90), x = rnd(r, 60, 100);
      final total = avg * n + x;
      if (total % (n + 1) != 0) return g5AvgLv2(r, i + 10);
      return advNum('수학 시험 $n번의 평균 점수가 $avg점이었다. 다음 시험에서 $x점을 받았다면, ${n + 1}번의 평균 점수는 몇 점인지 구하시오.', total ~/ (n + 1),
          '지금까지 점수의 합은 $avg × $n = ${avg * n}점이에요. $x점을 더하면 $total점이고, ${n + 1}번으로 나누면 ${total ~/ (n + 1)}점이에요.',
          ['($avg × $n + $x) ÷ ${n + 1} = ${total ~/ (n + 1)}']);
    case 1:
      final n = rnd(r, 4, 6), avg = rnd(r, 20, 60);
      final xs = _withAvg(r, n, avg, 5, 99)..shuffle(r);
      final k = r.nextInt(n);
      final shown = [for (var j = 0; j < n; j++) j == k ? '□' : '${xs[j]}'];
      return advNum('${shown.join(', ')}의 평균이 $avg이다. □ 안에 알맞은 수를 구하시오.', xs[k],
          '자료의 합은 (평균) × (자료의 수) = $avg × $n = ${yeyo('${avg * n}')}. □ = ${avg * n} − (${_sum([for (var j = 0; j < n; j++) if (j != k) xs[j]])}) = ${yeyo('${xs[k]}')}.',
          ['$avg × $n − (${_sum([for (var j = 0; j < n; j++) if (j != k) xs[j]])}) = ${xs[k]}']);
    case 2:
      final n = rnd(r, 4, 5), avg = rnd(r, 60, 140);
      final xs = _withAvg(r, n, avg, 30, 200);
      final names = (List.of(_names)..shuffle(r)).take(n).toList();
      return advNum('표는 친구들의 줄넘기 기록이다. 기록의 평균은 몇 번인지 구하시오.', avg,
          '기록을 모두 더하면 ${_sum(xs)} = ${avg * n}번이에요. 사람 수 $n으로 나누면 $avg번이에요.', ['(${_sum(xs)}) ÷ $n = $avg'],
          figure: ElemTableFigure(['이름', ...names], [['기록(번)', ...xs.map((x) => '$x')]]));
    case 3:
      for (var t = 0; t < 50; t++) {
        final n1 = rnd(r, 3, 5), n2 = rnd(r, 3, 5), a1 = rnd(r, 10, 30), a2 = rnd(r, 10, 30);
        if (a1 == a2) continue;
        final s1 = a1 * n1, s2 = a2 * n2;
        final ans = a1 > a2 ? '가 모둠' : '나 모둠';
        return advChoice(r, '가 모둠 $n1명이 모은 빈 병은 모두 $s1개, 나 모둠 $n2명이 모은 빈 병은 모두 $s2개이다. 한 사람이 모은 빈 병의 수의 평균이 더 많은 모둠을 고르시오.', ans,
            [a1 > a2 ? '나 모둠' : '가 모둠', '두 모둠이 같다'],
            '가 모둠은 $s1 ÷ $n1 = $a1개, 나 모둠은 $s2 ÷ $n2 = $a2개예요. 전체 개수가 아니라 평균으로 비교해야 해요. 평균이 더 많은 것은 ${yeyo(ans)}.',
            ['$s1 ÷ $n1 = $a1', '$s2 ÷ $n2 = $a2', a1 > a2 ? '$a1 > $a2' : '$a2 > $a1']);
      }
      return g5AvgLv2(r, 0);
    case 4:
      final k = rnd(r, 2, 12);
      final evs = [
        ('흰 공 $k개만 들어 있는 주머니에서 공 1개를 꺼낼 때 흰 공일 가능성', '1', '$k ÷ $k = 1'),
        ('흰 공 $k개와 검은 공 $k개가 들어 있는 주머니에서 공 1개를 꺼낼 때 검은 공일 가능성', '1/2', '$k ÷ ($k + $k) = 1/2'),
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 7 이상의 눈이 나올 가능성', '0', '0 = 0'),
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 짝수의 눈이 나올 가능성', '1/2', '3 ÷ 6 = 1/2'),
        ('1부터 ${2 * k}까지의 수 카드 중 한 장을 뽑을 때 홀수가 나올 가능성', '1/2', '$k ÷ ${2 * k} = 1/2'),
        ('1부터 ${k + 2}까지의 수 카드 중 한 장을 뽑을 때 ${k + 2} 이하의 수가 나올 가능성', '1', '${k + 2} ÷ ${k + 2} = 1'),
      ];
      final (e, ans, f) = evs[r.nextInt(evs.length)];
      return advChoice(r, '${eulReul(e)} 수로 나타내면 무엇인지 고르시오.', ans, [for (final w in const ['0', '1/2', '1']) if (w != ans) w],
          ans == '1' ? '반드시 일어나니 확실하다, 수로 1이에요.' : ans == '0' ? '절대 일어나지 않으니 불가능하다, 수로 0이에요.' : '일어날 경우와 일어나지 않을 경우가 같아 반반이다, 수로 1/2이에요.',
          [f]);
    case 5:
      final n = rnd(r, 3, 5), target = rnd(r, 80, 90);
      final xs = [for (var k = 0; k < n; k++) rnd(r, target - 12, target + 8)];
      final need = target * (n + 1) - xs.fold<int>(0, (a, b) => a + b);
      if (need < 0 || need > 100) return g5AvgLv2(r, i + 10);
      return advNum('지금까지 본 단원평가 점수는 ${xs.join('점, ')}점이다. 다음 단원평가까지 ${n + 1}번의 평균이 $target점 이상이 되려면, 다음 단원평가에서 적어도 몇 점을 받아야 하는지 구하시오.', need,
          '${n + 1}번의 합이 $target × ${n + 1} = ${target * (n + 1)}점 이상이어야 해요. 지금까지의 합은 ${xs.fold<int>(0, (a, b) => a + b)}점이니 적어도 $need점이 필요해요.',
          ['$target × ${n + 1} − (${_sum(xs)}) = $need']);
    case 6:
      final avg = rnd(r, 15, 60);
      return advNum('일주일 동안 매일 책을 읽었더니 하루에 평균 $avg쪽을 읽은 셈이었다. 일주일 동안 읽은 책은 모두 몇 쪽인지 구하시오.', avg * 7,
          '(합계) = (평균) × (날수)예요. $avg × 7 = ${avg * 7}쪽이에요.', ['$avg × 7 = ${avg * 7}']);
    case 7:
      final n = rnd(r, 3, 6), avg = rnd(r, 135, 150), x = rnd(r, 130, 160);
      final total = avg * n + x;
      if (total % (n + 1) != 0) return g5AvgLv2(r, i + 10);
      return advNum('모둠 학생 $n명의 키의 평균이 ${avg}cm이다. 키가 ${x}cm인 학생이 모둠에 새로 들어왔을 때, 모둠 학생 키의 평균은 몇 cm인지 구하시오.', total ~/ (n + 1),
          '$n명의 키의 합은 $avg × $n = ${avg * n}cm예요. 새 학생을 더하면 ${total}cm, ${n + 1}명으로 나누면 ${total ~/ (n + 1)}cm예요.',
          ['($avg × $n + $x) ÷ ${n + 1} = ${total ~/ (n + 1)}']);
    case 8:
      final all = rnd(r, 4, 12), red = r.nextInt(all + 1);
      final ans = _word(red, all);
      return advChoice(r, '주머니에 빨간 공 $red개와 파란 공 ${all - red}개가 들어 있다. 공 1개를 꺼낼 때 빨간 공일 가능성을 말로 나타내면 무엇인지 고르시오.', ans,
          [for (final w in _words) if (w != ans) w].take(3),
          '전체 $all개 중 빨간 공이 $red개예요. ${red == 0 ? '빨간 공이 없으니' : red == all ? '모두 빨간 공이니' : red * 2 == all ? '빨간 공이 딱 절반이니' : red * 2 > all ? '빨간 공이 절반보다 많으니' : '빨간 공이 절반보다 적으니'} 「$ans」예요.',
          [red == 0 ? '$red = 0' : red == all ? '$red = $all' : red * 2 == all ? '$red × 2 = $all' : red * 2 > all ? '$red × 2 > $all' : '$red × 2 < $all']);
    default:
      final avg = rnd(r, 20, 50);
      final xs = _withAvg(r, 3, avg, 5, 99);
      return advNum('세 모둠이 딴 사과가 각각 ${xs.join('개, ')}개이다. 사과를 세 모둠에 똑같이 나누면 한 모둠은 몇 개씩 가지게 되는지 구하시오.', avg,
          '똑같이 나눈 수가 평균이에요. (${_sum(xs)}) ÷ 3 = $avg개예요.', ['(${_sum(xs)}) ÷ 3 = $avg']);
  }
}

ElemAdvancedItem g5AvgLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 4, 7), avg = rnd(r, 60, 85), up = rnd(r, 1, 4);
      final x = avg * n - (avg + up) * (n - 1);
      if (x < 0) return g5AvgLv3(r, i + 10);
      return advNum('학생 $n명의 점수의 평균이 $avg점이었다. 이 중 한 명이 빠졌더니 남은 학생들의 평균이 ${avg + up}점이 되었다. 빠진 학생의 점수는 몇 점인지 구하시오.', x,
          '$n명의 합은 $avg × $n = ${avg * n}점, 남은 ${n - 1}명의 합은 ${avg + up} × ${n - 1} = ${(avg + up) * (n - 1)}점이에요. 빠진 학생은 ${avg * n} − ${(avg + up) * (n - 1)} = $x점이에요.',
          ['$avg × $n − ${avg + up} × ${n - 1} = $x']);
    case 1:
      final n = rnd(r, 3, 6), avg = rnd(r, 70, 85), up = rnd(r, 2, 4);
      final need = (avg + up) * (n + 1) - avg * n;
      if (need > 100) return g5AvgLv3(r, i + 10);
      return advNum('국어 시험 $n번의 평균이 $avg점이다. 다음 시험을 보고 나서 평균을 $up점 올리려면 다음 시험에서 몇 점을 받아야 하는지 구하시오.', need,
          '${n + 1}번의 평균이 ${avg + up}점이 되려면 합이 ${avg + up} × ${n + 1} = ${(avg + up) * (n + 1)}점이어야 해요. 지금 합은 ${avg * n}점이니 $need점이 필요해요.',
          ['${avg + up} × ${n + 1} − $avg × $n = $need']);
    case 2:
      final n = rnd(r, 4, 6), avg = rnd(r, 60, 80), d = rnd(r, 1, 3) * n;
      final wrong = rnd(r, 50, 90), right = wrong + d;
      if (right > 100) return g5AvgLv3(r, i + 10);
      return advNum('학생 $n명의 점수의 평균을 $avg점으로 계산했는데, 한 학생의 점수 $right점을 $wrong점으로 잘못 보고 계산한 것이었다. 바르게 계산한 평균은 몇 점인지 구하시오.', avg + d ~/ n,
          '잘못 계산한 합은 $avg × $n = ${avg * n}점이에요. 바른 합은 ${avg * n} + ($right − $wrong) = ${avg * n + d}점이니 평균은 ${avg * n + d} ÷ $n = ${avg + d ~/ n}점이에요.',
          ['($avg × $n + $right − $wrong) ÷ $n = ${avg + d ~/ n}']);
    case 3:
      final n = rnd(r, 8, 15), a = rnd(r, 60, 90), b = rnd(r, 60, 90);
      if ((a + b).isOdd || a == b) return g5AvgLv3(r, i + 10);
      return advNum('남학생 $n명의 평균 점수는 $a점, 여학생 $n명의 평균 점수는 $b점이다. 반 전체 학생의 평균 점수는 몇 점인지 구하시오.', (a + b) ~/ 2,
          '전체 합은 $a × $n + $b × $n = ${(a + b) * n}점, 학생 수는 ${2 * n}명이에요. ${(a + b) * n} ÷ ${2 * n} = ${(a + b) ~/ 2}점이에요. 두 모둠의 사람 수가 같으면 두 평균의 가운데 값이 돼요.',
          ['($a × $n + $b × $n) ÷ ${2 * n} = ${(a + b) ~/ 2}']);
    case 4:
      final n = rnd(r, 4, 6), avg = rnd(r, 30, 60), dn = rnd(r, 1, 3);
      final big = avg * n - (avg - dn) * (n - 1);
      return advNum('수 $n개의 평균이 $avg이고, 이 중 가장 큰 수를 빼면 남은 수들의 평균이 ${avg - dn}이다. 가장 큰 수를 구하시오.', big,
          '$n개의 합은 $avg × $n = ${avg * n}, 남은 ${n - 1}개의 합은 ${avg - dn} × ${n - 1} = ${yeyo('${(avg - dn) * (n - 1)}')}. 가장 큰 수는 ${avg * n} − ${(avg - dn) * (n - 1)} = ${yeyo('$big')}.',
          ['$avg × $n − ${avg - dn} × ${n - 1} = $big']);
    case 5:
      final n = 5, avg = rnd(r, 60, 120);
      final xs = _withAvg(r, n, avg, 20, 200);
      final names = (List.of(_names)..shuffle(r)).take(n).toList();
      final k = r.nextInt(n);
      final hi = xs.reduce(max), lo = xs.reduce(min);
      return advNum('표는 친구들의 윗몸 말아 올리기 기록이고, 기록의 평균은 $avg번이다. 기록이 가장 많은 친구와 가장 적은 친구의 기록의 차는 몇 번인지 구하시오.', hi - lo,
          '${names[k]}의 기록은 $avg × $n − (${_sum([for (var j = 0; j < n; j++) if (j != k) xs[j]])}) = ${xs[k]}번이에요. 가장 많은 기록은 $hi번, 가장 적은 기록은 $lo번이니 차는 ${hi - lo}번이에요.',
          ['$avg × $n − (${_sum([for (var j = 0; j < n; j++) if (j != k) xs[j]])}) = ${xs[k]}', '$hi − $lo = ${hi - lo}'],
          figure: ElemTableFigure(['이름', ...names], [['기록(번)', for (var j = 0; j < n; j++) j == k ? '?' : '${xs[j]}']]));
    case 6:
      final evs = [
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 3의 배수의 눈이 나올 가능성', '~아닐 것 같다', 'cntmul(1, 6, 3) × 2 < 6'),
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 2 이상의 눈이 나올 가능성', '~일 것 같다', '5 × 2 > 6'),
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 4 이하의 눈이 나올 가능성', '~일 것 같다', '4 × 2 > 6'),
        ('1부터 6까지의 눈이 있는 주사위를 1번 굴릴 때 소수(2, 3, 5)의 눈이 나올 가능성', '반반이다', '3 × 2 = 6'),
        ('동전 2개를 동시에 던질 때 두 개 모두 그림 면이 나올 가능성', '~아닐 것 같다', '1 × 2 < 4'),
        ('1부터 10까지의 수 카드 중 한 장을 뽑을 때 10의 약수가 나올 가능성', '~아닐 것 같다', 'ndiv(10) × 2 < 10'),
        ('1부터 10까지의 수 카드 중 한 장을 뽑을 때 3 이상의 수가 나올 가능성', '~일 것 같다', '8 × 2 > 10'),
        ('1부터 8까지의 수 카드 중 한 장을 뽑을 때 8의 약수가 나올 가능성', '반반이다', 'ndiv(8) × 2 = 8'),
      ];
      final (e, ans, f) = evs[r.nextInt(evs.length)];
      return advChoice(r, '${eulReul(e)} 말로 나타내면 무엇인지 고르시오.', ans, [for (final w in _words) if (w != ans) w].take(3),
          '일어날 수 있는 경우를 모두 세고, 그중 원하는 경우가 절반보다 많은지, 같은지, 적은지 비교해요. 그래서 「$ans」예요.', [f]);
    case 7:
      final n = rnd(r, 3, 6), a = rnd(r, 2, 4) * 10 + rnd(r, 0, 9), b = a + rnd(r, 1, 4);
      final need = b * (n + 1) - a * n;
      return advNum('$n일 동안 하루에 평균 $a분씩 운동했다. ${n + 1}일 동안의 평균 운동 시간을 $b분으로 하려면 ${n + 1}일째에는 몇 분 동안 운동해야 하는지 구하시오.', need,
          '${n + 1}일 동안의 합이 $b × ${n + 1} = ${b * (n + 1)}분이어야 해요. 지금까지의 합은 $a × $n = ${a * n}분이니 $need분이 필요해요.',
          ['$b × ${n + 1} − $a × $n = $need']);
    case 8:
      final m = rnd(r, 20, 60), nn = rnd(r, 15, 60);
      final c = 3 * m - 2 * nn;
      if (c <= 0) return g5AvgLv3(r, i + 10);
      return advNum('세 수 ㄱ, ㄴ, ㄷ의 평균은 $m이고, ㄱ과 ㄴ의 평균은 $nn이다. ㄷ을 구하시오.', c,
          '세 수의 합은 $m × 3 = ${3 * m}, ㄱ과 ㄴ의 합은 $nn × 2 = ${yeyo('${2 * nn}')}. ㄷ = ${3 * m} − ${2 * nn} = ${yeyo('$c')}.', ['$m × 3 − $nn × 2 = $c']);
    default:
      final n = 5, avg = rnd(r, 80, 150);
      final xs = _withAvg(r, n, avg, 40, 220);
      final names = (List.of(_names)..shuffle(r)).take(n).toList();
      final above = xs.where((x) => x > avg).length;
      return advNum('표는 친구들의 줄넘기 기록이다. 기록이 평균보다 많은 친구는 몇 명인지 구하시오.', above,
          '평균은 (${_sum(xs)}) ÷ 5 = $avg번이에요. 이보다 많은 기록은 ${euro(xs.where((x) => x > avg).join(', '))} $above명이에요.',
          ['(${_sum(xs)}) ÷ 5 = $avg', for (final x in xs) x > avg ? '$x > $avg' : '$x <= $avg', '${xs.map((x) => x > avg ? '1' : '0').join(' + ')} = $above'],
          figure: ElemTableFigure(['이름', ...names], [['기록(번)', ...xs.map((x) => '$x')]]));
  }
}

ElemAdvancedItem g5AvgLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 200; t++) {
        final n1 = rnd(r, 10, 30), n2 = rnd(r, 10, 30), a1 = rnd(r, 60, 90), a2 = rnd(r, 60, 90);
        if (n1 == n2 || a1 == a2) continue;
        final s = a1 * n1 + a2 * n2;
        if (s % (n1 + n2) != 0) continue;
        return advNum('1반 학생 $n1명의 평균 점수는 $a1점이고, 2반 학생 $n2명의 평균 점수는 $a2점이다. 두 반 전체 학생의 평균 점수는 몇 점인지 구하시오.', s ~/ (n1 + n2),
            '두 평균을 그냥 더해 2로 나누면 안 돼요. 1반 합 $a1 × $n1 = ${a1 * n1}점, 2반 합 $a2 × $n2 = ${a2 * n2}점이니 전체 평균은 $s ÷ ${n1 + n2} = ${s ~/ (n1 + n2)}점이에요.',
            ['($a1 × $n1 + $a2 × $n2) ÷ ($n1 + $n2) = ${s ~/ (n1 + n2)}']);
      }
      return g5AvgLv4(r, 1);
    case 1:
      for (var t = 0; t < 200; t++) {
        final n1 = rnd(r, 10, 30), n2 = rnd(r, 10, 30), a1 = rnd(r, 60, 90), m = rnd(r, 60, 90);
        final s2 = m * (n1 + n2) - a1 * n1;
        if (n1 == n2 || s2 <= 0 || s2 % n2 != 0 || s2 ~/ n2 > 100 || s2 ~/ n2 == a1) continue;
        return advNum('1반 학생 $n1명과 2반 학생 $n2명의 전체 평균 점수는 $m점이다. 1반의 평균 점수가 $a1점일 때, 2반의 평균 점수는 몇 점인지 구하시오.', s2 ~/ n2,
            '전체 합은 $m × ${n1 + n2} = ${m * (n1 + n2)}점, 1반 합은 $a1 × $n1 = ${a1 * n1}점이에요. 2반 합은 $s2점이니 평균은 $s2 ÷ $n2 = ${s2 ~/ n2}점이에요.',
            ['($m × ($n1 + $n2) − $a1 × $n1) ÷ $n2 = ${s2 ~/ n2}']);
      }
      return g5AvgLv4(r, 0);
    case 2:
      for (var t = 0; t < 100; t++) {
        final n = rnd(r, 3, 8), a = rnd(r, 60, 80), b = rnd(r, a + 3, 92);
        var k = 1;
        while (n * a + 100 * k < b * (n + k)) {
          k++;
        }
        if (k < 2 || k > 12) continue;
        return advNum('지금까지 본 시험 $n번의 평균이 $a점이다. 앞으로 보는 시험에서 매번 100점을 받는다면, 전체 평균이 $b점 이상이 되려면 적어도 몇 번 더 시험을 봐야 하는지 구하시오.', k,
            '한 번 더 볼 때마다 100점을 더하고 횟수도 1 늘어나요. ${k - 1}번 더 보면 평균이 $b점이 안 되고, $k번 더 보면 합이 ${n * a + 100 * k}점, 기준 $b × ${n + k} = ${b * (n + k)}점 이상이 돼요. 그래서 $k번이에요.',
            ['$n × $a + 100 × $k >= $b × ($n + $k)', '$n × $a + 100 × ${k - 1} < $b × ($n + ${k - 1})']);
      }
      return g5AvgLv4(r, 0);
    case 3:
      for (var t = 0; t < 100; t++) {
        final x = rnd(r, 20, 60), y = rnd(r, 20, 60), z = rnd(r, 20, 60);
        if ((x + y + z) % 3 != 0) continue;
        final m = (x + y + z) ~/ 3;
        return advNum('세 수 ㄱ, ㄴ, ㄷ이 있다. ㄱ과 ㄴ의 평균은 $x, ㄴ과 ㄷ의 평균은 $y, ㄱ과 ㄷ의 평균은 $z이다. 세 수 ㄱ, ㄴ, ㄷ의 평균을 구하시오.', m,
            '두 수씩의 합은 ${2 * x}, ${2 * y}, ${yeyo('${2 * z}')}. 모두 더하면 ㄱ, ㄴ, ㄷ을 두 번씩 더한 셈이라 ${2 * (x + y + z)} ÷ 2 = ${iGa(x + y + z)} 세 수의 합이에요. 평균은 ${x + y + z} ÷ 3 = ${yeyo('$m')}.',
            ['($x × 2 + $y × 2 + $z × 2) ÷ 2 ÷ 3 = $m']);
      }
      return g5AvgLv4(r, 0);
    case 4:
      final kind = r.nextInt(3);
      final nn = pick(r, const [6, 8, 9, 10, 12]);
      final m = pick(r, const [3, 4]);
      final swap = r.nextBool();
      final (p, q) = swap ? ('준호', '민지') : ('민지', '준호');
      // (규칙, p가 이기는 카드 수, 검증식)
      final (rule, pWins, f) = switch (kind) {
        0 => ('짝수가 나오면 ${iGa(p)} 이기고, 홀수가 나오면 ${iGa(q)} 이긴다', nn ~/ 2, 'cntmul(1, $nn, 2) = ${nn ~/ 2}'),
        1 => ('$m의 배수가 나오면 ${iGa(p)} 이기고, $m의 배수가 아니면 ${iGa(q)} 이긴다', nn ~/ m, 'cntmul(1, $nn, $m) = ${nn ~/ m}'),
        _ => ('${nn ~/ 2 + 1} 이상이 나오면 ${iGa(p)} 이기고, ${nn ~/ 2 + 1} 미만이 나오면 ${iGa(q)} 이긴다', nn - nn ~/ 2, '$nn − ${nn ~/ 2} = ${nn - nn ~/ 2}'),
      };
      final qWins = nn - pWins;
      final ans = pWins == qWins ? '공정하다' : (pWins > qWins ? '$p에게 유리하다' : '$q에게 유리하다');
      return advChoice(r, '1부터 $nn까지의 수가 쓰인 카드 중 한 장을 뽑는 놀이를 한다. $rule. 이 놀이 규칙을 바르게 설명한 것을 고르시오.', ans,
          [for (final w in const ['공정하다', '민지에게 유리하다', '준호에게 유리하다']) if (w != ans) w],
          '${iGa(p)} 이기는 카드는 $pWins장, ${iGa(q)} 이기는 카드는 $qWins장이에요. ${pWins == qWins ? '두 사람이 이길 가능성이 반반으로 같으니 공정해요.' : '이기는 카드가 더 많은 쪽이 유리해요.'}',
          [f, '$nn − $pWins = $qWins']);
    case 5:
      for (var t = 0; t < 50; t++) {
        final a1 = rnd(r, 2, 8), b1 = rnd(r, 2, 8), a2 = rnd(r, 2, 8), b2 = rnd(r, 2, 8);
        final w1 = _word(a1, a1 + b1), w2 = _word(a2, a2 + b2);
        if (w1 == w2) continue;
        final rank = {for (var k = 0; k < _words.length; k++) _words[k]: k};
        final ans = rank[w1]! > rank[w2]! ? 'ㄱ 주머니' : 'ㄴ 주머니';
        return advChoice(r, 'ㄱ 주머니에는 빨간 공 $a1개와 파란 공 $b1개가, ㄴ 주머니에는 빨간 공 $a2개와 파란 공 $b2개가 들어 있다. 공 1개를 꺼낼 때 빨간 공이 나올 가능성이 더 큰 주머니를 고르시오.', ans,
            [ans == 'ㄱ 주머니' ? 'ㄴ 주머니' : 'ㄱ 주머니', '두 주머니가 같다'],
            'ㄱ 주머니에서 빨간 공을 꺼낼 가능성은 「$w1」, ㄴ 주머니는 「$w2」예요. 그러니 더 큰 것은 ${yeyo(ans)}.',
            [_cmpFact(a1, a1 + b1), _cmpFact(a2, a2 + b2)]);
      }
      return g5AvgLv4(r, 4);
    case 6:
      for (var t = 0; t < 100; t++) {
        final avg = rnd(r, 10, 30);
        final xs = _withAvg(r, 4, avg, 2, 60);
        final move = xs.where((x) => x > avg).fold<int>(0, (s, x) => s + x - avg);
        if (move == 0) continue;
        return advNum('네 사람이 가진 구슬이 각각 ${xs.join('개, ')}개이다. 구슬을 주고받아 네 사람이 가진 구슬의 수를 모두 같게 하려고 할 때, 다른 사람에게 옮겨야 하는 구슬은 적어도 몇 개인지 구하시오.', move,
            '모두 같아지면 한 사람이 평균 (${_sum(xs)}) ÷ 4 = $avg개씩 가져요. 평균보다 많은 사람이 넘치는 만큼만 주면 되니 ${xs.where((x) => x > avg).map((x) => '${x - avg}').join(' + ')} = $move개예요.',
            ['(${_sum(xs)}) ÷ 4 = $avg', '${xs.where((x) => x > avg).map((x) => '$x − $avg').join(' + ')} = $move']);
      }
      return g5AvgLv4(r, 0);
    case 7:
      final n = rnd(r, 5, 9), d = rnd(r, 1, 4);
      return advNum('모둠 학생 $n명 중 한 명이 다른 모둠으로 가고 새 학생 한 명이 들어왔더니, 모둠의 몸무게 평균이 ${d}kg 늘었다. 새로 들어온 학생은 나간 학생보다 몇 kg 더 무거운지 구하시오.', n * d,
          '사람 수는 $n명 그대로이고 평균이 ${d}kg 늘었으니 몸무게의 합은 $n × $d = ${n * d}kg 늘었어요. 그만큼 새 학생이 더 무거워요.', ['$n × $d = ${n * d}']);
    case 8:
      for (var t = 0; t < 100; t++) {
        final n = rnd(r, 3, 6), a = rnd(r, 60, 85);
        final big = r.nextBool();
        final top = (a * n + (big ? 100 : 0));
        if (top % (n + 1) != 0) continue;
        return advNum('시험 $n번의 평균이 $a점이다. 다음 시험 점수가 0점부터 100점 사이일 때, ${n + 1}번의 평균이 가장 ${big ? '높을' : '낮을'} 때는 몇 점인지 구하시오.', top ~/ (n + 1),
            '평균이 가장 ${eulReul(big ? '높으려면 다음 시험에서 100점' : '낮으려면 다음 시험에서 0점')} 받아야 해요. ($a × $n + ${big ? 100 : 0}) ÷ ${n + 1} = ${top ~/ (n + 1)}점이에요.',
            ['($a × $n + ${big ? 100 : 0}) ÷ ${n + 1} = ${top ~/ (n + 1)}'],
            bound: ['($a × $n + 0) ÷ ${n + 1}', '($a × $n + 100) ÷ ${n + 1}'], boundMax: big);
      }
      return g5AvgLv4(r, 0);
    default:
      for (var t = 0; t < 100; t++) {
        final m = rnd(r, 70, 85), hi = rnd(r, m + 5, 100), lo = rnd(r, 40, m - 5);
        final rest = 5 * m - hi - lo;
        if (rest % 3 != 0) continue;
        final avg = rest ~/ 3;
        if (avg > hi || avg < lo) continue;
        return advNum('학생 5명의 평균 점수가 $m점이다. 가장 높은 점수는 $hi점, 가장 낮은 점수는 $lo점일 때, 나머지 3명의 평균 점수는 몇 점인지 구하시오.', avg,
            '5명의 합은 $m × 5 = ${5 * m}점이에요. 가장 높은 점수와 가장 낮은 점수를 빼면 $rest점이고, 3명으로 나누면 $avg점이에요.', ['($m × 5 − $hi − $lo) ÷ 3 = $avg']);
      }
      return g5AvgLv4(r, 0);
  }
}

String _cmpFact(int red, int all) =>
    red * 2 == all ? '$red × 2 = $all' : (red * 2 > all ? '$red × 2 > $all' : '$red × 2 < $all');

final ElemAdvancedLadder g5AvgLadder = ElemAdvancedLadder(
  unitId: 'g5-avg',
  treeId: '초5-평균-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '평균으로 합계 · 빠진 값 · 가능성',
      summary: '평균으로 전체의 합과 빠진 값 하나를 구하고, 표의 평균과 평균 비교, 새 자료를 더한 평균을 구하고, 가능성을 말과 수로 나타내요.',
      typeTitles: const ['합계 · 빠진 값', '평균 비교 · 새 자료', '가능성을 말 · 수로'],
      seconds: 50,
      gen: g5AvgLv2,
      guideSource: g5AvgGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '평균의 변화 · 필요한 점수',
      summary: '한 명이 빠지거나 더해질 때의 평균 변화를 따지고, 평균을 올리는 데 필요한 점수, 잘못 본 자료의 바른 평균을 구해요.',
      typeTitles: const ['평균의 변화', '필요한 점수 · 바른 평균', '세 수 · 표 · 가능성'],
      seconds: 80,
      gen: g5AvgLv3,
      guideSource: g5AvgGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '가중평균 · 목표 평균 · 공정성',
      summary: '사람 수가 다른 두 집단의 평균을 합치거나 거꾸로 구하고, 목표 평균까지 필요한 횟수, 놀이 규칙의 공정성, 옮겨서 고르게 하기를 해결해요.',
      typeTitles: const ['두 집단의 평균(가중평균)', '목표 평균 · 평균의 최대 최소', '공정성 · 가능성 비교'],
      seconds: 100,
      gen: g5AvgLv4,
      guideSource: g5AvgGuideLv4,
    ),
  ],
);
