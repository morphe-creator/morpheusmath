/// 초5 2학기: 수의 범위와 어림하기 · 분수의 곱셈 · 합동과 대칭 · 소수의 곱셈 · 직육면체와 정육면체 · 평균과 가능성.
///
/// 근거: 경기도교육청 2026 초5~6 1·2학기 수업·평가계획 예시의 성취기준-단원 연결표(5-2 열),
/// 별책 8 5~6학년군 성취기준. 5단원 이름은 연결표에 「5. 직육면체와」까지만 보여
/// 성취기준(6수03-03)으로 「직육면체와 정육면체」라고 두었다(보고에 적음).
/// 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와 기존 레벨에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

// ─────────────────────────────────────────────────────────────
// 1. 수의 범위와 어림하기
// ─────────────────────────────────────────────────────────────

const List<(String, int)> kPlaces = [('십', 10), ('백', 100), ('천', 1000)];

int roundUp(int n, int u) => (n + u - 1) ~/ u * u;
int roundDown(int n, int u) => n ~/ u * u;
int roundHalf(int n, int u) => (n + u ~/ 2) ~/ u * u;

final ElemTree _g5Range = conceptTree(
  id: '초5-어림-01',
  title: '이상, 이하, 초과, 미만',
  codes: const ['6수01-02'],
  summary: '경계의 수가 들어가면 이상·이하, 들어가지 않으면 초과·미만이에요.',
  legacy: const ['E-RND-01', 'E-RND-02'],
  intro: introScreen(
    '키 120cm 이상만 탈 수 있는 놀이기구, 120cm인 친구는 탈 수 있을까요?',
    figure: const ElemNumberLineFigure(min: 115, max: 125, marks: [120]),
  ),
  teach: [
    talk(
      '이상과 이하',
      '120 이상은요?',
      '120과 같거나 큰 수예요. 120 이하는 120과 같거나 작은 수예요.',
      figure: const ElemNumberLineFigure(min: 115, max: 125, marks: [120]),
    ),
    talk(
      '초과와 미만',
      '120 초과는요?',
      '120보다 큰 수예요. 120은 들어가지 않아요. 미만은 120보다 작은 수예요.',
    ),
    talk('수의 범위', '10 이상 15 미만인 자연수는요?', '10, 11, 12, 13, 14로 5개예요.'),
  ],
  core: coreScreen('이상·이하: 경계 포함(●), 초과·미만: 경계 제외(○)', '수직선에 범위를 나타내 보아요.'),
  check: checkScreen(
    '25 초과 30 이하인 자연수의 개수는?',
    const ['4개', '5개', '6개'],
    1,
    '26, 27, 28, 29, 30으로 5개예요.',
  ),
  stages: [
    stage('초5-어림-01', 'compute', _c, '범위 안의 수 세기', 12, 'E5-RND-01-C', (r, i) {
      final lo = rnd(r, 5, 80), hi = lo + rnd(r, 3, 20);
      const words = [('이상', true), ('초과', false)];
      const tops = [('이하', true), ('미만', false)];
      final (lw, li) = words[i % 2];
      final (hw, hi2) = tops[(i ~/ 2) % 2];
      final count = (hi2 ? hi : hi - 1) - (li ? lo : lo + 1) + 1;
      if (i % 5 == 4) {
        final n = rnd(r, 10, 99);
        final (w, inc) = pick(r, const [
          ('이상', true),
          ('이하', true),
          ('초과', false),
          ('미만', false),
        ]);
        final ans = switch (w) {
          '이상' || '초과' => inc ? n : n + 1,
          _ => inc ? n : n - 1,
        };
        final kind = w == '이상' || w == '초과' ? '가장 작은' : '가장 큰';
        return numQ(
          '$n $w인 자연수 중에서 $kind 수는?',
          ans,
          '${eunNeun(w)} ${eulReul(n)} ${inc ? '포함해요' : '포함하지 않아요'}.',
        );
      }
      return numQ(
        '$lo $lw $hi $hw인 자연수는 모두 몇 개일까요?',
        count,
        '${li ? lo : lo + 1}부터 ${hi2 ? hi : hi - 1}까지 $count개',
        figure: ElemNumberLineFigure(min: lo - 2, max: hi + 2, marks: [lo, hi]),
      );
    }),
  ],
);

final ElemTree _g5Round = conceptTree(
  id: '초5-어림-02',
  title: '올림, 버림, 반올림',
  codes: const ['6수01-03'],
  summary: '구하려는 자리 아래 수를 올리거나, 버리거나, 0~4는 버리고 5~9는 올려요.',
  legacy: const ['E-RND-03', 'E-RND-04', 'E-RND-05'],
  intro: introScreen('사과 237개를 10개씩 상자에 담으려면 상자가 몇 개 필요할까요?'),
  teach: [
    talk('올림', '237을 올림하여 십의 자리까지 나타내면요?', '일의 자리 7을 10으로 올려 240이에요.'),
    talk('버림', '237을 버림하여 십의 자리까지 나타내면요?', '일의 자리를 0으로 버려 230이에요.'),
    talk(
      '반올림',
      '237을 반올림하여 십의 자리까지는요?',
      '일의 자리가 7, 5 이상이라 올려서 240이에요. 234라면 230이에요.',
    ),
  ],
  core: coreScreen(
    '올림: 아래 자리가 0이 아니면 올려요. 버림: 모두 0으로. 반올림: 0~4 버림, 5~9 올림',
    '상자·버스처럼 모자라면 안 되면 올림, 남는 것을 못 쓰면 버림',
  ),
  check: checkScreen(
    '4561을 반올림하여 백의 자리까지 나타내면?',
    const ['4500', '4600', '5000'],
    1,
    '십의 자리가 6이라 올려서 4600이에요.',
  ),
  stages: [
    stage('초5-어림-02', 'compute', _c, '올림 · 버림 · 반올림', 12, 'E5-RND-02-C', (
      r,
      i,
    ) {
      final (pn, u) = kPlaces[r.nextInt(kPlaces.length)];
      var n = rnd(r, u + 1, u * 99);
      if (n % u == 0) n += rnd(r, 1, u - 1);
      final (w, ans) = switch (i % 3) {
        0 => ('올림', roundUp(n, u)),
        1 => ('버림', roundDown(n, u)),
        _ => ('반올림', roundHalf(n, u)),
      };
      return numQ(
        '${eulReul(n)} $w하여 $pn의 자리까지 나타내면?',
        ans,
        '$pn의 자리 아래를 $w: $ans',
      );
    }),
    ...upperWordStages('초5-어림-02', 'E5-RND-02', (r, i) {
      final per = pick(r, const [10, 20, 30, 40, 45]);
      var n = rnd(r, per + 1, per * 30);
      if (n % per == 0) n++;
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '학생 $n명이 한 대에 $per명씩 탈 수 있는 버스를 타려고 해요. 버스는 적어도 몇 대 필요할까요?',
          answer: '${(n + per - 1) ~/ per}',
          explanation:
              '$n ÷ $per = ${n ~/ per}…${n % per}, 남은 학생도 타야 하니 ${(n + per - 1) ~/ per}대',
          expr: '$n ÷ $per의 몫에 1을 더함',
          wrongExprs: ['$n ÷ $per의 몫', '$n − $per', '$n × $per'],
          hint: '남는 학생도 버스를 타야 해요(올림).',
        );
      }
      final price = pick(r, const [100, 1000]);
      final money = rnd(r, price + 1, price * 90);
      return WordSpec(
        prompt: '$money원을 $price원짜리 동전(또는 지폐)으로만 바꾸면 최대 얼마까지 바꿀 수 있을까요?',
        answer: '${roundDown(money, price)}',
        explanation: '$price원 아래는 바꿀 수 없으니 버림: ${roundDown(money, price)}',
        expr: '${eulReul(money)} 버림하여 ${price == 100 ? '백' : '천'}의 자리까지',
        wrongExprs: [
          '${eulReul(money)} 올림하여 ${price == 100 ? '백' : '천'}의 자리까지',
          '${eulReul(money)} 반올림하여 ${price == 100 ? '백' : '천'}의 자리까지',
        ],
        hint: '모자라는 돈은 바꿀 수 없어요(버림).',
      );
    }),
  ],
);

