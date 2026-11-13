import 'package:morpheusmath/features/math_training/domain/concept_theory_style.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 고등 수열 탭 개념 정리 — 등차(SEQ) · 등비(SEQ) · 시그마(SIG).
///
/// 좌 요점 / 우 설명 [DualPaneText].
/// 정수 연산 스타일: 의미 → 왜 그 식 → 예제 → 점검·다음 (3~4장).
class HighSequenceTheoryPages {
  HighSequenceTheoryPages._();

  static String d(String left, String right) => DualPaneText.encode(left, right);

  static bool hasTheory(String levelId) {
    if (levelId.startsWith('SEQ-')) {
      final n = int.tryParse(levelId.substring(4));
      return n != null && n >= 1 && n <= 27;
    }
    if (levelId.startsWith('SIG-')) {
      final n = int.tryParse(levelId.substring(4));
      return n != null && n >= 1 && n <= 24;
    }
    return false;
  }

  static String headerTitle(String levelId) {
    if (levelId.startsWith('SEQ-')) {
      final n = int.tryParse(levelId.substring(4)) ?? 0;
      return _seqTitles[n] ?? '수열 — 개념 정리';
    }
    if (levelId.startsWith('SIG-')) {
      final n = int.tryParse(levelId.substring(4)) ?? 0;
      return _sigTitles[n] ?? '시그마 — 개념 정리';
    }
    return '수열 — 개념 정리';
  }

  static List<String> pagesFor(String levelId) {
    if (levelId.startsWith('SEQ-')) {
      final n = int.tryParse(levelId.substring(4)) ?? 0;
      return switch (n) {
        1 => seq01,
        2 => seq02,
        3 => seq03,
        4 => seq04,
        5 => seq05,
        6 => seq06,
        7 => seq07,
        8 => seq08,
        9 => seq09,
        10 => seq10,
        11 => seq11,
        12 => seq12,
        13 => seq13,
        14 => geo14,
        15 => geo15,
        16 => geo16,
        17 => geo17,
        18 => geo18,
        19 => geo19,
        20 => geo20,
        21 => geo21,
        22 => geo22,
        23 => geo23,
        24 => geo24,
        25 => geo25,
        26 => seq26,
        27 => seq27,
        _ => const [],
      };
    }
    if (levelId.startsWith('SIG-')) {
      final n = int.tryParse(levelId.substring(4)) ?? 0;
      return switch (n) {
        1 => sig01,
        2 => sig02,
        3 => sig03,
        4 => sig04,
        5 => sig05,
        6 => sig06,
        7 => sig07,
        8 => sig08,
        9 => sig09,
        10 => sig10,
        11 => sig11,
        12 => sig12,
        13 => sig13,
        14 => sig14,
        15 => sig15,
        16 => sig16,
        17 => sig17,
        18 => sig18,
        19 => sig19,
        20 => sig20,
        21 => sig21,
        22 => sig22,
        23 => sig23,
        24 => sig24,
        _ => const [],
      };
    }
    return const [];
  }

  static const _seqTitles = {
    1: '등차1 — a·d와 나열',
    2: '등차2 — 나열에서 a·d',
    3: '등차3 — n번째 항',
    4: '등차4 — 일반항',
    5: '등차5 — 등차중항',
    6: '등차6 — 연립',
    7: '등차7 — 합(짝수 항)',
    8: '등차9 — 부호가 바뀌는 항',
    9: '등차8 — 합(첫·끝 항)',
    10: '등차10 — 합의 최대·최소',
    11: '등차11 — Sₙ으로 항',
    12: '등차12 — Sₙ으로 일반항',
    13: '등차13 — 상수항 있는 Sₙ',
    14: '등비1 — a·r와 n번째 항',
    15: '등비4 — 등비중항',
    16: '등비5 — 등비수열의 합',
    17: '등비6 — Sₙ으로 등비항',
    18: '등비2 — 공비 구하기',
    19: '등비3 — a₁과 r',
    20: '등비8 — 합에서 공비',
    21: '등비9 — 무한등비급수',
    22: '등비10 — 등비 활용',
    23: '등비11 — 원리합계',
    24: '등비7 — Sₙ=arⁿ−b',
    25: '등비12 — 원리합계2',
    26: '점화식',
    27: '수학적 귀납법',
  };

  static const _sigTitles = {
    1: '시그마1 — 의미',
    2: '시그마2 — 전개',
    3: '시그마3 — 상수 합',
    4: '시그마5 — 자연수 합',
    5: '시그마17 — 제곱 합',
    6: '시그마14 — 일차식의 합',
    7: '시그마7 — 시작값이 다른 합',
    8: '시그마13 — 등차와 시그마',
    9: '시그마10 — 성질',
    10: '시그마23 — 오류 찾기',
    11: '시그마20 — 세제곱 합',
    12: '시그마15 — 홀수 합',
    13: '시그마12 — 첨자 변경',
    14: '시그마24 — 합에서 n',
    15: '시그마9 — 정수배',
    16: '시그마21 — 다항식',
    17: '시그마22 — 같은 합 표현',
    18: '시그마6 — 자연수 부분 합',
    19: '시그마4 — 항의 개수',
    20: '시그마8 — 분할',
    21: '시그마16 — 짝수 합',
    22: '시그마18 — 제곱 합의 정수배',
    23: '시그마19 — 제곱 부분 합',
    24: '시그마11 — 합·차',
  };

  // ═══════════════════════════════════════════════════════════
  // 등차 SEQ-01~13
  // ═══════════════════════════════════════════════════════════