final ElemTree _g5RndApplied = appliedTree(
  id: '초5-어림-응용',
  title: '수의 범위와 어림하기 응용·심화',
  codes: const ['6수01-02', '6수01-03'],
  summary: '어림하기 전의 수 범위 찾기, 두 범위의 공통 부분, 요금표 문제를 풀어요.',
  legacy: const ['E-RND-03', 'E-RND-05'],
  remember: '반올림하여 ■가 되는 수: (■ − 5) 이상 (■ + 5) 미만 (십의 자리)',
  core: '이상·이하는 경계 포함, 초과·미만은 경계 제외',
  typePrefix: 'E5-RNDX',
  titles: const ['□ 안의 수', '어림하기 전의 수', '두 범위의 공통 부분', '요금 구하기', '시간 단축 도전'],
  blank: (r, i) {
    final n = rnd(r, 11, 999);
    final m = n % 10 == 0 ? n + 3 : n;
    return numQ(
      '${eulReul(m)} 올림하여 십의 자리까지 나타내면 □',
      roundUp(m, 10),
      '${roundUp(m, 10)}',
    );
  },
  reverse: (r, i) {
    final t = rnd(r, 2, 99) * 10;
    return i.isEven
        ? numQ(
            '반올림하여 십의 자리까지 나타내면 ${iGa(t)} 되는 자연수 중 가장 큰 수는?',
            t + 4,
            '${t - 5} 이상 ${t + 5} 미만 → 가장 큰 자연수 ${t + 4}',
          )
        : numQ(
            '반올림하여 십의 자리까지 나타내면 ${iGa(t)} 되는 자연수 중 가장 작은 수는?',
            t - 5,
            '${t - 5} 이상 ${t + 5} 미만 → 가장 작은 자연수 ${t - 5}',
          );
  },
  mix: (r, i) {
    final a = rnd(r, 10, 50), b = a + rnd(r, 8, 20);
    final c = rnd(r, a + 1, b - 3), d = b + rnd(r, 2, 15);
    final lo = c, hi = b;
    return numQ(
      '$a 이상 $b 이하인 수와 $c 이상 $d 미만인 수에 모두 들어가는 자연수는 몇 개일까요?',
      hi - lo + 1,
      '$lo부터 $hi까지 ${hi - lo + 1}개',
    );
  },
  twoStep: (r, i) {
    final w = rnd(r, 1, 20) * 100 + rnd(r, 1, 99);
    final fee = w <= 500
        ? 3000
        : (w <= 1000 ? 4000 : (w <= 2000 ? 5000 : 6000));
    return numQ(
      '택배 요금: 500g 이하 3000원, 500g 초과 1000g 이하 4000원, 1000g 초과 2000g 이하 5000원, 2000g 초과 6000원. ${w}g인 상자의 요금은?',
      fee,
      '${w}g은 ${w <= 500
          ? '500g 이하'
          : w <= 1000
          ? '500g 초과 1000g 이하'
          : w <= 2000
          ? '1000g 초과 2000g 이하'
          : '2000g 초과'}',
    );
  },
  speed: (r, i) {
    final n = rnd(r, 101, 9999);
    final m = n % 100 == 0 ? n + 7 : n;
    return numQ(
      '${eulReul(m)} 버림하여 백의 자리까지 → □',
      roundDown(m, 100),
      '${roundDown(m, 100)}',
    );
  },
  speedSeconds: 6,
);

final ElemUnit unitG5Round = ElemUnit(
  id: 'g5-round',
  grade: 5,
  term: 2,
  title: '수의 범위와 어림하기',
  achievementCodes: const ['6수01-02', '6수01-03'],
  trees: [_g5Range, _g5Round],
  applied: _g5RndApplied,
);

// ─────────────────────────────────────────────────────────────
// 2. 분수의 곱셈
// ─────────────────────────────────────────────────────────────

final ElemTree _g5FracMulW = conceptTree(
  id: '초5-분곱-01',
  title: '(분수) × (자연수), (자연수) × (분수)',
  codes: const ['6수01-09'],
  summary: '분자와 자연수를 곱하고, 약분할 수 있으면 먼저 약분해요.',
  legacy: const ['E-FM-01', 'E-FM-07', 'E-FM-02', 'E-FM-05'],
  intro: introScreen(
    '2/5 L씩 3병이면 모두 몇 L일까요?',
    figure: const ElemFractionFigure(6, 5),
  ),
  teach: [
    talk(
      '(분수) × (자연수)',
      '2/5 × 3은요?',
      '분모 5는 전체를 똑같이 나눈 조각 수예요. 1/5 L씩 2조각을 3번 모으면 6/5 L, 즉 1과 1/5 L예요.',
      figure: const ElemFractionFigure(1, 5, wholes: 1),
    ),
    talk(
      '(자연수) × (분수)',
      '12 × 3/4은요?',
      '12의 3/4이에요. 12를 4로 나눈 3개, 9예요.',
      why: '12 × 3 ÷ 4 = 9',
    ),
    talk('약분 먼저', '5/6 × 9는요?', '6과 9를 3으로 약분하면 5/2 × 3 = 15/2 = 7과 1/2이에요.'),
    talk(
      '(대분수) × (자연수)',
      '1과 1/3 × 2는요?',
      '가분수 4/3로 바꾸어 4/3 × 2 = 8/3 = 2와 2/3이에요.',
    ),
  ],
  core: coreScreen('▲/■ × ● = (▲ × ●)/■', '대분수는 가분수로 바꾸어 곱해요.'),
  check: checkScreen(
    '3/8 × 4를 대분수로 나타내면?',
    const ['1과 1/4', '1과 1/2', '2와 1/2'],
    1,
    '12/8 = 3/2 = 1과 1/2이에요.',
  ),
  stages: [
    stage('초5-분곱-01', 'compute', _c, '분수 × 자연수', 14, 'E5-FM-01-C', (r, i) {
      final d = rnd(r, 2, 12), n = rnd(r, 1, d - 1);
      var k = rnd(r, 2, 15);
      while ((n * k) % d == 0 || n * k < d) {
        k++;
      }
      return switch (i % 3) {
        0 => fracAnyQ(
          r,
          '${fr(n, d)} × $k = ?',
          n * k,
          d,
          '분자에 곱하면 ${fr(n * k, d)} = ${frMixedS(n * k, d)}',
        ),
        1 => () {
          final m = d * rnd(r, 1, 9);
          return numQ(
            '$m × ${fr(n, d)} = ?',
            m * n ~/ d,
            '$m ÷ $d × $n = ${m * n ~/ d}',
          );
        }(),
        _ => () {
          final w = rnd(r, 1, 4);
          return fracAnyQ(
            r,
            '(${mixed(w, n, d)}) × $k = ?',
            (w * d + n) * k,
            d,
            '${fr(w * d + n, d)} × $k = ${frMixedS((w * d + n) * k, d)}',
          );
        }(),
      };
    }),
  ],
);