  /// 등차1 — a·d와 나열: 같은 칸씩 계단 오르기
  static final seq01 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등차수열\n'
        '= \'같은 칸씩\' 이동\n\n'
        'a = 출발점(첫째항)\n'
        'd = 한 칸 높이(공차)\n'
        'an = n번째 위치',
    whatRight: '수직선·계단을 상상해.\n\n'
        '매 걸음마다 \'같은 칸 수\'만큼\n'
        '앞(+d) 또는 뒤(−d)로 가.\n\n'
        '예) 2, 5, 8, 11\n'
        '→ 출발 2, 매번 +3 칸.',
    whyLeft: 'd = (다음) − (앞)\n'
        '이웃 차 = 한 걸음 길이\n\n'
        '모든 이웃에서 d가 같으면\n'
        '등차',
    whyRight: '계단 높이가 일정해야\n'
        '등차야.\n\n'
        '10, 7, 4 → 매번 −3\n'
        '→ d = −3 (뒤로 3칸).\n\n'
        '한 구간만 다르면 등차가 아님.',
    exampleLeft: '① 2,5,8,11\n'
        '   a=2, d=3\n'
        '② 10,7,4,1\n'
        '   a=10, d=−3\n'
        '③ 4,4,4\n'
        '   a=4, d=0',
    exampleRight: '① 5−2=3, 8−5=3 ✓\n'
        '② 7−10=−3 ✓\n'
        '③ 차 0 = 제자리 걸음\n\n'
        '미리보기:\n'
        'an = a+(n−1)d\n'
        '(n번째 = 출발 + (n−1)걸음)',
    checkLeft: '【4. 점검·다음】\n'
        '· a는 맨 앞인가?\n'
        '· d가 모든 이웃에서 같은가?\n'
        '· +d / −d 방향을 읽었는가?',
    checkRight: '다음: 나열만 보고 a·d를\n'
        '스스로 읽기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차2 — 나열에서 a·d
  static final seq02 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: '나열 → a, d 읽기\n\n'
        'a = 첫 항\n'
        'd = a₂ − a₁\n'
        '  = a₃ − a₂ = …',
    whatRight: '이미 나열된 칸들을 보고\n'
        '출발점·걸음 길이를\n'
        '역으로 찾아내.\n\n'
        '한 줄: 보이는 줄 → a·d.',
    whyLeft: '검산은 \'두 구간 이상\'\n\n'
        'd₁ = a₂−a₁\n'
        'd₂ = a₃−a₂\n'
        'd₁=d₂ 이어야 등차',
    whyRight: '한 구간만 보면\n'
        '우연히 같은 차처럼 보일 수 있음.\n\n'
        '세 항 이상이면\n'
        '이웃 차를 두 번 이상 비교.',
    exampleLeft: '예) 5, 11, 17, 23\n'
        'a = 5\n'
        'd = 11−5 = 6\n'
        '검산: 17−11=6 ✓',
    exampleRight: '반례) 1, 3, 6, 10\n'
        '3−1=2, 6−3=3\n'
        '→ d가 다름 → 등차 아님\n'
        '(삼각수 쪽 이야기).',
    checkLeft: '【4. 점검·다음】\n'
        '· a = 맨 앞\n'
        '· d = 이웃 차 (여러 구간)\n'
        '· 등차 여부 판정',
    checkRight: '다음: n번째 칸을\n'
        '나열 없이 식으로.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차3 — n번째 항: (n−1)걸음
  static final seq03 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: 'n번째 항 an\n\n'
        'an = a + (n−1)d\n\n'
        'n=1 → a\n'
        'n=2 → a+d',
    whatRight: '1번째: 출발점 a\n'
        '2번째: 1걸음 후 a+d\n'
        '3번째: 2걸음 후 a+2d\n'
        '…\n'
        'n번째: (n−1)걸음 후.\n\n'
        '걸음 횟수 = n−1.',
    whyLeft: '왜 (n−1)인가?\n\n'
        '항이 n개일 때\n'
        '이웃 사이는 n−1개',
    whyRight: '계단 그림:\n'
        '■──■──■──■  (4칸)\n'
        '  1  2  3     (3걸음)\n\n'
        '칸 수 n, 걸음 수 n−1.\n'
        '그래서 (n−1)d.',
    exampleLeft: 'a=3, d=4\n'
        'a₅ = 3+(5−1)·4\n'
        '   = 3+16 = 19',
    exampleRight: '나열: 3, 7, 11, 15, 19\n'
        '→ 5번째 = 19 ✓\n\n'
        '나열 없이도 n만으로\n'
        '바로 계산 가능.',
    checkLeft: '【4. 점검·다음】\n'
        '· (n−1)을 1로 쓰지 않았나?\n'
        '· d 부호(+ 앞 / − 뒤)\n'
        '· n=1일 때 an=a 인지',
    checkRight: '다음: 일반항 식으로 쓰기\n'
        '· 두 조건으로 a,d.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차4 — 일반항
  static final seq04 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 쓰나',
    whatLeft: '일반항 식\n\n'
        'an = a+(n−1)d\n'
        '또는\n'
        'an = dn + b\n'
        '(b = a−d)',
    whatRight: '모든 n에 대해 같은 규칙으로\n'
        '칸 높이를 말하는 식.\n\n'
        '“n을 넣으면 그 항”\n'
        '이 되는 한 줄.',
    whyLeft: '조건 두 개 → a,d\n\n'
        '예) a₃, a₇ 이 주어지면\n'
        '두 식으로 연립',
    whyRight: '점 두 개로 직선 기울기·절편을\n'
        '정하는 것과 같아.\n\n'
        '등차 일반항은 n에 대한\n'
        '\'일차식\' (기울기 d).',
    exampleLeft: 'a₃=11, a₇=23\n'
        'a+2d=11\n'
        'a+6d=23\n'
        '→ 4d=12, d=3\n'
        '→ a=5\n'
        'an=5+(n−1)·3',
    exampleRight: '정리: an=3n+2\n'
        '(5+(n−1)·3=3n+2)\n\n'
        '검산: n=3 → 11, n=7 → 23 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· 일반항을 n의 식으로?\n'
        '· 두 조건 대입 검산\n'
        '· dn+b 꼴로도 쓸 수 있나',
    checkRight: '다음: 세 수의 가운데\n'
        '(등차중항).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차5 — 등차중항: 가운데 = 양 끝 평균
  static final seq05 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: 'a, b, c 가 등차\n'
        '⇔ 2b = a+c\n\n'
        'b = (a+c)/2\n'
        '(등차중항)',
    whatRight: '세 칸이 같은 걸음이면\n'
        '가운데 칸은 양 끝의\n'
        '\'평균 위치\'이야.\n\n'
        '수직선에서 a와 c의 중점 = b.',
    whyLeft: '왜 2b=a+c?\n\n'
        'b−a = c−b (=d)\n'
        '→ 2b = a+c',
    whyRight: '같은 칸씩 두 번:\n'
        'a ──d──▶ b ──d──▶ c\n\n'
        '왼쪽 걸음 = 오른쪽 걸음\n'
        '→ 가운데가 평균.',
    exampleLeft: '① 4, □, 10 등차\n'
        '   □=(4+10)/2=7\n'
        '② 2b=3+11 → b=7\n'
        '③ 판정: 5,8,12?\n'
        '   2·8=16, 5+12=17 ≠',
    exampleRight: '① d=3: 4,7,10 ✓\n'
        '② 3,7,11 등차 ✓\n'
        '③ 등차 아님\n\n'
        '미지 중항·세 수 판정에 사용.',
    checkLeft: '【4. 점검·다음】\n'
        '· 가운데 = 평균?\n'
        '· 2b와 a+c 비교\n'
        '· 부호·분수 중항도 동일',
    checkRight: '다음: an, am 두 식으로\n'
        'a·d 연립.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차6 — 연립
  static final seq06 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: 'an, am 두 조건\n'
        '→ a, d 구하기\n\n'
        'an = a+(n−1)d\n'
        'am = a+(m−1)d',
    whatRight: '서로 다른 두 층의 높이가\n'
        '주어지면, 출발·걸음 길이를\n'
        '동시에 맞춰.\n\n'
        '연립방정식.',
    whyLeft: '가감법\n\n'
        'an − am\n'
        '= (n−m)d\n'
        '→ d → a',
    whyRight: '두 층의 높이 차\n'
        '= (층 수 차)×한 층 높이 d.\n\n'
        '예) 3층과 7층 차 = 4d.',
    exampleLeft: 'a₃=8, a₇=20\n'
        'a+2d=8\n'
        'a+6d=20\n'
        '빼면 4d=12 → d=3\n'
        'a+6=8 → a=2',
    exampleRight: 'an=2+(n−1)·3=3n−1\n'
        '검산: a₃=8, a₇=20 ✓\n\n'
        'm>n 이어도 |n−m| 로 정리.',
    checkLeft: '【4. 점검·다음】\n'
        '· 빼서 d 먼저?\n'
        '· (n−1)d 계수 확인\n'
        '· 한 식에 대입해 a',
    checkRight: '다음: 항들의 합 Sₙ\n'
        '(짝 지으며 넓이 감각).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차7 — 합(짝수 항): 쌍의 합 일정
  static final seq07 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등차 n항의 합 Sₙ\n\n'
        'Sₙ = n(a+l)/2\n'
        'l = an (끝항)\n\n'
        'Sₙ = n{2a+(n−1)d}/2',
    whatRight: '앞·뒤를 짝지으면\n'
        '각 쌍의 합이 같아.\n\n'
        '합 = (쌍의 합)×(쌍 개수).\n'
        '직사각형 넓이 감각.',
    whyLeft: '왜 n(a+l)/2 ?\n\n'
        'a + l = a₂ + aₙ₋₁ = …\n'
        '쌍 합 = a+l\n'
        '쌍 수 = n/2',
    whyRight: '예) 1+2+3+4\n'
        '(1+4)+(2+3)=5+5\n'
        '→ 5×2 = 10\n'
        '= 4·(1+4)/2.\n\n'
        '홀수 개여도 가운데 항이\n'
        '평균이 되어 같은 식.',
    exampleLeft: 'a=2, d=3, n=6\n'
        'l=a₆=2+5·3=17\n'
        'S₆=6(2+17)/2=57\n\n'
        '또는\n'
        '6{4+5·3}/2=57',
    exampleRight: '두 공식은 같은 말:\n'
        'l = a+(n−1)d 대입.\n\n'
        '첫째·끝이 보이면\n'
        'n(a+l)/2 가 빠름.',
    checkLeft: '【4. 점검·다음】\n'
        '· n, a, l(또는 d) 확인\n'
        '· /2 를 빼먹지 않았나\n'
        '· 짝 짓기 검산 가능한가',
    checkRight: '다음: 부호가 바뀌는 항\n'
        '(0을 지나는 순간).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차9(SEQ-08) — 부호가 바뀌는 항
  static final seq08 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등차에서 0 근처\n'
        '부호가 바뀌는 항\n\n'
        'an = a+(n−1)d\n'
        '가 0을 지날 때',
    whatRight: '계단이 0을 가로지르면\n'
        '양수 층 → 음수 층\n'
        '(또는 반대)으로 바뀌어.\n\n'
        '양의 항·음의 항 개수 문제.',
    whyLeft: '경계 찾기\n\n'
        'a+(n−1)d = 0\n'
        '또는 부등\n'
        'an > 0 , an ≤ 0',
    whyRight: 'd<0 이면 내려가는 계단:\n'
        '어느 순간 바닥(0) 이하.\n\n'
        '그 n을 풀면\n'
        '양·음 구간의 개수를 세.',
    exampleLeft: 'a=10, d=−3\n'
        'an=10−3(n−1)\n'
        'an>0 → 10−3(n−1)>0\n'
        '→ n−1 < 10/3\n'
        '→ n ≤ 4',
    exampleRight: '항: 10,7,4,1,−2,…\n'
        '양: 4개 (n=1~4)\n'
        '첫 음: n=5 (−2)\n\n'
        '개수·몇 번째 음수항 유형.',
    checkLeft: '【4. 점검·다음】\n'
        '· d 부호(오름/내림)\n'
        '· 등호 포함 여부\n'
        '· an=0 인 항 처리',
    checkRight: '다음: 합 공식\n'
        '첫·끝만 보일 때.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차8(SEQ-09) — 합(첫·끝 항)
  static final seq09 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '합 · 첫·끝\n\n'
        'Sₙ = n(첫째+끝)/2\n\n'
        '끝 = an',
    whatRight: '출발 높이와 도착 높이만\n'
        '알면, 중간 계단을 다\n'
        '나열하지 않아도 합을\n'
        '구할 수 있어.',
    whyLeft: '등차7과 같은 짝 짓기\n\n'
        '첫째+끝 = 모든 쌍의 합\n'
        '× n/2',
    whyRight: '평균 높이 × 항 개수.\n\n'
        '평균 = (첫째+끝)/2\n'
        '→ 직사각형 넓이\n'
        '  = 평균×가로(n).',
    exampleLeft: '첫째 5, 끝 25, n=6\n'
        'S = 6(5+25)/2 = 90',
    exampleRight: '검산: a=5,d=4 이면\n'
        '5+9+13+17+21+25=90 ✓\n\n'
        '끝이 보이면 이 공식이 최속.',
    checkLeft: '【4. 점검·다음】\n'
        '· n을 맞게 세었나\n'
        '· 끝항이 정말 an인가\n'
        '· (첫째+끝)/2 ×n',
    checkRight: '다음: 부분합이 커지다 줄 때\n'
        '최대·최소.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차10 — 합의 최대·최소
  static final seq10 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: 'Sₙ 최대·최소\n\n'
        '부분합이 커지다 줄면\n'
        '최대 Sₙ 존재\n\n'
        'Sₙ − Sₙ₋₁ = an',
    whatRight: '가방에 동전을 넣을 때\n'
        '양수 항 = 넣는 돈\n'
        '음수 항 = 꺼내는 돈.\n\n'
        '꺼내기 직전 합이 최대 후보.',
    whyLeft: 'an > 0 → S 증가\n'
        'an < 0 → S 감소\n'
        'an = 0 → S 유지',
    whyRight: 'd<0 이면 언젠가 an≤0.\n\n'
        '마지막 양수 항까지 더한 S,\n'
        '또는 an=0 인 곳이\n'
        '최대 후보.\n'
        '(문제 조건에 맞게 비교)',
    exampleLeft: 'a=8, d=−3\n'
        '항: 8,5,2,−1,−4,…\n'
        'S₁=8, S₂=13, S₃=15\n'
        'S₄=14 → 최대 S₃=15',
    exampleRight: 'an>0 인 동안만 합이 증가.\n'
        'a₃=2>0, a₄=−1<0\n'
        '→ S₃ 이 최대.\n\n'
        '최소는 보통 더 긴 꼬리 쪽.',
    checkLeft: '【4. 점검·다음】\n'
        '· an 부호 변화를 찾았나\n'
        '· Sₙ−Sₙ₋₁=an 사용\n'
        '· 경계 n을 비교했나',
    checkRight: '다음: 합 공식에서\n'
        '항을 되돌리기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차11 — Sₙ으로 항
  static final seq11 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '합 → 항 복원\n\n'
        'a₁ = S₁\n'
        'an = Sₙ − Sₙ₋₁\n'
        '(n≥2)',
    whatRight: '누적 높이 Sₙ 에서\n'
        '한 칸 전 누적 Sₙ₋₁ 을 빼면\n'
        '그 칸의 높이 an.\n\n'
        '층 높이 = 누적 차.',
    whyLeft: '정의상\n'
        'Sₙ = a₁+…+an\n'
        'Sₙ₋₁ = a₁+…+aₙ₋₁\n'
        '→ 차 = an',
    whyRight: '엘리베이터 표시:\n'
        'n층 누적 − (n−1)층 누적\n'
        '= n층에서 오른 칸 수.',
    exampleLeft: 'Sₙ = n²\n'
        'a₁=S₁=1\n'
        'a₃=S₃−S₂\n'
        '  =9−4=5',
    exampleRight: '홀수 수열: 1,3,5,7,…\n'
        'aₙ=2n−1\n'
        'Sₙ=n² 와 맞음.\n\n'
        'S가 다항이면 항도 다항식.',
    checkLeft: '【4. 점검·다음】\n'
        '· n=1 은 S₁ 따로\n'
        '· n≥2 는 차\n'
        '· 대입 실수 주의',
    checkRight: '다음: 차로 일반항 꼴까지\n'
        '정리하기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차12 — Sₙ으로 일반항
  static final seq12 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 쓰나',
    whatLeft: 'Sₙ → 일반항 an\n\n'
        'an = Sₙ − Sₙ₋₁\n'
        '정리 → a+(n−1)d 꼴',
    whatRight: '합이 등차의 합이면\n'
        '항은 \'일차식\'이 돼.\n\n'
        'S가 이차 → an은 일차\n'
        '(최고차 하나 내려감).',
    whyLeft: '등차 합\n'
        'Sₙ = n{2a+(n−1)d}/2\n'
        '는 n의 이차식\n'
        '→ 차하면 일차 an',
    whyRight: '넓이(이차)의 한 칸 증가분\n'
        '→ 테두리 한 줄(일차).\n\n'
        '차 연산 = 이산 미분.',
    exampleLeft: 'Sₙ=n(n+1)\n'
        'a₁=2\n'
        'an (n≥2):\n'
        'n(n+1)−(n−1)n\n'
        '= n{(n+1)−(n−1)}\n'
        '= 2n',
    exampleRight: '정리: an=2n (n≥1 검산)\n'
        'a₁=2 ✓ → 등차 a=2,d=2.\n\n'
        '상수항 있는 Sₙ 은 다음.',
    checkLeft: '【4. 점검·다음】\n'
        '· Sₙ₋₁ 대입 시 (n−1)\n'
        '· a₁=S₁ 확인\n'
        '· 일차 꼴로 정리',
    checkRight: '다음: Sₙ=An²+Bn+C\n'
        '(상수 C 주의).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등차13 — 상수항 있는 Sₙ
  static final seq13 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 주의하나',
    whatLeft: 'Sₙ = An²+Bn+C\n'
        'C≠0 가능\n\n'
        'a₁ = S₁\n'
        'an = Sₙ−Sₙ₋₁',
    whatRight: 'C가 있으면\n'
        '“순수 등차 합”이 아닐 수 있음.\n\n'
        '항상 차로 항을 확인하고\n'
        '등차인지 판정.',
    whyLeft: '순수 등차 합은\n'
        'S₀=0 이어야 함\n'
        '(항 0개 → 합 0)\n'
        '→ 보통 C=0',
    whyRight: 'C≠0 이면 n=0 형식 합이\n'
        '0이 아님 → 보정 상수.\n\n'
        '그래도 an=Sₙ−Sₙ₋₁ 정의는\n'
        '그대로 성립.',
    exampleLeft: 'Sₙ=n²+n+2\n'
        'a₁=S₁=4\n'
        'an=Sₙ−Sₙ₋₁\n'
        '  =[n²+n+2]\n'
        '   −[(n−1)²+(n−1)+2]\n'
        '  =2n',
    exampleRight: 'an=2n (n≥2),\n'
        'a₁=4 ≠ 2·1\n'
        '→ n=1만 어긋남 가능.\n\n'
        '문제마다 a₁과 일반 식을\n'
        '구분해 적기.',
    checkLeft: '【4. 점검·다음】\n'
        '· C 유무 확인\n'
        '· a₁=S₁ 필수\n'
        '· 차로 an 후 등차 판정',
    checkRight: '등차 마무리.\n'
        '다음 줄기: 등비수열.\n\n'
        '「문제 시작」으로 연습!',
  );

  // ═══════════════════════════════════════════════════════════
  // 등비 SEQ-14~25
  // ═══════════════════════════════════════════════════════════

  /// 등비1 — a·r와 n번째 항: 같은 배율
  static final geo14 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등비수열\n'
        '= \'같은 배율\'로 키우기\n\n'
        'a₁ = 첫째\n'
        'r = 공비\n'
        'an = a₁ rⁿ⁻¹',
    whatRight: '등차는 같은 칸 더하기.\n'
        '등비는 같은 배로 곱하기.\n\n'
        '예) 3,6,12,24 → 매번 ×2.\n'
        '복사기 배율 r.',
    whyLeft: '왜 rⁿ⁻¹?\n\n'
        '1번째: 곱 0번 → a₁\n'
        '2번째: ×r 한 번\n'
        'n번째: ×r 을 (n−1)번',
    whyRight: '계단 대신 \'배율 스위치\'\n'
        '를 (n−1)번 누른 결과.\n\n'
        '등차의 (n−1)걸음과\n'
        '같은 자리 구조.',
    exampleLeft: 'a₁=3, r=2\n'
        'a₅=3·2⁴=3·16=48\n\n'
        '나열: 3,6,12,24,48',
    exampleRight: 'r=1/2 이면 절반씩 축소.\n'
        'r=−2 이면 부호 교대·확대.\n\n'
        '곱하면 다음 항.',
    checkLeft: '【4. 점검·다음】\n'
        '· 지수 n−1 인가?\n'
        '· r 부호·분수\n'
        '· a₁≠0 가정 흔함',
    checkRight: '다음: 등비중항\n'
        '(가운데 제곱=양 끝 곱).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비4(SEQ-15) — 등비중항
  static final geo15 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: 'a, b, c 등비\n'
        '⇔ b² = ac\n'
        '(부호 조건)\n\n'
        'b = 등비중항',
    whatRight: '세 수가 같은 배율이면\n'
        '가운데 제곱 = 양 끝 곱.\n\n'
        '기하평균: |b|=√(ac)\n'
        '(양수일 때).',
    whyLeft: 'b/a = c/b = r\n'
        '→ b² = ac',
    whyRight: '같은 배율 두 번:\n'
        'a ×r→ b ×r→ c\n\n'
        '비율이 같으므로\n'
        '교차 곱 b²=ac.',
    exampleLeft: '① 2, □, 8 등비(양)\n'
        '   □²=16 → □=4\n'
        '   (□=−4 는 부호 별도)\n'
        '② 판정: 3,6,12 → 36=36 ✓',
    exampleRight: 'b=0 이면 a·c=0 필요\n'
        '(특수 경우).\n\n'
        '음수 공비면 중항 부호를\n'
        '문제 조건으로 고름.',
    checkLeft: '【4. 점검·다음】\n'
        '· b²와 ac 비교\n'
        '· 부호·0 처리\n'
        '· 등차중항(합)과 혼동 금지',
    checkRight: '다음: 등비 n항의 합.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비5(SEQ-16) — 등비수열의 합
  static final geo16 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등비 합 Sₙ\n\n'
        'r≠1:\n'
        'Sₙ=a₁(rⁿ−1)/(r−1)\n\n'
        'r=1: Sₙ=n a₁',
    whatRight: '같은 배율로 커진(준) 항들의\n'
        '누적 합.\n\n'
        'r=1 은 상수 수열 →\n'
        '그냥 n번 더하기.',
    whyLeft: '유도: S−rS\n\n'
        'S = a+ar+…+arⁿ⁻¹\n'
        'rS= ar+…+arⁿ\n'
        'S−rS=a−arⁿ',
    whyRight: '어긋나게 빼면 중간이 지워짐.\n\n'
        'S(1−r)=a(1−rⁿ)\n'
        '→ S=a(1−rⁿ)/(1−r)\n'
        '(같은 식, 형태 선택).',
    exampleLeft: 'a₁=2, r=3, n=4\n'
        'S=2(3⁴−1)/(3−1)\n'
        ' =2(81−1)/2=80\n\n'
        '2+6+18+54=80 ✓',
    exampleRight: '0<r<1 이면\n'
        'S=a(1−rⁿ)/(1−r) 형태가\n'
        '읽기 쉬울 수 있음.\n\n'
        'r=1 은 반드시 따로.',
    checkLeft: '【4. 점검·다음】\n'
        '· r=1 분리\n'
        '· (r−1) 분모 0 금지\n'
        '· rⁿ 계산 실수',
    checkRight: '다음: 합에서 항 복원.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비6(SEQ-17) — Sₙ으로 등비항
  static final geo17 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등비 합 → 항\n\n'
        'an = Sₙ − Sₙ₋₁\n'
        '(등차와 같은 차 규칙)',
    whatRight: '누적 합의 증가분 = 그 항.\n'
        '등비여도 정의는 동일.\n\n'
        'S가 등비 합 꼴이면\n'
        'an = a₁ rⁿ⁻¹.',
    whyLeft: 'Sₙ=a₁(rⁿ−1)/(r−1)\n'
        '차하면\n'
        'an=a₁ rⁿ⁻¹',
    whyRight: '합 공식에 이미 곱셈 성장이\n'
        '들어 있으므로,\n'
        '한 칸 차는 공비 거듭제곱.',
    exampleLeft: 'Sₙ=3(2ⁿ−1)\n'
        '(a₁=3,r=2 꼴)\n'
        'a₁=S₁=3\n'
        'a₄=S₄−S₃\n'
        ' =3(16−1)−3(8−1)\n'
        ' =45−21=24',
    exampleRight: '3·2³=24 ✓\n\n'
        '상수 보정이 섞인 Sₙ 은\n'
        'SEQ-24에서 다룸.',
    checkLeft: '【4. 점검·다음】\n'
        '· a₁=S₁\n'
        '· 차로 an\n'
        '· 이웃 비로 r 검산',
    checkRight: '다음: 공비 r만 읽기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비2(SEQ-18) — 공비 구하기
  static final geo18 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: '공비 r\n\n'
        'r = aₙ₊₁ / aₙ\n'
        '(aₙ ≠ 0)',
    whatRight: '이웃 두 항의 비.\n'
        '등차의 \'차\' 자리에\n'
        '등비의 \'비\'가 와.\n\n'
        '같은 배율인지 확인.',
    whyLeft: 'an = a₁ rⁿ⁻¹\n'
        'aₙ₊₁ = a₁ rⁿ\n'
        '→ 비 = r',
    whyRight: '한 단계 더 배율을 곱한 것이\n'
        '다음 항이므로\n'
        '다음/지금 = r.',
    exampleLeft: '① 5,10,20 → r=2\n'
        '② 8,−4,2 → r=−1/2\n'
        '③ 검산: 여러 구간 비',
    exampleRight: '부호·분수 공비 주의.\n'
        '0이 끼면 나눗셈 불가\n'
        '(별도 경우).\n\n'
        '세 항 이상이면 비 두 번 비교.',
    checkLeft: '【4. 점검·다음】\n'
        '· 나눗셈 방향 (뒤/앞)\n'
        '· 부호\n'
        '· 여러 구간 일치',
    checkRight: '다음: a₁과 r 연립.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비3(SEQ-19) — a₁과 r
  static final geo19 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: '두 조건으로\n'
        'a₁, r 연립\n\n'
        'an = a₁ rⁿ⁻¹',
    whatRight: '서로 다른 두 층의 값이 있으면\n'
        '출발 크기·배율을 동시에 맞춤.\n\n'
        '등차 연립의 등비 버전.',
    whyLeft: '비로 r 먼저\n\n'
        'a_m / a_n\n'
        '= rᵐ⁻ⁿ\n'
        '→ r → a₁',
    whyRight: '같은 a₁을 약분하면\n'
        '배율의 거듭제곱만 남음.\n\n'
        '예) a₅/a₂ = r³.',
    exampleLeft: 'a₂=6, a₅=48\n'
        'a₁r=6\n'
        'a₁r⁴=48\n'
        '→ r³=8 → r=2\n'
        '→ a₁=3',
    exampleRight: 'an=3·2ⁿ⁻¹\n'
        '검산: a₂=6, a₅=48 ✓\n\n'
        '음수 r·분수 r도 같은 비 전략.',
    checkLeft: '【4. 점검·다음】\n'
        '· 지수 m−n\n'
        '· r의 실수해·부호\n'
        '· a₁ 대입 검산',
    checkRight: '다음: 합 수치에서 r 방정식.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비8(SEQ-20) — 합에서 공비
  static final geo20 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: 'Sₙ 식 + 수치\n'
        '→ r 방정식\n\n'
        'Sₙ=a₁(rⁿ−1)/(r−1)',
    whatRight: '합의 크기를 알 때\n'
        '배율 r을 역으로 찾아.\n\n'
        '고차 방정식이 될 수 있음.',
    whyLeft: 'r=1 별도 검사\n'
        '그다음 공식 대입\n'
        '→ 다항 방정식',
    whyRight: '분모 (r−1) 때문에\n'
        '양변에 (r−1)을 곱해\n'
        '정리하는 습관.\n\n'
        '불해·외근 검산 필수.',
    exampleLeft: 'a₁=1, n=3, S₃=7\n'
        '1+r+r²=7\n'
        'r²+r−6=0\n'
        '(r−2)(r+3)=0\n'
        'r=2 (또는 −3)',
    exampleRight: '문제 조건(양수 r 등)으로\n'
        '해 선택.\n\n'
        'r=1이면 S=n a₁ 로 먼저 확인.',
    checkLeft: '【4. 점검·다음】\n'
        '· r=1 먼저\n'
        '· 양변 정리·인수분해\n'
        '· 해를 S에 재대입',
    checkRight: '다음: |r|<1 무한합.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비9(SEQ-21) — 무한등비급수
  static final geo21 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '무한등비급수\n\n'
        '|r|<1 일 때\n'
        'S = a₁/(1−r)\n\n'
        '|r|≥1 → 발산',
    whatRight: '끝없이 같은 배율로 더할 때\n'
        '합이 한 값으로 모이는가?\n\n'
        '축소 복사(|r|<1)만 수렴.',
    whyLeft: '부분합\n'
        'Sₙ=a₁(1−rⁿ)/(1−r)\n'
        'n→∞ 에서\n'
        'rⁿ→0 (|r|<1)',
    whyRight: '매번 절반씩 줄면\n'
        '남은 꼬리가 0으로 사라짐.\n\n'
        '|r|≥1 이면 꼬리가 안 줄어\n'
        '합이 한없이 커지거나 진동.',
    exampleLeft: 'a₁=1, r=1/2\n'
        'S=1/(1−1/2)=2\n\n'
        '1+1/2+1/4+…→2',
    exampleRight: '직관: 길이 2인 막대를\n'
        '1 + 1/2 + 1/4 + … 로\n'
        '채우는 그림.\n\n'
        '수렴 조건 |r|<1 필수!',
    checkLeft: '【4. 점검·다음】\n'
        '· |r|<1 확인했나\n'
        '· S=a₁/(1−r)\n'
        '· 발산 단정 기준',
    checkRight: '다음: 문장 → a₁,r 모델.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비10(SEQ-22) — 등비 활용
  static final geo22 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등비 활용\n\n'
        '배수·감소율\n'
        '문장 → a₁, r\n'
        '→ an 또는 Sₙ',
    whatRight: '매해 일정 \'비율\'로\n'
        '늘거나 줄면 등비.\n\n'
        '등차(일정 칸)와 구분:\n'
        '비율이면 등비.',
    whyLeft: '증가율 p% →\n'
        'r = 1 + p/100\n'
        '감소율 p% →\n'
        'r = 1 − p/100',
    whyRight: '원본에 비율을 곱하는 것이\n'
        '한 해의 변화.\n\n'
        'n년 후 = 곱을 n번\n'
        '(또는 n−1번: 시점 정의 주의).',
    exampleLeft: '초항 100, 매년 10% 증가\n'
        'r=1.1\n'
        '3년 후(4번째 항 등\n'
        ' 시점 정의에 맞게)\n'
        '100·(1.1)ⁿ',
    exampleRight: '감소 20%: r=0.8\n'
        '반감에 가깝게 줄어듦.\n\n'
        '문장에서 \'몇 년 후\'가\n'
        '곱 횟수인지 표시.',
    checkLeft: '【4. 점검·다음】\n'
        '· 비율 → r 변환\n'
        '· 시점·항 번호\n'
        '· 등차와 혼동 금지',
    checkRight: '다음: 원리합계(복리).\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비11(SEQ-23) — 원리합계
  static final geo23 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '원리합계(복리)\n\n'
        '원금 P, 이율 r\n'
        'n년 후\n'
        'P(1+r)ⁿ',
    whatRight: '이자가 원금에 붙고\n'
        '그 합이 다시 이자를 낳음\n'
        '→ 매년 ×(1+r).\n\n'
        '복리 = 등비.',
    whyLeft: '1년 후: P(1+r)\n'
        '2년 후: P(1+r)²\n'
        '…\n'
        'n년 후: P(1+r)ⁿ',
    whyRight: '단리(등차 느낌)와 다름:\n'
        '단리는 이자만 일정 칸,\n'
        '복리는 배율이 누적.\n\n'
        '매기 납입 합은 등비 급수.',
    exampleLeft: 'P=100만, r=0.05\n'
        '2년 후\n'
        '100·(1.05)²\n'
        '=100·1.1025\n'
        '=110.25만',
    exampleRight: '매년 초에 A씩 납입 n년:\n'
        '합 = A(1+r)ⁿ+…+A(1+r)\n'
        '등비 합 공식.\n\n'
        '(문제 시점 정의 주의)',
    checkLeft: '【4. 점검·다음】\n'
        '· (1+r)ⁿ 지수\n'
        '· 단리/복리 구분\n'
        '· 원·만 단위',
    checkRight: '다음: Sₙ=arⁿ−b 형.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비7(SEQ-24) — Sₙ=arⁿ−b
  static final geo24 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: 'Sₙ = arⁿ − b\n'
        '상수 보정형\n\n'
        '→ an = Sₙ−Sₙ₋₁\n'
        '→ r 찾기',
    whatRight: '순수 등비 합에 상수가 섞인\n'
        '형태가 자주 나와.\n\n'
        '차로 항을 본 뒤\n'
        '이웃 비로 r 확인.',
    whyLeft: '순수 합\n'
        'a₁(rⁿ−1)/(r−1)\n'
        '을 정리하면\n'
        'A rⁿ − A 꼴\n'
        '→ 일반화 arⁿ−b',
    whyRight: 'b≠A 이면 보정이 있음.\n'
        '그래도 an 차는 유효.\n\n'
        'an / aₙ₋₁ → r (가능 시).',
    exampleLeft: 'Sₙ=2·3ⁿ − 2\n'
        'a₁=S₁=4\n'
        'an=Sₙ−Sₙ₋₁\n'
        '  =2·3ⁿ−2·3ⁿ⁻¹\n'
        '  =2·3ⁿ⁻¹(3−1)\n'
        '  =4·3ⁿ⁻¹',
    exampleRight: '등비: a₁=4, r=3.\n'
        '검산: S 공식과 맞는지\n'
        '소 n으로 확인.\n\n'
        '상수 보정 있어도 차는 안전.',
    checkLeft: '【4. 점검·다음】\n'
        '· 차로 an\n'
        '· 비로 r\n'
        '· a₁=S₁',
    checkRight: '다음: 물가·이자 비교.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 등비12(SEQ-25) — 원리합계2
  static final geo25 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '원리합계2\n\n'
        '물가·이자 비교\n'
        '실질 가치\n'
        '두 등비 비교',
    whatRight: '저축은 이자 등비로 늘고\n'
        '물가는 인플레 등비로  Concurrent.\n\n'
        '같은 시점에서 두 성장을\n'
        '나란히 비교해.',
    whyLeft: '가격: P₀(1+i)ⁿ\n'
        '저축: S₀(1+r)ⁿ\n'
        '실질 ≈ 저축/물가\n'
        '배율 (1+r)/(1+i)',
    whyRight: '어느 배가 더 빠른가?\n'
        '→ r과 i 비교.\n\n'
        '표·연도별 값을 나란히 두고\n'
        '격차를 읽어.',
    exampleLeft: '저축 연 5%, 물가 2%\n'
        '실질 성장 감각\n'
        '≈ (1.05/1.02)−1\n'
        '≈ 2.9%대',
    exampleRight: '문제: n년 후 가격·잔액\n'
        '각각 등비로 계산 후 비교.\n\n'
        '반올림·단위(원) 주의.',
    checkLeft: '【4. 점검·다음】\n'
        '· 두 r 구분 (이자/물가)\n'
        '· 같은 n으로 비교\n'
        '· 실질 vs 명목',
    checkRight: '등비 줄기 마무리.\n'
        '시그마(∑)로 이어져.\n\n'
        '「문제 시작」으로 연습!',
  );


  // ═══════════════════════════════════════════════════════════
  // 점화식 · 귀납법 SEQ-26~27
  // ═══════════════════════════════════════════════════════════

  /// SEQ-26 점화식 — 다음 항은 지금 항에서
  static final seq26 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
      '앞: 등차 aₙ=a+(n−1)d\n'
      '    등비 aₙ=a₁ rⁿ⁻¹\n'
      '지금: 점화식 aₙ₊₁=f(aₙ)\n'
      '한 줄: 다음 칸은 지금 칸에서 만든다',
      '등차·등비는 “n만 넣으면 그 항”인 일반항이 있었어.\n'
      '점화식은 공식 목록이 아니야. “지금 항을 알면 다음 항을 만드는 규칙”이야.\n'
      '계단을 한 칸씩 오르는 설명서이지, 꼭대기 층수를 바로 읽는 표가 아니야.\n'
      '왜 배우나? 규칙을 일반항으로 바꾸면 a₁₀₀ 을 99번 계산하지 않아도 돼.\n'
      '등차·등비는 이 규칙의 가장 깨끗한 두 가지 특수 경우야.',
    ),
    d(
      '【2. 정의 + 왜】\n'
      '점화식: aₙ₊₁ = f(aₙ)\n'
      '(첫째항 a₁ 이 있어야 시작)\n'
      '\n'
      '등차: aₙ₊₁ = aₙ + d\n'
      '등비: aₙ₊₁ = r aₙ\n'
      '\n'
      '한 줄: 규칙은 이웃, 일반항은 점프',
      '쉬운 말: 점화식은 “다음 = 지금을 어떻게 바꿀까”이야.\n'
      '왜 첫째항이 필요한가? 규칙만 있으면 출발점이 없어. a₁ 이 첫 칸이야.\n'
      '왜 일반항을 찾나? 규칙을 100번 적용하는 대신, n을 한 번 넣기 위해서야.\n'
      '선형 aₙ₊₁ = p aₙ + q 는 특해(상수 수열)와 동차(등비)로 나눠.\n'
      '또는 평행이동해서 등비로 바꿔. “치우침을 빼면 배율만 남는다”가 핵심이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
      '① aₙ₊₁=3aₙ, a₁=1\n'
      '   a₂=3, a₃=9, a₄=27\n'
      '   → aₙ=3ⁿ⁻¹\n'
      '\n'
      '② aₙ₊₁=aₙ+d\n'
      '   → 등차 aₙ=a₁+(n−1)d\n'
      '\n'
      '한 줄: 곱이면 등비, 더하면 등차',
      '①은 매번 ×3. 1번째에 곱 0번, n번째에 곱 (n−1)번. 그래서 3ⁿ⁻¹.\n'
      '②는 매번 +d. n번째까지 걸음은 (n−1)번. 등차 일반항이 다시 나와.\n'
      '선형 aₙ₊₁=p aₙ+q (p≠1): 상수 α=q/(1−p) 를 빼면\n'
      'bₙ=aₙ−α 는 bₙ₊₁=p bₙ. 등비로 환원.\n'
      'p=1 이면 q가 공차인 등차야. 특해+동차는 이 이동의 다른 이름이야.',
    ),
    d(
      '【4. 대화 예】\n'
      'aₙ₊₁=3aₙ, a₁=1\n'
      'aₙ = 3ⁿ⁻¹\n'
      '\n'
      'aₙ₊₁=aₙ+2, a₁=3\n'
      'aₙ = 2n+1\n'
      '\n'
      '한 줄: 몇 개를 나열한 뒤 규칙을 식으로',
      '같이 풀어 보자.\n'
      '— a₁=1, 다음=3배. a₂=3, a₃=9, a₄=27.\n'
      '— 1, 3, 9, 27. 몇 번째에 3이 몇 번 곱였나?\n'
      '— n=1 → 곱 0번 → 3⁰=1. n=4 → 곱 3번 → 27. 곧 3ⁿ⁻¹.\n'
      '다른 예. a₁=3, 다음=지금+2.\n'
      '— 3, 5, 7, 9. 등차 d=2. aₙ=3+(n−1)·2=2n+1.\n'
      '검산: n=1 → 3, n=4 → 9. 맞다.',
    ),
    d(
      '【5. 실수】\n'
      '실수: aₙ=3n 으로 쓰기\n'
      '  (정답 3ⁿ⁻¹)\n'
      '\n'
      '실수: aₙ 과 aₙ₊₁ 첨자 혼동\n'
      '\n'
      '한 줄: 곱의 횟수는 n이 아니라 n−1',
      '대화. “매번 ×3이니까 aₙ=3n”이라고?\n'
      '아니다. 3n은 등차(공차 3)이다. 1, 3, 9, 27은 3, 6, 9, 12가 아니다.\n'
      'n=1을 넣으면 3ⁿ⁻¹=1, 3n=3. 첫째항부터 어긋난다.\n'
      '\n'
      '첨자. aₙ₊₁=3aₙ 에서 n에 1을 넣으면 a₂=3a₁.\n'
      'aₙ=3aₙ₊₁ 로 뒤집으면 방향이 반대다.\n'
      '나열할 때 “지금 → 다음” 화살표를 한 번 그리면 첨자가 꼬이지 않는다.',
    ),
    d(
      '【6. 한눈에】\n'
      '· 점화식 = 다음 항 규칙\n'
      '· a₁ + 규칙 → 수열\n'
      '· ×r → 등비, +d → 등차\n'
      '· p aₙ+q 는 이동 후 등비\n'
      '· 일반항이면 n만 대입\n'
      '\n'
      '다음: 수학적 귀납법\n'
      '「문제 시작」',
      '쉬운 말 한 줄: 다음 칸은 지금 칸에서, 점프는 일반항으로.\n'
      '\n'
      '점검.\n'
      'aₙ₊₁=3aₙ, a₁=1 → aₙ=3ⁿ⁻¹ (3n 아님).\n'
      'aₙ₊₁=aₙ+d → 등차가 다시 나온다.\n'
      '\n'
      '「문제 시작」에서 점화식을 일반항·특정 항으로 바꾼다.',
    ),
  ];

  /// SEQ-27 수학적 귀납법 — 왜 두 조각인가
  static final seq27 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
      '앞: 등차·등비·점화식의 일반항\n'
      '지금: 그 식이 모든 n에서\n'
      '      참임을 보이는 방법\n'
      '한 줄: 몇 개를 확인한 것은 증명이 아니다',
      '1+2+…+n = n(n+1)/2 를 n=1, 2, 3에서 맞춰 봤다고 해서\n'
      '모든 자연수에서 참인 것은 아니야. 끝없이 확인할 수는 없어.\n'
      '수학적 귀납법은 “외울 (i)(ii)”가 아니야.\n'
      '무한히 선 도미노를 쓰러뜨리는 이유야.\n'
      '앞에서 만든 일반항·합 공식이 왜 항상 맞는지, 그 다리를 놓아.',
    ),
    d(
      '【2. 정의 + 왜】\n'
      '왜 두 조각인가? 도미노\n'
      '(1) 첫 장 n=n₀ 이 넘어진다\n'
      '(2) k가 넘어지면 k+1도\n'
      '둘을 합치면 모든 n≥n₀\n'
      '\n'
      '한 줄: 외울 (i)(ii)가 아니라 쓰러지는 이유',
      '(i)(ii)를 순서만 외우면, 기초를 빼먹거나 n=1만 고집하게 돼.\n'
      '도미노로 말해.\n'
      '첫 장이 안 넘어지면, 옆을 잇는 규칙이 있어도 줄은 그대로야.\n'
      '규칙만 있고 첫 장이 없으면 아무 것도 안 쓰러져.\n'
      '첫 장만 넘어지고 규칙이 없으면 그 한 장에서 끝이야.\n'
      '그래서 두 조각이야. 암기 체크리스트가 아니야.\n'
      '함께여야 모든 n≥n₀ 로 번져.',
    ),
    d(
      '【3. 짧은 유도】\n'
      '(1) 기초: n=n₀ 에서 성립\n'
      '(2) 귀납: n=k 가정\n'
      '         → n=k+1 증명\n'
      '\n'
      '(1)+(2) ⇒ 모든 n≥n₀\n'
      '\n'
      '한 줄: 시작 + 한 칸 전달',
      '기초가 첫 도미노를 눕혀. n₀ 에서 명제가 참.\n'
      '귀납 단계는 “한 장이 눕면 바로 옆도 눕는다”는 전달 규칙이야.\n'
      'k에서 참이라고 두고, 그 식을 써서 k+1을 이끌어 내.\n'
      '가정은 결론을 훔치는 것이 아니야. 옆 장을 쓰러뜨릴 손잡이야.\n'
      '두 조각이 모이면 n₀, n₀+1, n₀+2, … 로 끝없이 이어져.',
    ),
    d(
      '【4. 대화 예】\n'
      '1+2+…+n = n(n+1)/2\n'
      '\n'
      '기초 n=1: 1=1·2/2\n'
      '가정 n=k: 합=k(k+1)/2\n'
      'k+1: 합+(k+1)\n'
      '    =(k+1)(k+2)/2\n'
      '\n'
      '한 줄: 가정을 합의 앞부분에 넣는다',
      '같이 쓰러뜨려 보자.\n'
      '— n=1. 왼쪽 1, 오른쪽 1·2/2=1. 첫 장이 넘어진다.\n'
      '— n=k 라고 두자. 1+…+k = k(k+1)/2.\n'
      '— n=k+1 의 왼쪽은 (1+…+k)+(k+1).\n'
      '  가정 자리에 k(k+1)/2 를 넣으면\n'
      '  k(k+1)/2 + (k+1) = (k+1)(k/2+1) = (k+1)(k+2)/2.\n'
      '검산 n=4: 1+2+3+4=10, 4·5/2=10. 정수가 깨끗하다.',
    ),
    d(
      '【5. 실수】\n'
      '실수: 기초를 빼먹기\n'
      '실수: n=k+1 을 가정하기\n'
      '실수: 주장이 n≥3 인데 n=1부터\n'
      '\n'
      '한 줄: 시작 칸과 전달을 나누어 적기',
      '기초를 빼면 전달 규칙만 남아. 첫 장이 안 넘어진 도미노 줄이야.\n'
      '형식만 맞춘 “n=n+1” 같은 거짓 명제도, 기초를 안 보면 단계만 흉내 낼 수 있어.\n'
      '\n'
      'k+1을 가정하는 것은 증명해야 할 것을 먼저 믿는 것이야.\n'
      '가정은 k, 보여야 하는 것은 k+1. 순서가 반대이면 순환이야.\n'
      '\n'
      '주장이 n≥3 이면 기초는 n=3 이야. n=1은 그 주장의 밖일 수 있어.\n'
      '예: n≥5 에서 2ⁿ>n². 작은 n부터 시작하면 기초가 거짓일 수 있어.',
    ),
    d(
      '【6. 한눈에】\n'
      '· 외울 (i)(ii)가 아님\n'
      '· (1) 기초 n=n₀\n'
      '· (2) k → k+1 전달\n'
      '· 둘 다 있어야 모든 n≥n₀\n'
      '· 기초 위치 = 주장이 켜지는 곳\n'
      '\n'
      '「문제 시작」',
      '쉬운 말 한 줄: 첫 장을 눕히고, 옆을 잇는 규칙을 보여라.\n'
      '\n'
      '점검.\n'
      '합 공식은 n=1에서 확인하고, k 합에 (k+1)을 더해 k+1 식을 만든다.\n'
      '기초를 빼거나, k+1을 가정하거나, 시작 n을 잘못 고르지 말 것.\n'
      '\n'
      '「문제 시작」에서 단계·기초 위치를 고른다.',
    ),
  ];


  // ═══════════════════════════════════════════════════════════
  // 시그마 SIG-01~24
  // ═══════════════════════════════════════════════════════════

  /// 시그마1 — 의미: 범위 항을 + 로 잇기
  static final sig01 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑ 의미\n\n'
        '∑_{k=1}^{n} (식)\n'
        '= 범위 항의 \'합\'\n'
        '(곱 아님!)',
    whatRight: '∑ 는 길게 쓰기 귀찮은\n'
        '덧셈을 한 기호로 묶은 것.\n\n'
        '아래: 시작 k\n'
        '위: 끝\n'
        '오른쪽: 더할 식.',
    whyLeft: 'k에 값을 넣어\n'
        '+ 로 이음\n\n'
        '곱·나눗셈 기호가 아님',
    whyRight: '계단을 하나씩 올라가며\n'
        '각 층 숫자를 주머니에 넣는 합.\n\n'
        '“∑ = 다 더해” 한 줄.',
    exampleLeft: '∑_{k=1}^{4} k\n'
        '=1+2+3+4=10\n\n'
        '∑_{k=1}^{3} 2k\n'
        '=2+4+6=12',
    exampleRight: '시작이 1이 아니면\n'
        '그 값부터 세.\n\n'
        '기호 읽기 → 전개 감각.',
    checkLeft: '【4. 점검·다음】\n'
        '· 합인가 곱인가?\n'
        '· 시작·끝·일반항\n'
        '· k 대입 순서',
    checkRight: '다음: 전개 연습.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마2 — 전개
  static final sig02 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 하나',
    whatLeft: '전개\n\n'
        '① k 목록 작성\n'
        '② 식 대입\n'
        '③ + 로 나열',
    whatRight: '∑ 기호를 긴 덧셈 문장으로\n'
        '풀어 쓰는 작업.\n\n'
        '의미 확인·항 개수 세기의 기본.',
    whyLeft: '항 개수\n'
        '= 끝 − 시작 + 1',
    whyRight: 'k가 m부터 n까지이면\n'
        '칸 수는 n−m+1.\n\n'
        '포함 양끝 세기\n'
        '(울타리 기둥 공식).',
    exampleLeft: '∑_{k=1}^{4}(2k+1)\n'
        '=3+5+7+9\n'
        '항 4개',
    exampleRight: 'k=1→3, k=2→5,…\n'
        '합=24.\n\n'
        '전개 후 등차 합으로도 가능.',
    checkLeft: '【4. 점검·다음】\n'
        '· k 빠짐·중복\n'
        '· 개수 = 끝−시작+1\n'
        '· 식 대입 실수',
    checkRight: '다음: 상수만 더하기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마3 — 상수 합
  static final sig03 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '상수 합\n\n'
        '∑_{k=1}^{n} c = n·c\n\n'
        '항 개수 × 상수',
    whatRight: '같은 높이 c 인 막대 n개\n'
        '→ 직사각형 넓이 n·c.\n\n'
        '매번 같은 수를 더함.',
    whyLeft: 'c+c+…+c (n번)\n'
        '= n·c',
    whyRight: '시작이 m이면\n'
        '개수 = n−m+1\n'
        '→ (n−m+1)c.',
    exampleLeft: '∑_{k=1}^{5} 3 = 15\n\n'
        '∑_{k=2}^{5} 3\n'
        '=4·3=12',
    exampleRight: '전개: 3+3+3+3+3.\n'
        '공식이 더 빠름.\n\n'
        '∑_{k=1}^{n}1 = n 도 같은 말.',
    checkLeft: '【4. 점검·다음】\n'
        '· 개수를 맞게 셌나\n'
        '· c의 부호\n'
        '· 범위 시작≠1',
    checkRight: '다음: ∑_{k=1}^{n}k 공식.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마5(SIG-04) — Σk
  static final sig04 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=1}^{n} k\n'
        '= n(n+1)/2',
    whatRight: '1부터 n까지 자연수 합.\n'
        '등차 1+2+…+n.\n\n'
        '쌍 평균 × 개수.',
    whyLeft: '첫째+끝 = n+1\n'
        '쌍 수 = n/2\n'
        '→ n(n+1)/2',
    whyRight: '가우스 이야기:\n'
        '1+100, 2+99, … 각 101.\n\n'
        '등차 합 = 직사각형 반\n'
        '(삼각형 수).',
    exampleLeft: '∑_{k=1}^{10} k\n'
        '=10·11/2=55\n\n'
        '∑_{k=1}^{100} k=5050',
    exampleRight: '검산 소: 1+2+3+4=10\n'
        '4·5/2=10 ✓\n\n'
        '암기 + 짝 짓기 이해.',
    checkLeft: '【4. 점검·다음】\n'
        '· /2 빠짐\n'
        '· n(n+1) 곱\n'
        '· 범위 1…n 인지',
    checkRight: '다음: ∑_{k=1}^{n}k².\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마17(SIG-05) — Σk²
  static final sig05 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=1}^{n} k²\n'
        '= n(n+1)(2n+1)/6',
    whatRight: '제곱 수를 1부터 n까지 합.\n'
        '거듭제곱 합의 기본 공식.\n\n'
        '암기 + 유도 모두 출제.',
    whyLeft: '유도 스케치\n'
        '(k+1)³−k³ 전개 합\n'
        '또는 알려진 항등식',
    whyRight: '공간 이미지:\n'
        '한 변 n 인 정사각 층의 합\n'
        '→ 피라미드 부피 감각\n'
        '(엄밀 유도는 항등식).',
    exampleLeft: 'n=3: 1+4+9=14\n'
        '3·4·7/6=14 ✓\n\n'
        'n=10: 10·11·21/6=385',
    exampleRight: '분모 6, 분자 세 인수의\n'
        '곱 순서 실수 주의.\n\n'
        '∑_{k=1}^{n}k 와 혼동하지 않기.',
    checkLeft: '【4. 점검·다음】\n'
        '· /6\n'
        '· (2n+1) 인자\n'
        '· n=1 검산 → 1',
    checkRight: '다음: ∑_{k=1}^{n}(ak+b) 분해.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마14(SIG-06) — Σ(ak+b)
  static final sig06 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=1}^{n}(ak+b)\n'
        '= a∑_{k=1}^{n}k + b∑_{k=1}^{n}1\n'
        '= a n(n+1)/2 + bn',
    whatRight: '일차식 일반항은\n'
        '성질으로 쪼개 계산.\n\n'
        '기울기 부분 + 상수 부분.',
    whyLeft: '선형성\n'
        '∑_{k=1}^{n}(f(k)+g(k))\n'
        '=∑_{k=1}^{n}f(k)+∑_{k=1}^{n}g(k)\n'
        '∑_{k=1}^{n}c f(k)=c∑_{k=1}^{n}f(k)',
    whyRight: '각 항 ak+b 를\n'
        'a·k 와 b 로 나눠 더하면\n'
        '같은 합.\n\n'
        '분배 후 공식 적용.',
    exampleLeft: '∑_{k=1}^{n}(2k+3)\n'
        '=2·n(n+1)/2 + 3n\n'
        '= n(n+1)+3n\n'
        '= n²+4n',
    exampleRight: 'n=3: (2+3)+(4+3)+(6+3)\n'
        '=5+7+9=21\n'
        '9+12=21 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· a,b 분리\n'
        '· ∑_{k=1}^{n}k · ∑_{k=1}^{n}1 공식\n'
        '· n 범위',
    checkRight: '다음: 시작이 1이 아닐 때.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마7(SIG-07) — 시작값이 다른 합
  static final sig07 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '시작 ≠ 1\n\n'
        '∑_{k=m}^{n} f(k)\n'
        '· 첨자 이동\n'
        '· 또는 전체−앞부분',
    whatRight: '중간 층부터 꼭대기까지 합.\n\n'
        '전체 탑 합에서\n'
        '아래 몇 층을 빼는 전략.',
    whyLeft: '∑_{k=1}^{n}f(k) − ∑_{k=1}^{m−1}f(k)\n'
        '= ∑_{k=m}^{n}f(k)',
    whyRight: '1…n 블록에서\n'
        '1…(m−1) 블록을 제거.\n\n'
        '남은 것이 m…n.',
    exampleLeft: '∑_{k=3}^{10} k\n'
        '=(1…10 합)−(1…2 합)\n'
        '=55−3=52',
    exampleRight: '직접: 3+…+10\n'
        '항 8개, 평균 6.5 → 52.\n\n'
        '공식 경로가 안전.',
    checkLeft: '【4. 점검·다음】\n'
        '· 빼는 끝 = m−1\n'
        '· m=1 이면 그대로\n'
        '· f가 복잡해도 동일',
    checkRight: '다음: 등차와 시그마 연결.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마13(SIG-08) — 등차와 Σ
  static final sig08 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '등차 합 = ∑ 일반항\n\n'
        'an = a+(n−1)d\n'
        'Sₙ = ∑_{k=1}^{n} a_k',
    whatRight: '등차 공식을 ∑ 언어로\n'
        '다시 쓴 것.\n\n'
        '같은 합, 다른 표기.',
    whyLeft: '∑_{k=1}^{n}[a+(k−1)d]\n'
        '= n a + d∑_{k=1}^{n}(k−1)\n'
        '→ n{2a+(n−1)d}/2',
    whyRight: '상수 합 + ∑_{k=1}^{n}k 변형.\n'
        '이미 배운 성질의 응용.\n\n'
        '등차 Sₙ 과 ∑_{k=1}^{n}k 가 만남.',
    exampleLeft: 'a=2,d=3,n=5\n'
        '항:2,5,8,11,14\n'
        '∑_{k=1}^{5}a_k=40\n'
        '공식:5(4+12)/2=40',
    exampleRight: '∑ 전개로도,\n'
        '등차 합 공식으로도 동일.\n\n'
        '편한 쪽을 선택.',
    checkLeft: '【4. 점검·다음】\n'
        '· 일반항을 k로 썼나\n'
        '· 범위 1…n\n'
        '· 두 방법 검산',
    checkRight: '다음: 시그마 성질 모음.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마10(SIG-09) — 성질
  static final sig09 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑ 성질(선형성)\n\n'
        '∑_{k=1}^{n}(f(k)±g(k))\n'
        '=∑_{k=1}^{n}f(k)±∑_{k=1}^{n}g(k)\n'
        '∑_{k=1}^{n}c f(k)=c∑_{k=1}^{n}f(k)\n'
        '∑_{k=1}^{n}c = (개수)c',
    whatRight: '시그마 계산의 엔진.\n'
        '복잡한 식을 쪼개\n'
        '기본 공식으로 보냄.',
    whyLeft: '덧셈의 교환·결합\n'
        '· 상수 빼기\n'
        '이 성립하므로\n'
        '합 기호 밖으로',
    whyRight: '각 항에서 c를 먼저 빼도\n'
        '총합은 c배.\n\n'
        '주머니 속 묶음을\n'
        '바깥으로 빼는 감각.',
    exampleLeft: '∑_{k=1}^{n}(3k²−2k+1)\n'
        '=3∑_{k=1}^{n}k²−2∑_{k=1}^{n}k+∑_{k=1}^{n}1',
    exampleRight: '이후 각 공식 대입.\n\n'
        '곱 ∑_{k=1}^{n}f(k)g(k) ≠\n'
        '(∑_{k=1}^{n}f(k))(∑_{k=1}^{n}g(k))\n'
        '주의 (성립 안 함).',
    checkLeft: '【4. 점검·다음】\n'
        '· ± 분배\n'
        '· 상수배 밖으로\n'
        '· 곱은 분배 금지',
    checkRight: '다음: 오류 찾기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마23(SIG-10) — 오류 찾기
  static final sig10 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 하나',
    whatLeft: '오류 찾기\n\n'
        '범위·첨자·상수\n'
        '성질 오용 점검',
    whatRight: '틀린 ∑ 식을 고르는 연습.\n'
        '시작값 0, 곱으로 읽기,\n'
        '항 개수 실수가 대표.',
    whyLeft: '흔한 실수\n'
        '· ∑ = 곱\n'
        '· 개수 = 끝−시작\n'
        '  (+1 누락)\n'
        '· ∑_{k=1}^{n}c f(k) ≠ c∑_{k=1}^{n}f(k) 로 암기 오류',
    whyRight: '검산법: 작은 n으로 전개.\n\n'
        '양변이 숫자로 다르면\n'
        '그 변형이 오류.',
    exampleLeft: '오류 예\n'
        '∑_{k=1}^{3} 2 = 2\n'
        '(정답 6)\n\n'
        '개수를 1로 본 실수',
    exampleRight: '올바른 예:\n'
        '∑_{k=1}^{3} 2 = 6\n'
        '∑_{k=1}^{n}2k = 2∑_{k=1}^{n}k  ✓\n\n'
        '전개·개수·성질 체크리스트.',
    checkLeft: '【4. 점검·다음】\n'
        '· 시작·끝·+1\n'
        '· 합 vs 곱\n'
        '· 소 n 전개 검산',
    checkRight: '다음: ∑_{k=1}^{n}k³.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마20(SIG-11) — Σk³
  static final sig11 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=1}^{n} k³\n'
        '= [n(n+1)/2]²\n'
        '= (∑_{k=1}^{n}k)²',
    whatRight: '세제곱 합 = (자연수 합)².\n'
        '아름다운 관계.\n\n'
        '이미 아는 ∑_{k=1}^{n}k 를 제곱.',
    whyLeft: '항등·유도\n'
        '(시각: 정사각 배치)\n'
        '결과만 써도 되는 경우 많음',
    whyRight: '1³+2³+… 가\n'
        '한 변 ∑_{k=1}^{n}k 인 정사각형 넓이.\n\n'
        '암기 키: 세제곱 합 = (합)².',
    exampleLeft: 'n=3: 1+8+27=36\n'
        '(6)²=36 ✓\n\n'
        'n=5: (15)²=225',
    exampleRight: '∑_{k=1}^{n}k² 공식과 혼동 금지.\n'
        'k² → /6 삼인자\n'
        'k³ → (합)².',
    checkLeft: '【4. 점검·다음】\n'
        '· (∑_{k=1}^{n}k)² 인가\n'
        '· n(n+1)/2 먼저\n'
        '· k² 공식과 구분',
    checkRight: '다음: 홀수 합 = n².\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마15(SIG-12) — 홀수 합
  static final sig12 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '홀수 합\n\n'
        '1+3+…+(2n−1)\n'
        '= n²',
    whatRight: '처음 n개 홀수를 더하면\n'
        '정사각형 수 n².\n\n'
        '점 배열: ㄱ자 테두리가\n'
        '홀수 개씩 늘어 정사각.',
    whyLeft: 'k번째 홀수 = 2k−1\n'
        '∑_{k=1}^{n}(2k−1)\n'
        '=2∑_{k=1}^{n}k − ∑_{k=1}^{n}1\n'
        '= n(n+1)−n = n²',
    whyRight: '성질 + ∑_{k=1}^{n}k 로 유도.\n'
        '결과 n² 는 암기 가치 큼.',
    exampleLeft: 'n=4:\n'
        '1+3+5+7=16=4²\n\n'
        'n=5 → 25',
    exampleRight: '끝 홀수가 2n−1 인지\n'
        '확인 (n개).\n\n'
        '개수 n ↔ 제곱 n².',
    checkLeft: '【4. 점검·다음】\n'
        '· 홀수 개수 = n\n'
        '· 합 = n²\n'
        '· 2k−1 일반항',
    checkRight: '다음: 첨자 변경.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마12(SIG-13) — 첨자 변경
  static final sig13 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 하나',
    whatLeft: '첨자 변경\n\n'
        'j = k − m 등\n'
        '범위 다시 쓰기\n'
        '일반항 치환',
    whatRight: '시작을 1로 맞추거나\n'
        '식을 단순하게 만드는\n'
        '변수 교체.\n\n'
        '같은 합, 다른 이름표.',
    whyLeft: 'k=m…n\n'
        'j=k−m+1 등\n'
        '→ j=1…(n−m+1)',
    whyRight: '층 번호를 다시 매김.\n'
        '1층부터 세고 싶을 때.\n\n'
        '일반항 속 k도 j로 바꿈.',
    exampleLeft: '∑_{k=3}^{5} k\n'
        'j=k−2 → j=1…3\n'
        '∑_{j=1}^{3}(j+2)\n'
        '=3+4+5=12',
    exampleRight: '원래 3+4+5=12 ✓\n\n'
        '동치 확인: 전개 또는\n'
        '끝값·개수.',
    checkLeft: '【4. 점검·다음】\n'
        '· 범위 양끝 변환\n'
        '· 일반항 치환\n'
        '· 개수 보존',
    checkRight: '다음: 합 값에서 n 찾기.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마24(SIG-14) — 합에서 n
  static final sig14 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 구하나',
    whatLeft: '합 = 값 → n\n\n'
        '공식 = 주어진 수\n'
        '→ n 방정식',
    whatRight: '탑의 총합을 알 때\n'
        '층 수 n을 역산.\n\n'
        '이차·삼차 가능.\n'
        'n 자연수 조건.',
    whyLeft: '예) n(n+1)/2 = 55\n'
        'n²+n−110=0\n'
        '→ n=10',
    whyRight: '공식을 세운 뒤 정리.\n'
        '양근·자연수만 채택.\n\n'
        '검산: 대입해 합 확인.',
    exampleLeft: '∑_{k=1}^{n} k = 21\n'
        'n(n+1)/2=21\n'
        'n(n+1)=42\n'
        'n=6',
    exampleRight: '∑_{k=1}^{n}k²=n(n+1)(2n+1)/6\n'
        '도 같은 방식으로 n 탐색.\n\n'
        '인수분해·대입 시도.',
    checkLeft: '【4. 점검·다음】\n'
        '· 공식 선택 맞나\n'
        '· n 자연수\n'
        '· 재대입 검산',
    checkRight: '다음: 정수배 성질 심화.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마9(SIG-15) — 정수배
  static final sig15 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '정수배\n\n'
        '∑_{k=1}^{n}c·f(k)\n'
        '= c · ∑_{k=1}^{n}f(k)',
    whatRight: '상수는 시그마 밖으로.\n'
        '분배 법칙.\n\n'
        '모든 항에 같은 옷을 입히면\n'
        '합에도 그 옷.',
    whyLeft: 'c f(1)+c f(2)+…\n'
        '= c(f(1)+f(2)+…)',
    whyRight: '곱셈의 분배.\n'
        '선형성의 특수 경우\n'
        '(이미 성질에서 언급).',
    exampleLeft: '∑_{k=1}^{n} 5k\n'
        '=5∑_{k=1}^{n}k\n'
        '=5 n(n+1)/2',
    exampleRight: '∑_{k=1}^{n}5 = 5n 도 동일 논리.\n\n'
        '분수 상수 c도 가능.',
    checkLeft: '【4. 점검·다음】\n'
        '· c를 밖으로\n'
        '· f만 공식 적용\n'
        '· c=−1 부호',
    checkRight: '다음: 다항식 시그마.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마21(SIG-16) — 다항식
  static final sig16 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '다항식 ≤3\n\n'
        '∑_{k=1}^{n}(ak³+bk²+ck+d)\n'
        '성질 + 공식 조합',
    whatRight: '항별로 나눠\n'
        '∑_{k=1}^{n}k³, ∑_{k=1}^{n}k²,\n'
        '∑_{k=1}^{n}k, ∑_{k=1}^{n}1.\n\n'
        '조립 키트 계산.',
    whyLeft: '선형성으로 분해\n'
        '→ 네 가지 기본 합',
    whyRight: '높은 차수 항부터\n'
        '공식 대입 후 정리.\n\n'
        '공통분모로 합치기.',
    exampleLeft: '∑_{k=1}^{n}(k²+2k)\n'
        '=∑_{k=1}^{n}k²+2∑_{k=1}^{n}k\n'
        '=n(n+1)(2n+1)/6\n'
        ' + n(n+1)',
    exampleRight: 'n=2: (1+4)+(2+4)=11\n'
        '공식: 2·3·5/6 + 2·3\n'
        '=5+6=11 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· 항별 분해\n'
        '· 공식 네 종\n'
        '· 통분·약분',
    checkRight: '다음: 같은 합 다른 표현.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마22(SIG-17) — 같은 합 표현
  static final sig17 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '같은 합\n\n'
        '첨자·범위 바꿔도\n'
        '값이 같은 표현',
    whatRight: '동치 시그마 고르기.\n'
        '겉모습만 다르고\n'
        '주머니 속 합은 동일.',
    whyLeft: '전개·치환·성질으로\n'
        '같은 수열 덧셈인지 확인',
    whyRight: '예) ∑_{k=1}^{n} k\n'
        '와 ∑_{j=1}^{n} j 는 동일.\n\n'
        '범위만 밀면 항이 달라질 수 있음\n'
        '→ 주의.',
    exampleLeft: '∑_{k=1}^{3}(k+1)\n'
        '=2+3+4\n'
        '=∑_{k=2}^{4} k',
    exampleRight: '동치 ✓\n\n'
        '잘못된 예:\n'
        '범위만 바꾸고 일반항 고정\n'
        '→ 합이 달라짐.',
    checkLeft: '【4. 점검·다음】\n'
        '· 전개 비교\n'
        '· 치환 후 범위\n'
        '· 항 집합이 같은가',
    checkRight: '다음: ∑_{k=m}^{n}k 부분 합.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마6(SIG-18) — Σk 부분
  static final sig18 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=m}^{n}k 부분\n\n'
        '∑_{k=m}^{n} k\n'
        '=(합1…n)\n'
        ' −(합1…m−1)',
    whatRight: '큰 합에서 앞부분을 빼기.\n'
        '시작≠1 의 ∑_{k=m}^{n}k 전용 정리.',
    whyLeft: '1+…+n 블록\n'
        '− 1+…+(m−1) 블록',
    whyRight: '공식:\n'
        'n(n+1)/2 − (m−1)m/2.\n\n'
        '등차 합 m+…+n 과 동일.',
    exampleLeft: '∑_{k=4}^{10} k\n'
        '=55 − 6\n'
        '=49\n'
        '(1…3 합=6)',
    exampleRight: '직접 평균:\n'
        '항 7개, 평균 7 → 49 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· 앞부분 끝 m−1\n'
        '· m=1 이면 앞=0\n'
        '· 공식 두 번',
    checkRight: '다음: 항의 개수.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마4(SIG-19) — 항의 개수
  static final sig19 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 세나',
    whatLeft: '항의 개수\n\n'
        'k = m … n\n'
        '개수 = n − m + 1',
    whatRight: '시그마 범위 읽기의 기본.\n'
        '전개·상수 합에 바로 쓰임.\n\n'
        '양끝 포함 세기.',
    whyLeft: 'm, m+1, …, n\n'
        '첫 번호 m, 끝 n\n'
        '→ 개수 n−m+1',
    whyRight: '울타리 기둥:\n'
        '기둥 n−m+1개,\n'
        '사이 구간 n−m개.\n\n'
        '+1 을 빼먹으면 오답.',
    exampleLeft: 'k=3…10 → 8개\n'
        'k=1…n → n개\n'
        'k=5…5 → 1개',
    exampleRight: '∑_{k=3}^{10} 7\n'
        '=8·7=56.\n\n'
        '개수 실수가 상수 합 오류의 원인.',
    checkLeft: '【4. 점검·다음】\n'
        '· +1 포함\n'
        '· m>n 이면 빈 합(0)\n'
        '· 한 점 범위',
    checkRight: '다음: 범위 분할.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마8(SIG-20) — 분할
  static final sig20 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 하나',
    whatLeft: '분할\n\n'
        '∑_{k=1}^{n}f(k)\n'
        '= ∑_{k=1}^{m}f(k) + ∑_{k=m+1}^{n}f(k)\n'
        '(1≤m<n)',
    whatRight: '긴 합을 잘라 계산.\n'
        '중간에서 끊어 두 블록.\n\n'
        '중간 항 빠짐 주의.',
    whyLeft: '덧셈 결합법칙\n'
        '앞 묶음 + 뒤 묶음\n'
        '= 전체',
    whyRight: '탑을 아래·위로 나눠\n'
        '각각 센 뒤 합침.\n\n'
        'm 층은 어느 쪽에?\n'
        '보통 앞 합에 포함.',
    exampleLeft: '∑_{k=1}^{10} k\n'
        '=∑_{k=1}^{4} k + ∑_{k=5}^{10} k\n'
        '=10 + 45 = 55',
    exampleRight: '경계 m을 중복·누락하면\n'
        '합이 어긋남.\n\n'
        '전개로 경계 확인.',
    checkLeft: '【4. 점검·다음】\n'
        '· 경계 항 한 번만\n'
        '· 두 블록 범위\n'
        '· 전체와 일치',
    checkRight: '다음: 짝수 합.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마16(SIG-21) — 짝수 합
  static final sig21 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '짝수 합\n\n'
        '2+4+…+2n\n'
        '= n(n+1)',
    whatRight: '처음 n개 짝수.\n'
        '2(1+2+…+n).\n\n'
        '홀수 합 n² 와 짝을 이룸.',
    whyLeft: '2(1+2+…+n)\n'
        '=2·n(n+1)/2\n'
        '= n(n+1)',
    whyRight: '각 짝수 = 2×자연수.\n'
        '상수 2를 밖으로.\n\n'
        '개수 n 확인.',
    exampleLeft: 'n=4:\n'
        '2+4+6+8=20\n'
        '4·5=20 ✓',
    exampleRight: '끝 짝수 2n.\n'
        '홀수 합: 끝 2n−1, 합 n².\n'
        '비교해 기억.',
    checkLeft: '【4. 점검·다음】\n'
        '· 짝수 n개\n'
        '· 합 n(n+1)\n'
        '· 2를 밖으로',
    checkRight: '다음: ∑_{k=1}^{n}k² 정수배.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마18(SIG-22) — Σk² 정수배
  static final sig22 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=1}^{n}k² 정수배\n\n'
        '∑_{k=1}^{n}c k² = c · ∑_{k=1}^{n}k²\n'
        '= c·n(n+1)(2n+1)/6',
    whatRight: '상수 먼저 빼기.\n'
        '제곱 합 공식에 c만 곱.',
    whyLeft: '정수배 성질\n'
        '+ ∑_{k=1}^{n}k² 공식',
    whyRight: '모든 제곱에 c를 입힌 합.\n'
        '한 줄 조립.',
    exampleLeft: '∑_{k=1}^{n} 3k²\n'
        '=3·n(n+1)(2n+1)/6\n'
        '= n(n+1)(2n+1)/2',
    exampleRight: 'n=2: 3(1+4)=15\n'
        '2·3·5/2=15 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· c 밖으로\n'
        '· /6 유지 후 약분\n'
        '· n 대입 검산',
    checkRight: '다음: ∑_{k=m}^{n}k² 부분.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마19(SIG-23) — Σk² 부분
  static final sig23 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '∑_{k=m}^{n}k² 부분\n\n'
        '∑_{k=m}^{n} k²\n'
        '=(1…n 합)\n'
        ' −(1…m−1 합)',
    whatRight: '∑_{k=m}^{n}k 부분과 같은 전략.\n'
        '큰 제곱 합 − 앞 제곱 합.',
    whyLeft: '블록 제거\n'
        '공식 두 번 적용',
    whyRight: 'n(n+1)(2n+1)/6\n'
        '− (m−1)m(2m−1)/6.',
    exampleLeft: '∑_{k=3}^{5} k²\n'
        '=(1+4+9+16+25)\n'
        ' −(1+4)\n'
        '=55−5=50\n'
        '또는 9+16+25=50',
    exampleRight: '공식:\n'
        '5·6·11/6 − 2·3·5/6\n'
        '=55 − 5 =50 ✓',
    checkLeft: '【4. 점검·다음】\n'
        '· 앞부분 m−1\n'
        '· /6 공통\n'
        '· 전개 검산',
    checkRight: '다음: 합·차 성질.\n\n'
        '「문제 시작」으로 연습!',
  );

  /// 시그마11(SIG-24) — 합·차
  static final sig24 = ConceptTheoryStyle.fourPage(
    whatTitle: '무엇을 보나',
    whatLeft: '합·차\n\n'
        '두 시그마 합·차\n'
        '성질로 한 줄',
    whatRight: '같은 범위면 일반항을\n'
        '합쳐 한 ∑로 계산.\n\n'
        '∑_{k=1}^{n}f(k) ± ∑_{k=1}^{n}g(k)\n'
        '= ∑_{k=1}^{n}(f(k)±g(k)).',
    whyLeft: '선형성의 직접 사용\n'
        '범위가 같아야 편함',
    whyRight: '범위가 다르면\n'
        '분할·확장 후 맞춤.\n\n'
        '공통 구간을 맞춰 정리.',
    exampleLeft: '∑_{k=1}^{n} k\n'
        '+ ∑_{k=1}^{n} (k+1)\n'
        '= ∑_{k=1}^{n}(2k+1)\n'
        '= n(n+1)+n\n'
        '= n²+2n',
    exampleRight: '따로 계산:\n'
        'n(n+1)/2 + [n(n+1)/2 + n]\n'
        '= n(n+1)+n 동일.\n\n'
        '시그마 줄기 마무리.',
    checkLeft: '【4. 점검·다음】\n'
        '· 범위 일치\n'
        '· ± 일반항 결합\n'
        '· 공식 적용',
    checkRight: '시그마 기본 도구 완료.\n'
        '연습으로 손을 익혀.\n\n'
        '「문제 시작」으로 연습!',
  );
}