final ElemTree _g5FracMulF = conceptTree(
  id: '초5-분곱-02',
  title: '(분수) × (분수)',
  codes: const ['6수01-09'],
  summary: '분자는 분자끼리, 분모는 분모끼리 곱하고 약분해요.',
  legacy: const ['E-FM-03', 'E-FM-04', 'E-FM-06'],
  intro: introScreen(
    '밭의 1/2에 꽃을 심고, 그 2/3에 장미를 심었어요. 장미밭은 전체의 얼마일까요?',
    figure: const ElemFractionFigure(2, 6, shape: ElemFracShape.grid),
  ),
  teach: [
    talk('단위분수끼리', '1/2 × 1/3은요?', '1/2을 3으로 나눈 하나, 1/6이에요.'),
    talk(
      '분수끼리',
      '1/2 × 2/3은요?',
      '분자끼리 1 × 2, 분모끼리 2 × 3, 2/6 = 1/3이에요.',
      figure: const ElemFractionFigure(2, 6, shape: ElemFracShape.grid),
    ),
    talk('대분수끼리', '1과 1/2 × 1과 1/3은요?', '3/2 × 4/3 = 12/6 = 2예요.'),
  ],
  core: coreScreen('▲/■ × ●/◆ = (▲ × ●)/(■ × ◆)', '곱하기 전에 약분하면 계산이 쉬워요.'),
  check: checkScreen(
    '2/3 × 3/4 = ?',
    const ['5/7', '1/2', '6/7'],
    1,
    '6/12 = 1/2이에요.',
  ),
  stages: [
    stage('초5-분곱-02', 'compute', _c, '분수 × 분수', 14, 'E5-FM-02-C', (r, i) {
      final b = rnd(r, 2, 10),
          a = rnd(r, 1, b - 1),
          d = rnd(r, 2, 10),
          c = rnd(r, 1, d - 1);
      if (i % 3 == 2) {
        final w1 = rnd(r, 1, 3), w2 = rnd(r, 1, 2);
        return fracAnyQ(
          r,
          '${mixed(w1, a, b)} × ${mixed(w2, c, d)} = ?',
          (w1 * b + a) * (w2 * d + c),
          b * d,
          '${fr(w1 * b + a, b)} × ${fr(w2 * d + c, d)} = ${frMixedS((w1 * b + a) * (w2 * d + c), b * d)}',
        );
      }
      return fracAnyQ(
        r,
        '${fr(a, b)} × ${fr(c, d)} = ?',
        a * c,
        b * d,
        '${fr(a * c, b * d)} = ${frS(a * c, b * d)}',
      );
    }),
    ...upperWordStages('초5-분곱-02', 'E5-FM-02', (r, i) {
      final b = rnd(r, 2, 9),
          a = rnd(r, 1, b - 1),
          d = rnd(r, 2, 9),
          c = rnd(r, 1, d - 1);
      if (i % 2 == 0) {
        final m = b * rnd(r, 2, 20) * 100;
        return WordSpec(
          prompt: '용돈 $m원의 ${fr(a, b)}만큼 저금했어요. 저금한 돈은 얼마일까요?',
          answer: '${m * a ~/ b}',
          explanation: '$m × ${fr(a, b)} = ${m * a ~/ b}',
          expr: '$m × ${fr(a, b)}',
          wrongExprs: ['$m + ${fr(a, b)}', '$m − ${fr(a, b)}', '$m × $b'],
          hint: '■의 ▲/● 은 ■ × ▲/● 이에요.',
        );
      }
      return WordSpec(
        prompt:
            '전체 넓이의 ${fr(a, b)}인 꽃밭의 ${fr(c, d)}에 튤립을 심었어요. 튤립밭은 전체의 얼마일까요?',
        answer: frS(a * c, b * d),
        explanation: '${fr(a, b)} × ${fr(c, d)} = ${frS(a * c, b * d)}',
        expr: '${fr(a, b)} × ${fr(c, d)}',
        wrongExprs: [
          '${fr(a, b)} + ${fr(c, d)}',
          '1 − ${fr(c, d)}',
          '${fr(a, b)} × $d',
        ],
        figure: ElemFractionFigure(a * c, b * d, shape: ElemFracShape.grid),
        hint: '꽃밭의 몇 분의 몇이니 곱해요.',
      );
    }),
  ],
);

final ElemTree _g5FracMulApplied = appliedTree(
  id: '초5-분곱-응용',
  title: '분수의 곱셈 응용·심화',
  codes: const ['6수01-09'],
  summary: '세 분수의 곱, 남은 양의 몇 분의 몇, 시간과 분수 문제를 풀어요.',
  legacy: const ['E-FM-05', 'E-FM-06'],
  remember: '■의 ▲/● = ■ × ▲/●',
  core: '1시간 = 60분, 1/4시간 = 15분',
  typePrefix: 'E5-FMX',
  titles: const ['□ 안의 수', '분수만큼의 시간', '세 분수의 곱', '남은 양의 분수', '시간 단축 도전'],
  blank: (r, i) {
    final d = rnd(r, 2, 9), n = rnd(r, 1, d - 1), k = d * rnd(r, 1, 12);
    return numQ(
      '$k × ${fr(n, d)} = □',
      k * n ~/ d,
      '$k ÷ $d × $n = ${k * n ~/ d}',
    );
  },
  reverse: (r, i) {
    final (n, d) = pick(r, const [
      (1, 2),
      (1, 3),
      (2, 3),
      (1, 4),
      (3, 4),
      (1, 5),
      (2, 5),
      (3, 5),
      (4, 5),
      (1, 6),
      (5, 6),
      (1, 10),
      (3, 10),
      (7, 10),
      (9, 10),
      (1, 12),
      (5, 12),
      (7, 12),
      (11, 12),
      (1, 15),
      (2, 15),
      (4, 15),
    ]);
    return i.isEven
        ? numQ(
            '${fr(n, d)}시간은 몇 분일까요?',
            60 * n ~/ d,
            '60 × ${fr(n, d)} = ${60 * n ~/ d}',
          )
        : numQ(
            '1분의 ${eunNeun(fr(n, d))} 몇 초일까요?',
            60 * n ~/ d,
            '60 × ${fr(n, d)} = ${60 * n ~/ d}',
          );
  },
  mix: (r, i) {
    final b = rnd(r, 2, 6),
        a = rnd(r, 1, b - 1),
        d = rnd(r, 2, 6),
        c = rnd(r, 1, d - 1),
        f = rnd(r, 2, 6),
        e = rnd(r, 1, f - 1);
    return fracAnyQ(
      r,
      '${fr(a, b)} × ${fr(c, d)} × ${fr(e, f)} = ?',
      a * c * e,
      b * d * f,
      '${fr(a * c * e, b * d * f)} = ${frS(a * c * e, b * d * f)}',
    );
  },
  twoStep: (r, i) {
    final b = rnd(r, 2, 6),
        a = rnd(r, 1, b - 1),
        d = rnd(r, 2, 6),
        c = rnd(r, 1, d - 1);
    final total = b * d * rnd(r, 1, 8);
    final first = total * a ~/ b, rest = total - first, second = rest * c ~/ d;
    return numQ(
      '책 $total쪽 중에서 어제 전체의 ${eulReul(fr(a, b))} 읽고, 오늘은 나머지의 ${eulReul(fr(c, d))} 읽었어요. 오늘 읽은 쪽수는?',
      second,
      '어제 $first쪽, 나머지 $rest쪽, $rest × ${fr(c, d)} = $second',
    );
  },
  speed: (r, i) {
    final b = rnd(r, 2, 12), d = rnd(r, 2, 12);
    return strQ('${fr(1, b)} × ${fr(1, d)} = ?', fr(1, b * d), fr(1, b * d));
  },
  speedSeconds: 5,
);

final ElemUnit unitG5FracMul = ElemUnit(
  id: 'g5-fracmul',
  grade: 5,
  term: 2,
  title: '분수의 곱셈',
  achievementCodes: const ['6수01-09'],
  trees: [_g5FracMulW, _g5FracMulF],
  applied: _g5FracMulApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 합동과 대칭
// ─────────────────────────────────────────────────────────────

const List<(double, double)> kKitePts = [
  (0.5, 0),
  (0.9, 0.35),
  (0.5, 1),
  (0.1, 0.35),
];
const List<(double, double)> kAcuteTriCongruentPts = [
  (1, 0.5),
  (0, 0.05),
  (0, 0.95),
];
const List<(double, double)> kTrapCongruentPts = [
  (0.75, 0.9),
  (0.25, 0.9),
  (0, 0.1),
  (1, 0.1),
];

List<(double, double)> _regularPolyPoints(int sides, {double turn = 0}) => [
  for (var i = 0; i < sides; i++)
    (
      0.5 + 0.46 * cos(-pi / 2 + turn + 2 * pi * i / sides),
      0.5 + 0.46 * sin(-pi / 2 + turn + 2 * pi * i / sides),
    ),
];

ElemRowFigure _congruentPair(
  ElemPolyFigure first,
  ElemPolyFigure second, {
  String? caption,
}) => ElemRowFigure(
  [first, second],
  joiner: '≡',
  caption: caption ?? '왼쪽 도형과 오른쪽 도형은 서로 합동이에요.',
);

final ElemTree _g5Congruent = conceptTree(
  id: '초5-합동-01',
  title: '도형의 합동',
  codes: const ['6수03-01'],
  summary: '모양과 크기가 같아 포개었을 때 완전히 겹치는 두 도형은 서로 합동이에요.',
  legacy: const ['E-SYM-01'],
  intro: introScreen(
    '똑같은 색종이 두 장을 겹치면 어떻게 될까요?',
    figure: const ElemPolyFigure(kTrapPts),
  ),
  teach: [
    talk('합동', '포개었을 때 완전히 겹치면요?', '두 도형은 서로 합동이에요.'),
    talk(
      '대응점·대응변·대응각',
      '겹치는 부분은요?',
      '겹치는 꼭짓점은 대응점, 변은 대응변, 각은 대응각이에요.',
      figure: const ElemPolyFigure(
        kTrapPts,
        vertexLabels: ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'],
      ),
    ),
    talk('합동의 성질', '대응변과 대응각은요?', '대응변의 길이와 대응각의 크기가 각각 같아요.'),
  ],
  core: coreScreen('합동 → 대응변의 길이, 대응각의 크기가 같아요.', '■각형의 대응점·대응변·대응각은 각각 ■쌍'),
  check: checkScreen(
    '서로 합동인 두 오각형의 대응각은 몇 쌍?',
    const ['3쌍', '5쌍', '10쌍'],
    1,
    '꼭짓점이 5개라 5쌍이에요.',
  ),
  stages: [
    stage('초5-합동-01', 'compute', _c, '대응변 · 대응각', 10, 'E5-SYM-01-C', (r, i) {
      final a = rnd(r, 3, 30), b = rnd(r, 3, 30);
      final ang = rnd(r, 25, 85);
      return switch (i % 4) {
        0 => numQ(
          '합동인 두 삼각형에서 변 ㄱㄴ의 대응변 ㄹㅁ은 몇 cm일까요? (변 ㄱㄴ = ${a}cm)',
          a,
          '대응변의 길이는 같아요.',
          figure: _congruentPair(
            ElemPolyFigure(
              kAcuteTriPts,
              vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ'],
              sideLabels: ['${a}cm', '', ''],
            ),
            const ElemPolyFigure(
              kAcuteTriCongruentPts,
              vertexLabels: ['ㄹ', 'ㅁ', 'ㅂ'],
              sideLabels: ['?', '', ''],
            ),
          ),
        ),
        1 => numQ(
          '합동인 두 사각형에서 각 ㄱㄴㄷ이 $ang°이면 대응각 ㅁㅂㅅ은 몇 도일까요?',
          ang,
          '대응각의 크기는 같아요.',
          figure: _congruentPair(
            ElemPolyFigure(kTrapPts, vertexLabels: ['ㄱ', 'ㄴ $ang°', 'ㄷ', 'ㄹ']),
            const ElemPolyFigure(
              kTrapCongruentPts,
              vertexLabels: ['ㅁ', 'ㅂ ?', 'ㅅ', 'ㅇ'],
            ),
          ),
        ),
        2 => () {
          final n = rnd(r, 3, 10);
          return numQ(
            '서로 합동인 두 ${kPolyNames5[n - 3]}의 대응변은 몇 쌍일까요?',
            n,
            '변이 $n개라서 $n쌍',
            figure: _congruentPair(
              ElemPolyFigure(
                _regularPolyPoints(n),
                vertexLabels: [for (var j = 1; j <= n; j++) '$j'],
              ),
              ElemPolyFigure(
                _regularPolyPoints(n, turn: pi / n),
                vertexLabels: [for (var j = 1; j <= n; j++) '$j′'],
              ),
            ),
          );
        }(),
        _ => () {
          final t = rnd(r, (a - b).abs() + 1, a + b - 1);
          return numQ(
            '세 변이 ${a}cm, ${b}cm, ${t}cm인 삼각형과 합동인 삼각형의 둘레는 몇 cm일까요?',
            a + b + t,
            '대응변의 길이가 같으니 둘레도 같아요. $a + $b + $t = ${a + b + t}',
            figure: _congruentPair(
              ElemPolyFigure(
                kAcuteTriPts,
                sideLabels: ['${a}cm', '${b}cm', '${t}cm'],
              ),
              const ElemPolyFigure(
                kAcuteTriCongruentPts,
                sideLabels: ['?', '?', '?'],
              ),
            ),
          );
        }(),
      };
    }),
  ],
);

const List<String> kPolyNames5 = [
  '삼각형',
  '사각형',
  '오각형',
  '육각형',
  '칠각형',
  '팔각형',
  '구각형',
  '십각형',
];

final ElemTree _g5Symmetry = conceptTree(
  id: '초5-합동-02',
  title: '선대칭도형과 점대칭도형',
  codes: const ['6수03-02'],
  summary: '한 직선으로 접어 겹치면 선대칭, 한 점을 중심으로 180° 돌려 겹치면 점대칭도형이에요.',
  legacy: const ['E-SYM-02', 'E-SYM-03'],
  intro: introScreen(
    '나비 날개를 반으로 접으면 어떻게 될까요?',
    figure: const ElemPolyFigure(kKitePts, extra: [((0.5, 0), (0.5, 1))]),
  ),
  teach: [
    talk(
      '선대칭도형',
      '한 직선으로 접어 완전히 겹치면요?',
      '선대칭도형이고, 그 직선이 대칭축이에요.',
      figure: const ElemPolyFigure(kKitePts, extra: [((0.5, 0), (0.5, 1))]),
    ),
    talk('대칭축의 성질', '대응점을 이은 선분은요?', '대칭축과 수직으로 만나고, 대칭축이 그 선분을 똑같이 둘로 나눠요.'),
    talk(
      '점대칭도형',
      '180° 돌려 겹치면요?',
      '점대칭도형이고, 그 점이 대칭의 중심이에요. 대응점을 이은 선분을 대칭의 중심이 똑같이 둘로 나눠요.',
      figure: const ElemPolyFigure(
        kParaPts,
        extra: [((0.25, 0.1), (0.75, 0.9)), ((1, 0.1), (0, 0.9))],
      ),
    ),
  ],
  core: coreScreen('선대칭: 대칭축으로 접기, 점대칭: 중심으로 180° 돌리기', '정■각형의 대칭축은 ■개'),
  check: checkScreen(
    '정사각형의 대칭축은 몇 개?',
    const ['2개', '4개', '1개'],
    1,
    '가로·세로·대각선 2개, 모두 4개예요.',
  ),
  stages: [
    stage('초5-합동-02', 'compute', _c, '대칭축 · 대칭의 중심', 10, 'E5-SYM-02-C', (r, i) {
      final len = rnd(r, 2, 30) * 2;
      return switch (i % 4) {
        0 => () {
          final n = rnd(r, 3, 10);
          return numQ(
            '정${kPolyNames5[n - 3]}의 대칭축은 몇 개일까요?',
            n,
            '정■각형의 대칭축은 ■개, ${yeyo('$n개')}.',
          );
        }(),
        1 => numQ(
          '선대칭도형에서 대응점을 이은 선분의 길이가 ${len}cm예요. 대칭축에서 한 대응점까지는 몇 cm일까요?',
          len ~/ 2,
          '대칭축이 똑같이 둘로 나누니 ${len ~/ 2}cm',
        ),
        2 => numQ(
          '점대칭도형에서 대응점 사이의 거리가 ${len}cm예요. 대칭의 중심에서 한 점까지는 몇 cm일까요?',
          len ~/ 2,
          '대칭의 중심이 똑같이 둘로 나누니 ${len ~/ 2}cm',
        ),
        _ => () {
          final shapes = [
            ('정사각형', '예'),
            ('평행사변형', '예'),
            ('정삼각형', '아니요'),
            ('마름모', '예'),
            ('직사각형', '예'),
            ('이등변삼각형', '아니요'),
            ('정육각형', '예'),
            ('정오각형', '아니요'),
          ];
          final (name, ans) = shapes[r.nextInt(shapes.length)];
          final k = rnd(r, 2, 9);
          return choiceQ(
            r,
            '$name 모양 타일 $k장을 각각 한 점을 중심으로 180° 돌렸어요. 처음 모양과 완전히 겹치게 할 수 있을까요?',
            ans,
            [ans == '예' ? '아니요' : '예'],
            ans == '예'
                ? '${eunNeun(name)} 점대칭도형이에요.'
                : '${eunNeun(name)} 점대칭도형이 아니에요.',
            count: 2,
          );
        }(),
      };
    }),
  ],
);

final ElemTree _g5SymApplied = appliedTree(
  id: '초5-합동-응용',
  title: '합동과 대칭 응용·심화',
  codes: const ['6수03-01', '6수03-02'],
  summary: '대칭도형의 둘레·각, 합동인 삼각형으로 길이 구하기를 풀어요.',
  legacy: const ['E-SYM-01', 'E-SYM-02', 'E-SYM-03'],
  remember: '대응변·대응각이 같아요.',
  core: '대칭축·대칭의 중심은 대응점 사이를 똑같이 둘로 나눠요.',
  typePrefix: 'E5-SYMX',
  titles: const ['□ 안의 길이', '거꾸로 생각하기', '대칭도형의 각', '완성한 도형의 둘레', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 40);
    return numQ(
      '선대칭도형에서 대칭축과 대응점 사이의 거리가 □cm, 대응점 사이가 ${2 * a}cm',
      a,
      '${2 * a} ÷ 2 = $a',
    );
  },
  reverse: (r, i) {
    final a = rnd(r, 2, 25), b = rnd(r, 2, 25);
    return numQ(
      '합동인 두 직사각형 중 하나의 둘레가 ${2 * (a + b)}cm이고 가로가 ${a}cm예요. 다른 직사각형의 세로는 몇 cm일까요?',
      b,
      '${2 * (a + b)} ÷ 2 − $a = $b',
    );
  },
  mix: (r, i) {
    final a = rnd(r, 20, 80);
    return i.isEven
        ? numQ(
            '선대칭도형인 이등변삼각형에서 대칭축과 밑변이 만나는 각은 몇 도일까요? (꼭지각 ${2 * a}°)',
            90,
            '대칭축은 대응점을 이은 선분과 수직, 90°',
          )
        : numQ(
            '점대칭도형인 평행사변형의 한 각이 $a°예요. 마주 보는 각은 몇 도일까요?',
            a,
            '대응각의 크기는 같아요.',
          );
  },
  twoStep: (r, i) {
    final a = rnd(r, 2, 20), b = rnd(r, 2, 20), c = rnd(r, 2, 20);
    return numQ(
      '대칭축의 한쪽에 변 ${a}cm, ${b}cm, ${c}cm(대칭축 위 변 제외)를 그렸어요. 선대칭도형을 완성하면 둘레는 몇 cm일까요?',
      2 * (a + b + c),
      '양쪽이 같으니 ($a + $b + $c) × 2 = ${2 * (a + b + c)}',
    );
  },
  speed: (r, i) {
    final n = rnd(r, 3, 10), k = rnd(r, 2, 6);
    return numQ(
      '정${kPolyNames5[n - 3]} $k개의 대칭축은 모두 □개',
      n * k,
      '${times(n, k)} = ${n * k}',
    );
  },
  speedSeconds: 5,
);

final ElemUnit unitG5Sym = ElemUnit(
  id: 'g5-sym',
  grade: 5,
  term: 2,
  title: '합동과 대칭',
  achievementCodes: const ['6수03-01', '6수03-02'],
  trees: [_g5Congruent, _g5Symmetry],
  applied: _g5SymApplied,
);

// ─────────────────────────────────────────────────────────────
// 4. 소수의 곱셈
// ─────────────────────────────────────────────────────────────

final ElemTree _g5DecMulW = conceptTree(
  id: '초5-소곱-01',
  title: '(소수) × (자연수), (자연수) × (소수)',
  codes: const ['6수01-13'],
  summary: '자연수처럼 곱한 뒤 소수점 아래 자리 수만큼 소수점을 찍어요.',
  legacy: const ['E-DM-01', 'E-DM-03'],
  intro: introScreen('0.3 L씩 4컵이면 모두 몇 L일까요?'),
  teach: [
    talk('(소수) × (자연수)', '0.3 × 4는요?', '0.1이 3 × 4 = 12개, 1.2예요.'),
    talk(
      '(자연수) × (소수)',
      '6 × 0.25는요?',
      '6 × 25 = 150, 소수 두 자리라서 1.5예요.',
      why: '1/100이 150개 = 1.50 = 1.5',
    ),
    talk('10배, 100배', '3.47 × 100은요?', '소수점이 오른쪽으로 두 칸 옮겨 347이에요.'),
  ],
  core: coreScreen(
    '자연수처럼 곱하고, 소수점 아래 자리 수만큼 소수점 찍기',
    '곱하는 수가 1보다 작으면 결과는 처음 수보다 작아요.',
  ),
  check: checkScreen(
    '1.6 × 3 = ?',
    const ['4.8', '48', '0.48'],
    0,
    '16 × 3 = 48, 소수 한 자리라서 4.8이에요.',
  ),
  stages: [
    stage('초5-소곱-01', 'compute', _c, '소수 × 자연수', 12, 'E5-DM-01-C', (r, i) {
      final k = rnd(r, 2, 15);
      return switch (i % 4) {
        0 => () {
          final a = rnd(r, 2, 99);
          return strQ(
            '${dec(a, 1)} × $k = ?',
            dec(a * k, 1),
            '${dec(a, 1)}에 10을 곱하면 $a예요. $a × $k = ${a * k}를 10으로 나누면 ${dec(a * k, 1)}이에요.',
          );
        }(),
        1 => () {
          final a = rnd(r, 101, 999);
          return strQ(
            '${dec(a, 2)} × $k = ?',
            dec(a * k, 2),
            '${dec(a, 2)}에 100을 곱하면 $a예요. $a × $k = ${a * k}를 100으로 나누면 ${dec(a * k, 2)}이에요.',
          );
        }(),
        2 => () {
          final a = rnd(r, 11, 99);
          return strQ(
            '$k × ${dec(a, 2)} = ?',
            dec(a * k, 2),
            '${dec(a, 2)}에 100을 곱하면 $a예요. $k × $a = ${a * k}를 100으로 나누면 ${dec(a * k, 2)}이에요.',
          );
        }(),
        _ => () {
          final a = rnd(r, 101, 9999);
          final p = pick(r, const [10, 100, 1000]);
          return strQ(
            '${dec(a, 3)} × $p = ?',
            dec(a * p, 3),
            '소수점을 오른쪽으로 ${p == 10
                ? 1
                : p == 100
                ? 2
                : 3}칸',
          );
        }(),
      };
    }),
  ],
);

final ElemTree _g5DecMulD = conceptTree(
  id: '초5-소곱-02',
  title: '(소수) × (소수)',
  codes: const ['6수01-13'],
  summary: '자연수처럼 곱하고, 두 수의 소수점 아래 자리 수를 더한 만큼 소수점을 찍어요.',
  legacy: const ['E-DM-02'],
  intro: introScreen(
    '가로 0.6m, 세로 0.4m인 판의 넓이는?',
    figure: const ElemFractionFigure(24, 100, shape: ElemFracShape.grid),
  ),
  teach: [
    talk(
      '소수 한 자리끼리',
      '0.6 × 0.4는요?',
      '6 × 4 = 24, 소수 한 자리 + 한 자리 = 두 자리라서 0.24예요.',
      figure: const ElemFractionFigure(24, 100, shape: ElemFracShape.grid),
    ),
    talk(
      '자리 수 더하기',
      '1.25 × 0.3은요?',
      '125 × 3 = 375, 두 자리 + 한 자리 = 세 자리라서 0.375예요.',
    ),
  ],
  core: coreScreen(
    '소수점 아래 자리 수 = 두 수의 자리 수의 합',
    '끝자리 0은 지워요. 0.5 × 0.4 = 0.20 = 0.2',
  ),
  check: checkScreen(
    '0.7 × 0.3 = ?',
    const ['2.1', '0.21', '0.021'],
    1,
    '7 × 3 = 21, 두 자리라서 0.21이에요.',
  ),
  stages: [
    stage('초5-소곱-02', 'compute', _c, '소수 × 소수', 14, 'E5-DM-02-C', (r, i) {
      final pa = 1 + r.nextInt(2), pb = 1;
      final a = rnd(r, 2, pa == 1 ? 99 : 999), b = rnd(r, 2, 99);
      final aa = a % 10 == 0 ? a + 1 : a, bb = b % 10 == 0 ? b + 1 : b;
      return strQ(
        '${dec(aa, pa)} × ${dec(bb, pb)} = ?',
        dec(aa * bb, pa + pb),
        '$aa × $bb = ${aa * bb}, 소수 ${pa + pb}자리 → ${dec(aa * bb, pa + pb)}',
      );
    }),
    ...upperWordStages('초5-소곱-02', 'E5-DM-02', (r, i) {
      final w = rnd(r, 11, 49), len = rnd(r, 11, 99);
      final ww = w % 10 == 0 ? w + 1 : w, ll = len % 10 == 0 ? len + 1 : len;
      if (i % 2 == 0) {
        return WordSpec(
          prompt:
              '1m의 무게가 ${dec(ww, 1)}kg인 철근이 있어요. 이 철근 ${dec(ll, 1)}m의 무게는 몇 kg일까요?',
          answer: dec(ww * ll, 2),
          explanation: '${dec(ww, 1)} × ${dec(ll, 1)} = ${dec(ww * ll, 2)}',
          expr: '${dec(ww, 1)} × ${dec(ll, 1)}',
          wrongExprs: [
            '${dec(ww, 1)} + ${dec(ll, 1)}',
            '${dec(ww, 1)} × $ll',
            '${dec(ll, 1)} − ${dec(ww, 1)}',
          ],
          figure: ElemTableFigure(
            ['길이', '1m', '${dec(ll, 1)}m'],
            [
              ['무게', '${dec(ww, 1)}kg', '?'],
            ],
          ),
          hint: '1m의 무게 × 길이',
        );
      }
      final price = rnd(r, 12, 60) * 100;
      return WordSpec(
        prompt: '1kg에 $price원인 귤을 ${dec(ll, 1)}kg 샀어요. 귤값은 얼마일까요?',
        answer: dec(price * ll, 1),
        explanation: '$price × ${dec(ll, 1)} = ${dec(price * ll, 1)}',
        expr: '$price × ${dec(ll, 1)}',
        wrongExprs: [
          '$price + ${dec(ll, 1)}',
          '$price × $ll',
          '$price ÷ ${dec(ll, 1)}',
        ],
        figure: ElemTableFigure(
          const ['무게', '1kg', '산 양'],
          [
            ['값', '$price원', '?'],
          ],
        ),
        hint: '1kg의 값 × 무게',
      );
    }),
  ],
);

final ElemTree _g5DecMulApplied = appliedTree(
  id: '초5-소곱-응용',
  title: '소수의 곱셈 응용·심화',
  codes: const ['6수01-13'],
  summary: '곱의 소수점 위치, 어떤 수 구하기, 넓이·거리 문제를 풀어요.',
  legacy: const ['E-DM-01', 'E-DM-02', 'E-DM-03'],
  remember: '소수점 아래 자리 수를 더해요.',
  core: '1보다 작은 수를 곱하면 작아져요.',
  typePrefix: 'E5-DMX',
  titles: const ['□ 안의 수', '바르게 계산하기', '곱의 소수점', '넓이와 거리', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 11, 99), p = pick(r, const [10, 100, 1000]);
    final aa = a % 10 == 0 ? a + 1 : a;
    return numQ(
      '${dec(aa, 2)} × □ = ${dec(aa * p, 2)}',
      p,
      '소수점이 오른쪽으로 ${p == 10
          ? 1
          : p == 100
          ? 2
          : 3}칸 → $p',
    );
  },
  reverse: (r, i) {
    final x = rnd(r, 11, 99), k = rnd(r, 2, 9);
    final xx = x % 10 == 0 ? x + 1 : x;
    return strQ(
      '어떤 소수에 ${eulReul(k)} 곱해야 할 것을 잘못하여 더했더니 ${iGa(dec(xx + k * 10, 1))} 되었어요. 바르게 계산하면?',
      dec(xx * k, 1),
      '어떤 수 ${dec(xx, 1)}, ${dec(xx, 1)} × $k = ${dec(xx * k, 1)}',
    );
  },
  mix: (r, i) {
    final a = rnd(r, 11, 999), b = rnd(r, 11, 99);
    final aa = a % 10 == 0 ? a + 1 : a, bb = b % 10 == 0 ? b + 1 : b;
    return strQ(
      '$aa × $bb = ${eulReul(aa * bb)} 이용하여 ${dec(aa, 2)} × ${dec(bb, 1)}의 값을 구하세요.',
      dec(aa * bb, 3),
      '소수 두 자리 + 한 자리 = 세 자리 → ${dec(aa * bb, 3)}',
    );
  },
  twoStep: (r, i) {
    final w = rnd(r, 11, 59), h = rnd(r, 11, 59);
    final ww = w % 10 == 0 ? w + 1 : w, hh = h % 10 == 0 ? h + 1 : h;
    return strQ(
      '가로 ${dec(ww, 1)}m, 세로 ${dec(hh, 1)}m인 직사각형 모양 텃밭의 넓이는 몇 m²일까요?',
      dec(ww * hh, 2),
      '${dec(ww, 1)} × ${dec(hh, 1)} = ${dec(ww * hh, 2)}',
    );
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
    return strQ('0.$a × 0.$b = ?', dec(a * b, 2), dec(a * b, 2));
  },
  speedSeconds: 5,
);

final ElemUnit unitG5DecMul = ElemUnit(
  id: 'g5-decmul',
  grade: 5,
  term: 2,
  title: '소수의 곱셈',
  achievementCodes: const ['6수01-13'],
  trees: [_g5DecMulW, _g5DecMulD],
  applied: _g5DecMulApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 직육면체와 정육면체
// ─────────────────────────────────────────────────────────────

final ElemTree _g5Cuboid = conceptTree(
  id: '초5-직육-01',
  title: '직육면체와 정육면체의 구성 요소',
  codes: const ['6수03-03'],
  summary: '직사각형 6개로 둘러싸인 직육면체, 정사각형 6개로 둘러싸인 정육면체의 면·모서리·꼭짓점을 알아요.',
  legacy: const ['E-SOL-13'],
  intro: introScreen(
    '상자 모양은 어떤 면으로 둘러싸여 있을까요?',
    figure: const ElemCuboidFigure(w: '5cm', d: '3cm', h: '4cm'),
  ),
  teach: [
    talk(
      '직육면체',
      '직사각형 6개로 둘러싸인 도형은요?',
      '직육면체예요. 면 6개, 모서리 12개, 꼭짓점 8개예요.',
      figure: const ElemCuboidFigure(w: '5cm', d: '3cm', h: '4cm'),
    ),
    talk(
      '정육면체',
      '정사각형 6개로 둘러싸이면요?',
      '정육면체예요. 모서리 12개의 길이가 모두 같아요.',
      figure: const ElemCuboidFigure(w: '3cm', d: '3cm', h: '3cm', cube: true),
    ),
    talk('평행한 면과 수직인 면', '마주 보는 면은요?', '서로 평행하고 3쌍이에요. 한 면과 수직인 면은 4개예요.'),
  ],
  core: coreScreen('면 6 · 모서리 12 · 꼭짓점 8', '마주 보는 면 3쌍은 평행, 이웃한 면은 수직'),
  check: checkScreen(
    '직육면체의 모서리는 몇 개?',
    const ['8개', '12개', '6개'],
    1,
    '4개씩 3묶음, 12개예요.',
  ),
  stages: [
    stage('초5-직육-01', 'compute', _c, '면 · 모서리 · 꼭짓점', 10, 'E5-SOL-01-C', (
      r,
      i,
    ) {
      final w = rnd(r, 2, 20),
          d = rnd(r, 2, 20),
          h = rnd(r, 2, 20),
          s = rnd(r, 2, 25);
      return switch (i % 4) {
        0 => numQ(
          '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 모든 모서리의 길이의 합은 몇 cm일까요?',
          4 * (w + d + h),
          '($w + $d + $h) × 4 = ${4 * (w + d + h)} cm',
          figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
        ),
        1 => numQ(
          '한 모서리가 ${s}cm인 정육면체의 모든 모서리의 길이의 합은 몇 cm일까요?',
          12 * s,
          '${times(s, 12)} = ${12 * s} cm',
          figure: ElemCuboidFigure(
            w: '${s}cm',
            d: '${s}cm',
            h: '${s}cm',
            cube: true,
          ),
        ),
        2 => () {
          final k = rnd(r, 2, 9);
          final (what, n) = pick(r, const [('면', 6), ('모서리', 12), ('꼭짓점', 8)]);
          return numQ(
            '직육면체 $k개의 ${eunNeun(what)} 모두 몇 개일까요?',
            n * k,
            '한 개에 $n개, ${times(n, k)} = ${n * k}',
          );
        }(),
        _ => numQ(
          '모든 모서리의 길이의 합이 ${12 * s}cm인 정육면체의 한 모서리는 몇 cm일까요?',
          s,
          '${divide(12 * s, 12)} = $s cm',
        ),
      };
    }),
  ],
);

final ElemTree _g5Net = conceptTree(
  id: '초5-직육-02',
  title: '겨냥도와 전개도',
  codes: const ['6수03-04'],
  summary: '보이는 모서리는 실선, 보이지 않는 모서리는 점선으로 그린 겨냥도와 펼친 전개도를 알아요.',
  legacy: const ['E-SOL-14'],
  intro: introScreen(
    '상자를 모서리를 따라 잘라 펼치면 어떤 모양일까요?',
    figure: const ElemCuboidFigure(w: '4cm', d: '2cm', h: '3cm'),
  ),
  teach: [
    talk(
      '겨냥도',
      '보이지 않는 모서리는요?',
      '점선으로 그려요. 직육면체 겨냥도에서 보이지 않는 모서리는 3개, 꼭짓점은 1개예요.',
    ),
    talk('전개도', '펼친 그림은요?', '전개도예요. 잘리는 모서리는 실선, 잘리지 않는 모서리는 점선으로 그려요.'),
    talk(
      '전개도의 조건',
      '어떤 전개도가 맞을까요?',
      '면 6개, 접었을 때 겹치는 면이 없고, 만나는 모서리의 길이가 같아야 해요.',
    ),
  ],
  core: coreScreen(
    '겨냥도: 보이는 모서리 9 · 보이지 않는 모서리 3',
    '전개도를 접으면 마주 보는 면이 서로 평행해요.',
  ),
  check: checkScreen(
    '직육면체 겨냥도에서 보이는 면은 몇 개?',
    const ['2개', '3개', '6개'],
    1,
    '보이는 면은 3개예요.',
  ),
  stages: [
    stage('초5-직육-02', 'compute', _c, '겨냥도 · 전개도', 10, 'E5-SOL-02-C', (r, i) {
      final w = rnd(r, 2, 15), d = rnd(r, 2, 15), h = rnd(r, 2, 15);
      return switch (i % 4) {
        0 => () {
          final (what, n) = pick(r, const [
            ('보이는 모서리', 9),
            ('보이지 않는 모서리', 3),
            ('보이는 면', 3),
            ('보이지 않는 면', 3),
            ('보이는 꼭짓점', 7),
            ('보이지 않는 꼭짓점', 1),
          ]);
          final k = rnd(r, 1, 6);
          return numQ(
            '직육면체 겨냥도 $k개에서 ${eunNeun(what)} 모두 몇 개일까요?',
            n * k,
            '한 개에 $n개, ${times(n, k)} = ${n * k}',
          );
        }(),
        1 => numQ(
          '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 보이는 모서리의 길이의 합은 몇 cm일까요?',
          3 * (w + d + h),
          '각 길이가 3개씩: ($w + $d + $h) × 3 = ${3 * (w + d + h)}',
          figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
        ),
        2 => numQ(
          '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 보이지 않는 모서리의 길이의 합은 몇 cm일까요?',
          w + d + h,
          '$w + $d + $h = ${w + d + h}',
          figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
        ),
        _ => numQ(
          '정육면체의 전개도에서 한 면의 둘레가 ${4 * w}cm예요. 정육면체의 한 모서리는 몇 cm일까요?',
          w,
          '${divide(4 * w, 4)} = $w',
        ),
      };
    }),
  ],
);

final ElemTree _g5CuboidApplied = appliedTree(
  id: '초5-직육-응용',
  title: '직육면체와 정육면체 응용·심화',
  codes: const ['6수03-03', '6수03-04'],
  summary: '모서리 길이의 합, 끈 묶기, 전개도 둘레 문제를 풀어요.',
  legacy: const ['E-SOL-13', 'E-SOL-14'],
  remember: '같은 길이의 모서리가 4개씩 3묶음',
  core: '정육면체는 12개 모서리의 길이가 모두 같아요.',
  typePrefix: 'E5-SOLX',
  titles: const ['□ 안의 길이', '거꾸로 생각하기', '끈 묶기', '전개도의 둘레', '시간 단축 도전'],
  blank: (r, i) {
    final w = rnd(r, 2, 20), d = rnd(r, 2, 20), h = rnd(r, 2, 20);
    return numQ(
      '(□ + $d + $h) × 4 = ${4 * (w + d + h)}',
      w,
      '${4 * (w + d + h)} ÷ 4 − $d − $h = $w',
    );
  },
  reverse: (r, i) {
    final w = rnd(r, 2, 20), d = rnd(r, 2, 20), h = rnd(r, 2, 20);
    return numQ(
      '모든 모서리의 길이의 합이 ${4 * (w + d + h)}cm인 직육면체의 가로가 ${w}cm, 세로가 ${d}cm예요. 높이는 몇 cm일까요?',
      h,
      '${4 * (w + d + h)} ÷ 4 − $w − $d = $h',
    );
  },
  mix: (r, i) {
    final w = rnd(r, 5, 30),
        d = rnd(r, 5, 30),
        h = rnd(r, 3, 20),
        knot = rnd(r, 1, 4) * 5;
    return numQ(
      '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자를 끈으로 가로·세로 한 번씩 둘러 묶었어요. 매듭에 ${knot}cm를 썼다면 끈은 모두 몇 cm일까요?',
      2 * w + 2 * d + 4 * h + knot,
      '$w × 2 + $d × 2 + $h × 4 + $knot = ${2 * w + 2 * d + 4 * h + knot}',
      figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
    );
  },
  twoStep: (r, i) {
    final s = rnd(r, 2, 60);
    return numQ(
      '한 모서리가 ${s}cm인 정육면체의 전개도(정사각형 6개가 붙은 모양)의 둘레는 몇 cm일까요?',
      14 * s,
      '둘레에는 모서리 길이가 14번: ${times(s, 14)} = ${14 * s}',
    );
  },
  speed: (r, i) {
    final s = rnd(r, 2, 60);
    return numQ('정육면체 한 모서리 ${s}cm → 모서리 합 □cm', 12 * s, '${12 * s}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG5Cuboid = ElemUnit(
  id: 'g5-cuboid',
  grade: 5,
  term: 2,
  title: '직육면체와 정육면체',
  achievementCodes: const ['6수03-03', '6수03-04'],
  trees: [_g5Cuboid, _g5Net],
  applied: _g5CuboidApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 평균과 가능성
// ─────────────────────────────────────────────────────────────

/// 평균이 자연수인 자료 [n] 개.
List<int> avgData(Random r, int n, int lo, int hi) {
  final xs = [for (var k = 0; k < n - 1; k++) rnd(r, lo, hi)];
  final sum = xs.fold(0, (a, b) => a + b);
  var last = rnd(r, lo, hi);
  while ((sum + last) % n != 0) {
    last++;
  }
  return [...xs, last];
}

final ElemTree _g5Average = conceptTree(
  id: '초5-평균-01',
  title: '평균',
  codes: const ['6수04-01'],
  summary: '자료 값을 모두 더해 자료의 수로 나눈 값이 평균이에요.',
  legacy: const ['E-DATA-05', 'E-DATA-06'],
  intro: introScreen(
    '4번의 줄넘기 기록 12, 15, 9, 16회를 하나의 수로 나타내면?',
    figure: const ElemBarGraphFigure(['1회', '2회', '3회', '4회'], [12, 15, 9, 16]),
  ),
  teach: [
    talk(
      '평균',
      '고르게 하면 몇 회일까요?',
      '(12 + 15 + 9 + 16) ÷ 4 = 52 ÷ 4 = 13회예요.',
      figure: const ElemBarGraphFigure(
        ['1회', '2회', '3회', '4회'],
        [12, 15, 9, 16],
      ),
    ),
    talk('평균 비교', '자료의 수가 다른 두 모둠은요?', '평균으로 비교하면 공평해요.'),
    talk('평균으로 모르는 값', '평균이 13회일 때 합계는요?', '평균 × 자료의 수 = 13 × 4 = 52회예요.'),
  ],
  core: coreScreen('평균 = (자료 값의 합) ÷ (자료의 수)', '자료 값의 합 = 평균 × 자료의 수'),
  check: checkScreen(
    '5, 7, 9의 평균은?',
    const ['6', '7', '21'],
    1,
    '21 ÷ 3 = 7이에요.',
  ),
  stages: [
    stage('초5-평균-01', 'compute', _c, '평균 구하기', 14, 'E5-AVG-01-C', (r, i) {
      final n = rnd(r, 3, 6);
      final xs = avgData(r, n, 5, 60);
      final sum = xs.fold(0, (a, b) => a + b);
      final avg = sum ~/ n;
      final labels = [for (var k = 1; k <= n; k++) '$k회'];
      return switch (i % 3) {
        0 || 1 => numQ(
          '${xs.join(', ')}의 평균은?',
          avg,
          '(${xs.join(' + ')}) ÷ $n = $sum ÷ $n = $avg',
          figure: ElemBarGraphFigure(labels, xs, step: 5),
        ),
        _ => () {
          final miss = r.nextInt(n);
          final shown = [
            for (var k = 0; k < n; k++) k == miss ? '□' : '${xs[k]}',
          ];
          return numQ(
            '${shown.join(', ')}의 평균이 $avg일 때 □는?',
            xs[miss],
            '합계 $avg × $n = $sum, $sum − (나머지 합) = ${xs[miss]}',
          );
        }(),
      };
    }),
  ],
);

final ElemTree _g5Chance = conceptTree(
  id: '초5-평균-02',
  title: '일이 일어날 가능성',
  codes: const ['6수04-04', '6수04-05', '6수04-06'],
  summary: '가능성을 말(불가능하다~확실하다)과 수(0, 1/2, 1)로 나타내요.',
  legacy: const ['E-DATA-07', 'E-DATA-08'],
  intro: introScreen('동전을 던지면 그림 면이 나올 가능성은?'),
  teach: [
    talk(
      '말로 나타내기',
      '가능성을 말로는요?',
      '불가능하다, ~아닐 것 같다, 반반이다, ~일 것 같다, 확실하다로 나타내요.',
    ),
    talk('수로 나타내기', '수로는요?', '불가능하다는 0, 반반이다는 1/2, 확실하다는 1이에요.'),
    talk('주사위', '주사위에서 7이 나올 가능성은요?', '불가능해서 0이에요. 6 이하의 수가 나올 가능성은 1이에요.'),
  ],
  core: coreScreen('불가능 0 · 반반 1/2 · 확실 1', '가능성이 클수록 1에 가까워요.'),
  check: checkScreen(
    '흰 공만 든 주머니에서 흰 공을 꺼낼 가능성은?',
    const ['0', '1/2', '1'],
    2,
    '확실하니 1이에요.',
  ),
  stages: [
    stage('초5-평균-02', 'compute', _c, '가능성을 수로', 10, 'E5-AVG-02-C', (r, i) {
      final k = rnd(r, 2, 30);
      final events = [
        ('흰 공 $k개만 든 주머니에서 공 1개를 꺼낼 때 흰 공일 가능성', '1'),
        ('흰 공 $k개만 든 주머니에서 공 1개를 꺼낼 때 검은 공일 가능성', '0'),
        ('흰 공 $k개, 검은 공 $k개가 든 주머니에서 공 1개를 꺼낼 때 흰 공일 가능성', '1/2'),
        ('동전 $k개 중 하나를 골라 던질 때 숫자 면이 나올 가능성', '1/2'),
        ('1부터 $k까지 쓰인 카드에서 한 장을 뽑을 때 ${k + 1} 이상이 나올 가능성', '0'),
        ('1부터 $k까지 쓰인 카드에서 한 장을 뽑을 때 $k 이하가 나올 가능성', '1'),
      ];
      final (e, ans) = events[i % 6 < 3 ? i % 6 : r.nextInt(6)];
      return choiceQ(
        r,
        '$e을 수로 나타내면?',
        ans,
        const ['0', '1/2', '1'].where((x) => x != ans).toList(),
        ans == '1'
            ? '확실하니 1'
            : ans == '0'
            ? '불가능하니 0'
            : '반반이니 1/2',
        count: 3,
      );
    }),
  ],
);

final ElemTree _g5AvgApplied = appliedTree(
  id: '초5-평균-응용',
  title: '평균과 가능성 응용·심화',
  codes: const ['6수04-01', '6수04-04', '6수04-05', '6수04-06'],
  summary: '평균을 높이는 데 필요한 점수, 두 모둠의 평균, 회전판 가능성을 풀어요.',
  legacy: const ['E-DATA-05', 'E-DATA-06', 'E-DATA-07', 'E-DATA-08'],
  remember: '합계 = 평균 × 자료의 수',
  core: '가능성: 0 ≤ 가능성 ≤ 1',
  typePrefix: 'E5-AVGX',
  titles: const ['□ 안의 수', '필요한 점수', '두 모둠의 평균', '평균의 변화', '시간 단축 도전'],
  blank: (r, i) {
    final n = rnd(r, 2, 8), avg = rnd(r, 5, 90);
    return numQ(
      '평균 $avg, 자료 $n개 → 합계 □',
      avg * n,
      '${times(avg, n)} = ${avg * n}',
    );
  },
  reverse: (r, i) {
    final n = rnd(r, 3, 5), avg = rnd(r, 70, 90), target = avg + rnd(r, 1, 3);
    final need = target * (n + 1) - avg * n;
    return numQ(
      '시험 $n번의 평균이 $avg점이에요. 다음 시험까지 ${n + 1}번의 평균을 $target점으로 하려면 다음 시험에서 몇 점을 받아야 할까요?',
      need,
      '${times(target, n + 1)} − ${times(avg, n)} = $need',
    );
  },
  mix: (r, i) {
    final n1 = rnd(r, 2, 6), n2 = rnd(r, 2, 6);
    final a1 = rnd(r, 20, 60);
    var a2 = rnd(r, 20, 60);
    while ((a1 * n1 + a2 * n2) % (n1 + n2) != 0) {
      a2++;
    }
    final avg = (a1 * n1 + a2 * n2) ~/ (n1 + n2);
    return numQ(
      '가 모둠 $n1명의 평균 $a1개, 나 모둠 $n2명의 평균 $a2개예요. 두 모둠 전체의 평균은 몇 개일까요?',
      avg,
      '(${a1 * n1} + ${a2 * n2}) ÷ ${n1 + n2} = $avg',
    );
  },
  twoStep: (r, i) {
    final n = rnd(r, 3, 9), avg = rnd(r, 130, 150), up = rnd(r, 1, 2);
    final x = avg + up * (n + 1);
    return numQ(
      '$n명의 평균 키가 ${avg}cm예요. 한 명이 더 들어와 평균이 ${avg + up}cm가 되었어요. 새로 들어온 사람의 키는 몇 cm일까요?',
      x,
      '${times(avg + up, n + 1)} − ${times(avg, n)} = $x',
    );
  },
  speed: (r, i) {
    final a = rnd(r, 2, 60), b = rnd(r, 2, 60);
    final bb = (a + b).isOdd ? b + 1 : b;
    return numQ('$a, $bb의 평균 □', (a + bb) ~/ 2, '${(a + bb) ~/ 2}');
  },
  speedSeconds: 6,
);

final ElemUnit unitG5Avg = ElemUnit(
  id: 'g5-avg',
  grade: 5,
  term: 2,
  title: '평균과 가능성',
  achievementCodes: const ['6수04-01', '6수04-04', '6수04-05', '6수04-06'],
  trees: [_g5Average, _g5Chance],
  applied: _g5AvgApplied,
);
