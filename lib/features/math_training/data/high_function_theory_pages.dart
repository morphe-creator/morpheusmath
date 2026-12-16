import 'package:morpheusmath/features/math_training/data/high_radical_expr_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_rational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/concept_theory_style.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 고등 함수 개념 정리 (H-FN-01~51).
/// 유리식·유리함수 본문은 [HighRationalTheoryPages].
///
/// - 좌 요점 / 우 설명 [DualPaneText]
/// - 그래프 레벨: `__DIAGRAM:hfn_*` (유리·무리 표준형 등)
/// - 흐름: 의미 → 원인 → 공식 → 예제 → 점검 (정수 연산 정리 방식)

class HighFunctionTheoryPages {
  HighFunctionTheoryPages._();

  static String d(String left, String right) =>
      DualPaneText.encode(left, right);

  /// 함수 일반(H-FN-23~30) 설명. 친구에게 말하듯 반말로 두고, 습니다체로 되돌리지 않는다.
  static String talk(String left, String right) =>
      DualPaneText.encode(left, right, polish: false);

  /// 개념정리 사이 4지선다. 정답 위치는 호출하는 쪽에서 돌린다.
  static String q({
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String left,
    required String right,
    String? leftDiagram,
  }) => TheoryMcPage.encode(
    badge: '개념이해',
    stem: stem,
    options: options,
    correctIndex: correctIndex,
    left: left,
    right: right,
    leftDiagram: leftDiagram,
    splitView: leftDiagram != null,
    polish: false,
  );

  static String ox({
    required String stem,
    required bool answer,
    required String left,
    required String right,
  }) => TheoryMcPage.encode(
    badge: 'OX',
    stem: stem,
    options: const ['맞다', '틀리다'],
    correctIndex: answer ? 0 : 1,
    left: left,
    right: right,
    splitView: true,
    polish: false,
  );

  static List<String> _ox26() => [
    ox(
      stem: '상수함수 f(x)=3은 x=1일 때와 x=2일 때 함숫값이 같아',
      answer: true,
      left: 'f(1)=f(2)=3',
      right: 'x가 달라도 f(x)는 늘 3이라서 같아.',
    ),
    ox(
      stem: '상수함수의 치역은 원소가 두 개 이상이야',
      answer: false,
      left: '치역은 {c}',
      right: '선택받는 값이 c 하나뿐이라서 치역은 {c}야.',
    ),
    ox(
      stem: '정의역에 원소가 둘 이상인 상수함수는 일대일함수야',
      answer: false,
      left: '같은 값이 여러 번',
      right: '서로 다른 x가 같은 c를 골라서 일대일이 아니야.',
    ),
    ox(
      stem: 'f(x)=0도 상수함수야',
      answer: true,
      left: '상수 0도 상수',
      right: '모든 x에서 함숫값이 0 하나라서 상수함수야.',
    ),
    ox(
      stem: '상수함수의 그래프는 x축에 평행한 직선이야',
      answer: true,
      left: 'y=c',
      right: 'y=c는 가로선이야. 상수함수가 0이면 x축 자체야.',
    ),
  ];

  static List<String> _ox27() => [
    ox(
      stem: '항등함수는 모든 x에서 f(x)=x야',
      answer: true,
      left: 'f(x)=x',
      right: '항등함수의 뜻 그대로야.',
    ),
    ox(
      stem: 'f(x)=|x|는 항등함수야',
      answer: false,
      left: 'f(−1)=1',
      right: 'f(−1)=1이고 −1과 달라서 항등함수가 아니야.',
    ),
    ox(
      stem: '항등함수는 일대일대응이야',
      answer: true,
      left: '각 원소가 자기 자신',
      right: '함숫값이 모두 다르고 치역이 정의역과 같아서 일대일대응이야.',
    ),
    ox(
      stem: 'f(x)=x+1은 항등함수야',
      answer: false,
      left: 'f(0)=1',
      right: 'f(0)=1이고 0과 달라서 항등함수가 아니야.',
    ),
    ox(
      stem: '항등함수의 그래프는 직선 y=x야',
      answer: true,
      left: '원점을 지나는 직선',
      right: '점 (1, 1), (2, 2)를 지나는 y=x야.',
    ),
  ];

  static List<String> _ox28() => [
    ox(
      stem: '(f∘g)(x)는 f(g(x))야',
      answer: true,
      left: '안쪽 g 먼저',
      right: 'g의 값을 f에 넣어.',
    ),
    ox(
      stem: 'f∘g와 g∘f는 언제나 같아',
      answer: false,
      left: 'f(x)=2x, g(x)=x+3',
      right: 'f∘g=2x+6이고 g∘f=2x+3이라서 달라.',
    ),
    ox(
      stem: 'f(x)=x+1, g(x)=x+2이면 f∘g와 g∘f는 같아',
      answer: true,
      left: '둘 다 x+3',
      right: 'f∘g=x+3이고 g∘f=x+3이야.',
    ),
    ox(
      stem: '(f∘g)(2)를 구할 때는 f(2)를 먼저 구해',
      answer: false,
      left: '안쪽 g(2) 먼저',
      right: 'g(2)를 먼저 구하고 그 값을 f에 넣어.',
    ),
    ox(
      stem: 'g∘f가 정의되려면 f의 치역이 g의 정의역에 들어가야 해',
      answer: true,
      left: '치역 ⊂ 정의역',
      right: 'f의 함숫값을 g에 넣어야 해서야.',
    ),
  ];

  static List<String> _ox29() => [
    ox(
      stem: '일대일대응이면 역함수가 있어',
      answer: true,
      left: '일대일대응',
      right: 'y마다 x가 하나로 정해져서 되돌릴 수 있어.',
    ),
    ox(
      stem: 'f(x)=x²은 실수 전체에서 역함수가 있어',
      answer: false,
      left: 'f(1)=f(−1)',
      right: '일대일이 아니라서 역함수가 없어. x≥0으로 제한하면 √x를 얻어.',
    ),
    ox(
      stem: 'f(a)=b이면 f⁻¹(b)=a야',
      answer: true,
      left: '되돌리기',
      right: 'f⁻¹은 f가 한 일을 거꾸로 해.',
    ),
    ox(
      stem: 'f⁻¹(x)는 1/f(x)야',
      answer: false,
      left: '역함수 ≠ 역수',
      right: 'f(x)=2x+1이면 f⁻¹(x)=(x−1)/2이고 1/(2x+1)이 아니야.',
    ),
    ox(
      stem: 'y=f(x)와 y=f⁻¹(x)의 그래프는 직선 y=x에 대해 대칭이야',
      answer: true,
      left: '점 (a, b) ↔ (b, a)',
      right: 'f가 지나는 (a, b)에 대해 f⁻¹은 (b, a)를 지나.',
    ),
  ];

  static List<String> _ox30() => [
    ox(
      stem: '일대일대응이면 일대일함수야',
      answer: true,
      left: '일대일대응 ⊂ 일대일함수',
      right: '일대일대응은 일대일이면서 치역과 공역이 같아.',
    ),
    ox(
      stem: '일대일함수이면 항상 일대일대응이야',
      answer: false,
      left: '치역이 공역보다 작을 수 있어',
      right: '치역이 공역을 다 채우지 못하면 일대일대응이 아니야.',
    ),
    ox(
      stem: '정의역에 원소가 둘 이상인 상수함수는 역함수가 없어',
      answer: true,
      left: '일대일이 아님',
      right: '같은 값이 여러 번 나와서 되돌릴 수 없어.',
    ),
    ox(
      stem: 'f가 일대일대응이면 공역의 모든 y에 대해 f(f⁻¹(y))=y야',
      answer: true,
      left: 'f∘f⁻¹=항등',
      right: 'f⁻¹(y)가 고른 x를 f가 다시 y로 보내.',
    ),
    ox(
      stem: 'f∘g가 정의되면 g∘f도 항상 정의돼',
      answer: false,
      left: '조건이 따로',
      right: 'f∘g는 g의 치역이 f의 정의역에 들어갈 때, g∘f는 f의 치역이 g의 정의역에 들어갈 때야.',
    ),
  ];

  // ignore: unused_element — fourPage 골격 재사용용
  static List<String> _fp({
    required String whatTitle,
    required String whatLeft,
    required String whatRight,
    required String whyLeft,
    required String whyRight,
    required String exampleLeft,
    required String exampleRight,
    String? checkLeft,
    String? checkRight,
  }) => ConceptTheoryStyle.fourPage(
    whatTitle: whatTitle,
    whatLeft: whatLeft,
    whatRight: whatRight,
    whyLeft: whyLeft,
    whyRight: whyRight,
    exampleLeft: exampleLeft,
    exampleRight: exampleRight,
    checkLeft:
        checkLeft ??
        '【4. 점검】\n'
            '· 구하는 값이 무엇인가?\n'
            '· 그림·상황과 식이 맞는가?\n'
            '· 검산할 수 있는가?',
    checkRight:
        checkRight ??
        '막히면 1페이지(의미)로 돌아가.\n\n'
            '「문제 시작」으로 연습!',
  );

  static bool hasTheory(String levelId) {
    final mapped = _pagesById[levelId];
    if (mapped != null) return mapped.isNotEmpty;
    if (!levelId.startsWith('H-FN-')) return false;
    final n = int.tryParse(levelId.substring(5));
    if (n == null) return false;
    return HighRationalTheoryPages.covers(n) || (n >= 12 && n <= 46);
  }

  static String? titleFor(String levelId) {
    final mapped = _titlesById[levelId];
    if (mapped != null) return mapped;
    final n = int.tryParse(levelId.substring('H-FN-'.length)) ?? 0;
    return HighRationalTheoryPages.titleFor(n) ?? _titles[n];
  }

  static String headerTitle(String levelId) =>
      titleFor(levelId) ?? '고등 함수 — 개념 정리';

  static List<String> pagesFor(String levelId) {
    final mapped = _pagesById[levelId];
    if (mapped != null) return mapped;
    final n = int.tryParse(levelId.substring('H-FN-'.length)) ?? 0;
    if (HighRationalTheoryPages.covers(n)) {
      return HighRationalTheoryPages.pages(n);
    }
    return switch (n) {
      23 => [...gen23Word, ..._examplesFor(23)],
      24 => [...gen24Word, ..._examplesFor(24)],
      25 => [...gen25, ..._examplesFor(25)],
      26 => [...gen26, ..._examplesFor(26)],
      27 => [...gen27, ..._examplesFor(27)],
      28 => [...gen28, ..._examplesFor(28)],
      29 => [...gen29, ..._examplesFor(29)],
      30 => [...gen30, ..._examplesFor(30)],
      12 => HighRadicalExprTheoryPages.pages(),
      13 => rad13,
      14 => rad14,
      15 => rad15,
      16 => rad16,
      17 => rad17,
      18 => rad18,
      19 => rad19,
      20 => rad20,
      21 => rad21,
      22 => rad22,
      31 => e31,
      32 => e32,
      33 => e33,
      34 => e34,
      35 => e35,
      36 => e36,
      37 => l37,
      38 => l38,
      39 => l39,
      40 => l40,
      41 => l41,
      42 => el42,
      43 => l43,
      44 => el44,
      45 => el45,
      46 => el46,
      _ => const <String>[],
    };
  }

  /// 연산 생성기의 유형을 개념 페이지 끝에서 한 번씩 미리 풀어 본다.
  static const Map<String, List<String>> exampleTypes = {
    'H-FN-23': [
      '함수의 정의',
      '정의역·공역·치역',
      '함수가 아닌 그래프',
      '함수인 그래프',
      '함수가 아닌 식',
      '정의역 조건과 치역 읽기',
      '구간식과 함수',
      '함숫값과 순서쌍',
      '함수모형',
      '대응표로 함수 여부 판정',
      '공역과 치역 구분',
    ],
    'H-FN-24': [
      '일대일의 뜻',
      '표·화살표',
      '가로선',
      '식',
      '정의역을 자른 경우',
      '증가·감소',
      '증가·감소와 일대일',
      '일차함수의 기울기 조건',
    ],
    'H-FN-25': ['일대일대응의 뜻', '표·화살표', '치역과 공역', '식', '공역을 바꾼 경우', '원소 개수'],
    'H-FN-26': [
      '상수함수 고르기',
      '함숫값',
      '치역·공역',
      '일대일 판정',
      '그래프',
      '함수모형',
      '계수 조건',
      '상수함수의 개수',
      '상수함수와 합성',
      '조건 두 개로 계수 찾기',
      '상수가 아닌 함수의 개수',
      '응용: 정액 요금',
      '심화: 정의역을 정해 상수함수 만들기',
    ],
    'H-FN-27': [
      '항등함수 고르기',
      '함숫값',
      '성질',
      '그래프',
      '함수모형',
      '항등함수와 합성',
      '집합 위의 항등함수',
      '계수 조건',
      '서로 같은 함수',
      '합성해도 그대로인 함수',
      '심화: 두 번 합성하면 항등',
    ],
    'H-FN-28': [
      'f∘g 식',
      '함숫값',
      '표·화살표 합성',
      '이차식이 들어간 합성',
      'f∘g=g∘f가 되는 상수',
      '응용: 환전과 수수료',
    ],
    'H-FN-29': [
      '역함수 식',
      'f⁻¹(a)의 값',
      '역함수가 있는 함수',
      '심화: f⁻¹=f',
      '정의역을 제한한 이차함수',
      '응용: 요금에서 거리 구하기',
    ],
    'H-FN-30': [
      '분류 종합',
      '개수 종합',
      '합성과 역함수 표',
      '합성의 역함수',
      '조건으로 미지수 구하기',
      '정의역·치역이 정해진 일대일대응',
      '그래프와 역함수의 교점',
      '응용: 할인 두 번과 역산',
      '옳지 않은 것 고르기',
    ],
  };

  static String _exampleHeaderFor(String levelId) => DualPaneText.encode(
    '【유형별 예제】\n${(exampleTypes[levelId] ?? const <String>[]).asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}',
    '연산 문제에서 자주 만나는 유형을 한 문제씩 미리 풀어 보자.',
    polish: false,
  );

  static String _exampleHeader(int n) =>
      _exampleHeaderFor('H-FN-${n.toString().padLeft(2, '0')}');

  static List<String> _examplesFor(int n) => [
    _exampleHeader(n),
    ..._examplePages[n]!,
  ];

  /// 하이픈이 하나 더 있는 심화 ID는 숫자로 파싱하지 않고 이 맵에서 찾는다.
  /// Word 내용을 옮겨 검증한 칸만 등록한다.
  static final Map<String, List<String>> _pagesById = {};

  static const Map<String, String> _titlesById = {};

  static final Map<int, List<String>> _examplePages = {
    23: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수의 정의',
        stem: 'X={1, 2, 3}에서 Y={a, b, c}로의 대응 중 함수인 것은?',
        options: [
          '1→a, 1→b, 2→c, 3→c',
          '1→b, 2→c',
          '1→a, 2→a, 3→c',
          '1→a, 2→b, 3→c, 3→a',
          '1→c, 3→a',
        ],
        correctIndex: 2,
        left: '묻는 것: 함수인 대응\n볼 것: X의 원소마다 화살표가 하나씩인가',
        right:
            '① 함수는 1, 2, 3이 모두 화살표를 정확히 하나씩 내야 해.\n② 보기마다 1, 2, 3에서 나가는 화살표를 세 봐. 1이 둘(1→a, 1→b)이거나 3이 둘이거나 2·3이 빠진 보기는 탈락이야.\n③ 1→a, 2→a, 3→c는 세 원소가 모두 하나씩이야. 1과 2가 같은 a를 골라도 괜찮아.\n따라서 1→a, 2→a, 3→c가 함수야.\n※ 두 원소가 같은 값을 고르는 건 허용이고, 한 원소가 두 값을 고르거나 빠지면 함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 정의역·공역·치역',
        stem: 'X={1, 2, 3}, Y={a, b, c, d}에서 f(1)=a, f(2)=a, f(3)=c일 때 치역은?',
        options: ['{a, c}', '{a, b, c, d}', '{1, 2, 3}', '{a, b, c}', '{c}'],
        correctIndex: 0,
        left: '묻는 것: 치역\n볼 것: 실제로 선택받은 함숫값',
        right:
            '① 정의역은 X={1, 2, 3}, 공역은 Y={a, b, c, d}야.\n② 함숫값은 f(1)=a, f(2)=a, f(3)=c야. 같은 a는 한 번만 적어.\n③ 선택받은 값은 a, c뿐이야.\n따라서 치역은 {a, c}야.\n※ 공역 {a, b, c, d}와 치역을 섞지 마. b와 d는 선택받지 못했어.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수가 아닌 그래프',
        stem: '다음 중 y를 x의 함수로 나타낼 수 없는 그래프는?\n(x, y는 실수)',
        options: ['y=2x+1', 'y=x²−3', 'y=|x|', 'y=x³', 'x=y²'],
        correctIndex: 4,
        left: '묻는 것: 함수가 아닌 그래프\n볼 것: 같은 x에서 점이 둘인지',
        right:
            '① 세로선 x=k를 그어서 그래프와 만나는 점의 개수를 봐.\n② y=2x+1, y=x²−3, y=|x|, y=x³은 x를 정하면 y가 하나로 정해져.\n③ x=y²에서 x=4를 넣으면 y²=4라서 y=2 또는 y=−2야. 점 (4, 2)와 (4, −2)가 한 세로선 위에 있어.\n따라서 x=y²이 함수가 아닌 그래프야.\n※ x=y²은 옆으로 열린 포물선이야. 모양이 휘어서가 아니라 한 x에 점이 둘이라서 안 돼.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수인 그래프',
        stem: '다음 중 y를 x의 함수로 볼 수 있는 그래프는?\n(x, y는 실수)',
        options: ['x²+y²=4', 'x=y²', 'x=3', 'x=|y|', 'y=x²−2'],
        correctIndex: 4,
        left: '묻는 것: 함수인 그래프\n볼 것: 세로선과 두 번 이상 만나는 곳이 없는지',
        right:
            '① 한 x에 y가 둘 이상 나오는 보기는 함수가 아니야.\n② x²+y²=4는 x=0에서 y=2, −2야. x=y²은 x=4에서 y=2, −2야. x=|y|는 x=2에서 y=2, −2야. x=3은 세로선 위의 점이 모두 x=3이야.\n③ y=x²−2는 x를 정하면 y가 하나로 정해져.\n따라서 y=x²−2가 함수의 그래프야.\n※ 포물선이라도 위로 열리면 함수고 옆으로 열리면 함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수가 아닌 식',
        stem: '각 식을 만족하는 실수 y가 존재하는 x값 전체를 정의역으로 할 때, y를 x의 함수로 나타낼 수 없는 식은?',
        options: ['y=3x−4', 'xy=6', 'y−x²=1', 'x²+y²=25', '2x−y=3'],
        correctIndex: 3,
        left: '묻는 것: 함수가 아닌 식\n볼 것: x를 정했을 때 y가 하나인지',
        right:
            '① x에 수를 하나 넣어서 y가 몇 개 나오는지 봐.\n② x=3을 x²+y²=25에 넣으면 y²=16이라서 y=4 또는 y=−4야.\n③ 나머지는 y=3x−4, y=6/x, y=x²+1, y=2x−3으로 풀려서 y가 하나씩이야.\n따라서 x²+y²=25가 함수가 아닌 식이야.\n※ xy=6은 y=6/x(x≠0)로 풀려. 정의역에서 x=0이 빠질 뿐 y는 하나씩이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 정의역 조건과 치역 읽기',
        stem: '실수 범위에서 f(x)=1/(x−3)의 정의역은?',
        options: [
          '실수 전체',
          'x>3인 실수',
          'x≠−3인 실수 전체',
          'x≠3인 실수 전체',
          'x≠0인 실수 전체',
        ],
        correctIndex: 3,
        left: '묻는 것: 정의역\n볼 것: 분모가 0이 되는 x',
        right:
            '① 분수는 분모가 0이면 값이 없어.\n② 분모 x−3=0이 되는 x는 3이야.\n③ x=3만 빼면 나머지 실수에서는 값이 하나씩 있어.\n따라서 정의역은 x≠3인 실수 전체야.\n※ x>3이라고 쓰면 x=2, 0처럼 값이 있는 수까지 빼 버려.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 구간식과 함수',
        stem: '다음 관계가 모든 실수에서 함수가 되도록 하는 a의 값은?\ny=x+1 (x≤a), y=−x+5 (x≥a)',
        options: ['a=2', 'a=1', 'a=3', 'a=4', '모든 실수 a'],
        correctIndex: 0,
        left: '묻는 것: a의 값\n볼 것: x=a에서 두 식이 모두 쓰이는 점',
        right:
            '① x=a는 두 식에 모두 들어가서 y가 두 개 나올 수 있어.\n② x=a에서 y가 하나이려면 a+1=−a+5여야 해.\n③ 2a=4라서 a=2야. 검산: x=2에서 두 식 모두 y=3이야.\n따라서 a=2야.\n※ 구간이 x<2, x>2처럼 겹치지 않으면 a와 상관없이 함수지만, 이 문제는 x≤a와 x≥a로 겹쳐.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함숫값과 순서쌍',
        stem: 'f(x)=x²−2x일 때 f(−1)+f(3)의 값은?',
        options: ['2', '3', '6', '9', '0'],
        correctIndex: 2,
        left: '묻는 것: f(−1)+f(3)\n볼 것: x에 −1과 3을 각각 대신 쓰기',
        right:
            '① f(−1)=(−1)²−2·(−1)=1+2=3이야.\n② f(3)=3²−2·3=9−6=3이야.\n③ 3+3=6이야.\n따라서 f(−1)+f(3)=6이야.\n※ −2x에 x=−1을 넣을 때 부호를 놓치면 1−2=−1이 돼서 틀려.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수모형',
        stem: 'X={1, 2, 3}, Y={4, 7, 9}인 함수모형에서\n1→4, 2→4, 3→7이야. 옳은 것은?',
        options: [
          '치역은 {4, 7, 9}이다',
          '치역은 {4, 7}이고 9는 선택받지 못했다',
          '4가 두 번 선택받아서 함수가 아니다',
          '치역은 {1, 2, 3}이다',
          '9는 정의역의 원소이다',
        ],
        correctIndex: 1,
        left: '묻는 것: 치역\n볼 것: 모형에서 선택받은 Y의 원소',
        right:
            '① 1, 2, 3이 모두 오른쪽의 값을 하나씩 골랐으니 함수야.\n② 4는 1과 2가 골랐고, 7은 3이 골랐어. 9는 아무도 고르지 않았어.\n③ 선택받은 값만 모으면 치역은 {4, 7}이야. 공역은 Y={4, 7, 9} 그대로야.\n따라서 치역은 {4, 7}이고 9는 선택받지 못했어.\n※ 4가 두 번 선택받는 건 함수에서 괜찮아. 함수가 아닌 건 X의 원소가 둘 이상 고를 때야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 대응표로 함수 여부 판정',
        stem: '집합 X={1, 2, 3}, Y={a, b, c}에서 대응 1→a, 2→a, 3→b에 대한 설명으로 옳은 것은?',
        options: [
          '함수가 아니다(같은 y가 반복된다)',
          '함수가 아니다(c가 쓰이지 않았다)',
          '함수가 아니다(공역과 치역이 다르다)',
          '함수이다(서로 다른 x는 다른 y로 가야 한다)',
          '함수이다(정의역의 모든 원소에 y값이 하나씩 있다)',
        ],
        correctIndex: 4,
        left: '묻는 것: 대응표가 함수인지\n볼 것: 각 x에 y가 정확히 하나인지',
        right:
            '① 1, 2, 3의 오른쪽 값을 각각 확인해.\n② 세 원소 모두 y값을 하나씩 가져. 1과 2가 같은 a를 골라도 괜찮아.\n③ 따라서 이 대응은 함수야.\n※ 공역의 c가 선택받지 않아도 함수의 조건에는 어긋나지 않아.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 공역과 치역 구분',
        stem: 'X={1, 2}, Y={3, 4, 5}, f(1)=3, f(2)=4일 때 치역과 공역에 대한 설명으로 옳은 것은?',
        options: [
          '치역은 {3, 4, 5}이고 공역은 {3, 4}이다',
          '치역은 {3, 4}이고 공역은 {3, 4, 5}이다',
          '치역과 공역은 언제나 같다',
          '치역에는 정의역의 원소 1, 2가 들어간다',
          '5가 선택받지 않았으므로 함수가 아니다',
        ],
        correctIndex: 1,
        left: '묻는 것: 공역과 치역\n볼 것: 미리 정한 집합과 실제로 나온 값',
        right:
            '① 공역은 처음 정해 둔 Y={3, 4, 5}야.\n② 실제 함숫값은 3과 4뿐이라서 치역은 {3, 4}야.\n③ 따라서 치역은 {3, 4}, 공역은 {3, 4, 5}야.\n※ 공역에 선택받지 못한 5가 있어도 함수일 수 있어.',
        polish: false,
      ),
    ],
    24: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 일대일의 뜻',
        stem: '일대일함수의 뜻으로 옳은 것은?',
        options: [
          '서로 다른 두 원소의 함숫값이 항상 서로 다르다',
          '치역과 공역이 언제나 같다',
          '모든 원소의 함숫값이 같은 수이다',
          '함숫값이 모두 양수이다',
          '정의역과 공역의 원소 개수가 같기만 하면 된다',
        ],
        correctIndex: 0,
        left: '묻는 것: 일대일함수의 뜻\n볼 것: 같은 함숫값이 두 번 나오는지',
        right:
            '① x가 다르면 f(x)도 달라야 해.\n② 같은 함숫값을 가진 x가 둘 있으면 일대일이 아니야.\n③ 공역의 원소가 선택받지 못하고 남아도 일대일함수일 수 있어.\n따라서 서로 다른 두 원소의 함숫값이 항상 다른 함수가 일대일함수야.\n※ 치역=공역은 일대일대응의 조건이야. 일대일함수와 섞지 마.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 표·화살표',
        stem: 'X={1, 2, 3}, Y={a, b, c, d}에서 일대일함수인 대응은?',
        options: [
          '1→a, 2→a, 3→b',
          '1→a, 2→b, 3→d',
          '1→c, 2→b, 3→c',
          '1→d, 2→d, 3→d',
          '1→b, 2→c',
        ],
        correctIndex: 1,
        left: '묻는 것: 일대일함수\n볼 것: 함수인지 → 같은 값이 겹치는지',
        right:
            '① 먼저 1, 2, 3이 화살표를 하나씩 내는지 봐. 1→b, 2→c는 3이 빠져서 함수가 아니야.\n② 다음으로 같은 값을 고르는 원소가 있는지 봐. 1→a, 2→a는 a가 겹치고, 1→c, 3→c는 c가 겹치고, 모두 d면 d가 세 번이야.\n③ 1→a, 2→b, 3→d는 a, b, d가 서로 달라. c가 남아도 괜찮아.\n따라서 1→a, 2→b, 3→d가 일대일함수야.\n※ 공역에 남는 원소(c)가 있어도 일대일함수일 수 있어.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 가로선',
        stem: '정의역이 실수 전체일 때, 일대일함수의 그래프인 것은?',
        options: ['y=x²', 'y=|x|', 'y=3', 'y=2x−1', 'y=x²−4x'],
        correctIndex: 3,
        left: '묻는 것: 일대일함수의 그래프\n볼 것: 가로선 y=k가 두 번 이상 만나는지',
        right:
            '① 가로선 y=k가 그래프와 두 번 이상 만나면 서로 다른 x가 같은 y를 가져서 일대일이 아니야.\n② y=x²은 y=4와 x=±2에서, y=|x|는 y=2와 x=±2에서 두 번 만나. y=3은 가로선 자신이고, y=x²−4x는 y=0과 x=0, 4에서 만나.\n③ y=2x−1은 가로선을 어떻게 그어도 한 번만 만나.\n따라서 y=2x−1이야.\n※ 기울기가 0이 아닌 직선만 항상 한 번 만나. y=3은 기울기가 0이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 식',
        stem: 'f(x)=ax+3이 실수 전체에서 일대일함수가 되도록 하는 a의 값의 범위는?',
        options: ['a>0', 'a≥0', 'a≠0', 'a=0', '모든 실수 a'],
        correctIndex: 2,
        left: '묻는 것: a의 범위\n볼 것: f(s)=f(t)이면 s=t인가',
        right:
            '① f(s)=f(t)라면 a·s+3=a·t+3이라서 a·s=a·t야.\n② a≠0이면 양변을 a로 나눠서 s=t가 돼. 그러면 일대일이야.\n③ a=0이면 f(x)=3이라서 상수함수야. 일대일이 아니야.\n따라서 a≠0이야.\n※ a<0도 일대일함수야. a>0만 쓰면 범위가 모자라.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 정의역을 자른 경우',
        stem: 'f(x)=x²이 일대일함수가 되도록 정의역 X를 정할 때 알맞은 것은?',
        options: [
          'X={x | −1≤x≤1}',
          'X={x | x는 실수}',
          'X={−2, 0, 2}',
          'X={x | x≠0}',
          'X={x | x≥0}',
        ],
        correctIndex: 4,
        left: '묻는 것: 일대일이 되는 정의역\n볼 것: x와 −x가 함께 들어 있는지',
        right:
            '① x²은 x와 −x에서 함숫값이 같아. 둘이 함께 정의역에 있으면 일대일이 아니야.\n② −1≤x≤1에는 1과 −1이, 실수 전체에는 2와 −2가, x≠0에도 1과 −1이 있어. X={−2, 0, 2}에서도 f(−2)=f(2)=4야.\n③ x≥0이면 x와 −x가 함께 들어올 수 없어서 일대일이야.\n따라서 X={x | x≥0}야.\n※ X={−2, 0, 2}는 원소가 세 개뿐이어도 −2와 2가 같은 값 4를 가져.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 증가·감소',
        stem: 'x가 커질수록 f(x)가 항상 작아지는 함수 f에 대해 옳은 것은?',
        options: [
          '함숫값이 같은 x가 있어서 일대일함수가 아니다',
          '치역이 언제나 공역과 같아서 일대일대응이다',
          '서로 다른 x마다 함숫값이 달라서 일대일함수이다',
          '증가하는 함수만 일대일함수이다',
          '이 함수는 상수함수이다',
        ],
        correctIndex: 2,
        left: '묻는 것: 일대일함수인가\n볼 것: s<t일 때 f(s)와 f(t)의 크기',
        right:
            '① s<t이면 f(s)>f(t)야.\n② 그래서 서로 다른 두 x의 함숫값은 항상 달라.\n③ 항상 증가하는 함수도 마찬가지로 일대일이야. 다만 치역이 공역과 같은지는 따로 봐야 해.\n따라서 이 함수는 일대일함수야.\n※ 증가든 감소든 계속 한쪽으로 움직이면 일대일이야. 일대일대응이 되는지는 치역과 공역을 따로 봐.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 증가·감소와 일대일',
        stem: '실수 전체에서 f(x)=−3x+2가 일대일함수인 이유로 옳은 것은?',
        options: [
          '기울기가 0이 아니어서 계속 감소하기 때문이다',
          '상수항이 양수이기 때문이다',
          '이차항이 없기 때문이다',
          '치역과 공역이 같기 때문이다',
          '정의역이 실수 전체이기 때문이다',
        ],
        correctIndex: 0,
        left: '묻는 것: 일대일인 이유\n볼 것: x가 커질 때 함숫값의 방향',
        right:
            '① 기울기 −3은 0이 아니고 음수야.\n② x가 커질수록 f(x)는 계속 작아져. 서로 다른 x가 같은 함숫값을 가질 수 없어.\n③ 따라서 f(x)=−3x+2는 일대일함수야.\n※ 감소하는 함수도 한 방향으로만 움직이면 일대일이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 일차함수의 기울기 조건',
        stem: 'f(x)=ax+1이 실수 전체에서 일대일함수가 되도록 하는 a의 조건은?',
        options: ['a>0', 'a≥0', 'a=0', 'a≤0', 'a≠0'],
        correctIndex: 4,
        left: '묻는 것: a의 조건\n볼 것: 상수함수가 되는 값을 제외했는지',
        right:
            '① a=0이면 f(x)=1인 상수함수라서 서로 다른 x의 함숫값이 같아.\n② a>0이면 계속 증가하고 a<0이면 계속 감소하므로 모두 일대일이야.\n③ 따라서 필요한 조건은 a≠0이야.\n※ a>0만 쓰면 감소하는 일대일함수를 빠뜨려.',
        polish: false,
      ),
    ],
    25: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 일대일대응의 뜻',
        stem: '일대일대응의 뜻으로 옳은 것은?',
        options: [
          '서로 다른 원소의 함숫값이 다르기만 하면 된다',
          '공역의 모든 원소가 선택받기만 하면 된다',
          '서로 다른 원소의 함숫값이 다르고 공역의 모든 원소가 선택받는다',
          '치역이 원소 한 개로 이루어진다',
          '정의역과 공역의 원소 개수가 같기만 하면 된다',
        ],
        correctIndex: 2,
        left: '묻는 것: 일대일대응의 뜻\n볼 것: 일대일과 치역=공역 두 가지',
        right:
            '① 일대일대응은 일대일함수이면서 치역이 공역과 같은 함수야.\n② 일대일만 만족하면 공역에 선택받지 못하는 원소가 남을 수 있어.\n③ 원소 개수가 같다는 것만으로는 부족해. 같은 값을 둘이 고르면서 다른 값이 남을 수도 있어.\n따라서 일대일이면서 공역 전체가 선택받는 함수가 일대일대응이야.\n※ 두 조건 중 하나만 있으면 일대일대응이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 표·화살표',
        stem: 'X={1, 2, 3}, Y={a, b, c}에서 일대일대응인 것은?',
        options: [
          '1→c, 2→a, 3→b',
          '1→a, 2→a, 3→b',
          '1→a, 2→b, 3→b',
          '1→a, 2→b',
          '1→a, 2→b, 3→c, 3→a',
        ],
        correctIndex: 0,
        left: '묻는 것: 일대일대응\n볼 것: 함수 → 일대일 → 공역이 남지 않음',
        right:
            '① 함수인지 봐. 1→a, 2→b는 3이 빠졌고, 3→c와 3→a는 3이 둘이라 함수가 아니야.\n② 남은 보기 중 1→a, 2→a, 3→b와 1→a, 2→b, 3→b는 같은 값이 겹쳐서 일대일이 아니야.\n③ 1→c, 2→a, 3→b는 a, b, c가 한 번씩 선택받았어.\n따라서 1→c, 2→a, 3→b가 일대일대응이야.\n※ 원소 개수가 3개씩이라도 화살표가 겹치면 일대일대응이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 치역과 공역',
        stem: 'X={1, 2, 3}, Y={4, 5, 6, 7}, f(1)=4, f(2)=5, f(3)=6일 때 옳은 것은?',
        options: [
          '일대일대응이다',
          '일대일함수이지만 7이 치역에 없어서 일대일대응은 아니다',
          '함수가 아니다',
          '일대일함수가 아니다',
          '치역이 공역과 같다',
        ],
        correctIndex: 1,
        left: '묻는 것: 일대일대응인가\n볼 것: 치역과 공역 비교',
        right:
            '① 함숫값 4, 5, 6이 서로 달라서 일대일함수야.\n② 치역은 {4, 5, 6}이고 공역은 {4, 5, 6, 7}이야.\n③ 공역의 7이 선택받지 못해서 치역과 공역이 달라.\n따라서 일대일함수이지만 일대일대응은 아니야.\n※ 원소 개수가 3과 4로 다르면 일대일대응이 될 수 없어.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 식',
        stem: '정의역과 공역이 모두 실수 전체일 때, 일대일대응인 것은?',
        options: ['f(x)=x²', 'f(x)=|x|', 'f(x)=5', 'f(x)=3x−1', 'f(x)=x²−4'],
        correctIndex: 3,
        left: '묻는 것: 일대일대응\n볼 것: 가로선이 한 번만 만나고, y가 모든 실수를 덮는지',
        right:
            '① y=k인 가로선이 모든 k에서 정확히 한 번 만나야 해.\n② f(x)=3x−1은 3x−1=k를 풀면 x=(k+1)/3 하나라서 모든 k에서 한 번이야.\n③ x²과 |x|는 k<0에서 만나지 않고 k>0에서 두 번 만나. 5는 가로선 자신이야. x²−4는 k<−4에서 안 만나.\n따라서 f(x)=3x−1이야.\n※ 일대일이어도 치역이 실수 전체가 아니면 일대일대응이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 공역을 바꾼 경우',
        stem: 'f(x)=x² (x≥0)이 일대일대응이 되도록 공역 Y를 정하면?',
        options: [
          'Y={y | y≥0}',
          'Y={y | y는 실수}',
          'Y={y | y>0}',
          'Y={y | y≥1}',
          'Y={y | y≤0}',
        ],
        correctIndex: 0,
        left: '묻는 것: 공역\n볼 것: 치역을 먼저 구하기',
        right:
            '① x≥0에서 x²은 증가하니까 일대일이야. 치역은 {y | y≥0}이야.\n② 일대일대응이 되려면 공역과 치역이 같아야 해.\n③ 그래서 Y={y | y≥0}이야. y>0이나 y≥1이면 f(0)=0이 공역에 없어서 함수가 아니야.\n따라서 Y={y | y≥0}야.\n※ 공역을 실수 전체로 크게 잡으면 음수가 선택받지 못해서 일대일대응이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 원소 개수',
        stem: 'X={1, 2, 3}에서 Y={a, b, c}로의 일대일대응의 개수는?',
        options: ['3', '9', '27', '8', '6'],
        correctIndex: 4,
        left: '묻는 것: 일대일대응의 개수\n볼 것: 1, 2, 3이 차례로 고를 수 있는 값의 수',
        right:
            '① 1은 a, b, c 중 3가지를 고를 수 있어.\n② 2는 1이 고른 것을 빼고 2가지, 3은 남은 1가지야.\n③ 3·2·1=6이야.\n따라서 일대일대응은 6개야.\n※ 27은 일대일이 아닌 것까지 센 함수의 개수(3³)야.',
        polish: false,
      ),
    ],
    26: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 상수함수 고르기',
        stem: '정의역이 실수 전체일 때, 상수함수인 것은?',
        options: ['f(x)=x−6', 'f(x)=−6x', 'f(x)=−6', 'f(x)=|x|−6', 'f(x)=x²−6'],
        correctIndex: 2,
        left: '묻는 것: 상수함수\n볼 것: x가 달라도 함숫값이 같은가',
        right:
            '① x=0과 x=1을 넣어 함숫값을 비교해 봐.\n② x−6은 −6, −5이고, −6x는 0, −6이고, |x|−6은 −6, −5이고, x²−6은 −6, −5야.\n③ f(x)=−6은 x가 무엇이든 −6이야.\n따라서 f(x)=−6이 상수함수야.\n※ −6이 식에 들어 있다고 모두 상수함수는 아니야. x가 남아 있으면 값이 달라져.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함숫값',
        stem: 'f가 상수함수이고 f(2)=5일 때 f(1)+f(7)의 값은?',
        options: ['5', '8', '12', '10', '15'],
        correctIndex: 3,
        left: '묻는 것: f(1)+f(7)\n볼 것: 상수함수의 함숫값은 모두 같다',
        right:
            '① f가 상수함수이고 f(2)=5이니까 f(x)=5야.\n② f(1)=5, f(7)=5야.\n③ 5+5=10이야.\n따라서 f(1)+f(7)=10이야.\n※ 값 하나(5)만 답하거나 x값을 더해서(1+7=8) 풀지 않게 조심해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 치역·공역',
        stem: 'f: ℝ→ℝ가 f(x)=4일 때 치역은?',
        options: ['실수 전체', '{0, 4}', '{y | y≥4}', '{4}', '공집합'],
        correctIndex: 3,
        left: '묻는 것: 치역\n볼 것: 실제로 선택받은 값',
        right:
            '① 모든 x가 4를 골라.\n② 선택받은 y는 4뿐이야.\n③ 공역은 실수 전체지만 치역은 {4}야.\n따라서 치역은 {4}야.\n※ 공역(실수 전체)과 치역을 섞지 마.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 일대일 판정',
        stem: '다음 중 일대일함수인 것은? (모두 f(x)=5)',
        options: [
          '정의역이 {1, 2}인 f(x)=5',
          '정의역이 {1}인 f(x)=5',
          '정의역이 {1, 2, 3}인 f(x)=5',
          '정의역이 {−1, 1}인 f(x)=5',
          '정의역이 실수 전체인 f(x)=5',
        ],
        correctIndex: 1,
        left: '묻는 것: 일대일함수\n볼 것: 정의역의 원소 개수',
        right:
            '① 일대일은 서로 다른 두 원소가 같은 값을 가지면 안 돼.\n② 정의역에 원소가 둘 이상이면 모두 5를 골라서 일대일이 아니야.\n③ 정의역이 {1}이면 서로 다른 두 원소가 없어서 일대일이야.\n따라서 정의역이 {1}인 상수함수가 일대일함수야.\n※ 정의역의 원소가 하나뿐이면 상수함수도 일대일이야. 둘 이상일 때만 일대일이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 그래프',
        stem: '다음 중 상수함수의 그래프는?',
        options: [
          'y축에 평행한 직선 x=3',
          '원점을 지나는 직선 y=x',
          'x축에 평행한 직선 y=3',
          '기울기가 −1인 직선',
          '꼭짓점이 있는 포물선',
        ],
        correctIndex: 2,
        left: '묻는 것: 상수함수의 그래프\n볼 것: y=c 꼴',
        right:
            '① 상수함수는 모든 x에서 y=c야.\n② 그래서 그래프는 x축에 평행한 직선이야.\n③ x=3은 세로선이라서 한 x에 y가 무수히 많아. 함수가 아니야.\n따라서 x축에 평행한 직선 y=3이야.\n※ 가로선은 함수지만 일대일이 아니고, 세로선은 함수 자체가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수모형',
        stem: 'X={1, 2, 3}에서 Y={4, 5, 6}으로 가는 함수모형 중 상수함수인 것은?',
        options: [
          '1→4, 2→5, 3→6',
          '1→5, 2→5, 3→5',
          '1→4, 2→4, 3→5',
          '1→5, 2→5, 3→6',
          '1→6, 2→5, 3→4',
        ],
        correctIndex: 1,
        left: '묻는 것: 상수함수의 모형\n볼 것: 세 화살표가 모두 같은 곳을 가리키는가',
        right:
            '① 상수함수는 1, 2, 3이 모두 같은 값을 골라.\n② 1→4, 2→5, 3→6과 1→6, 2→5, 3→4는 모두 다르게 골라. 1→4, 2→4, 3→5와 1→5, 2→5, 3→6은 한 개만 달라.\n③ 1→5, 2→5, 3→5는 셋 다 5를 골라.\n따라서 1→5, 2→5, 3→5가 상수함수 모형이야.\n※ 두 개가 같은 값이어도 나머지 하나가 다르면 상수함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 계수 조건',
        stem: 'f(x)=(a−2)x+3이 상수함수가 되도록 하는 a의 값은?',
        options: ['−2', '3', '0', '2', '1'],
        correctIndex: 3,
        left: '묻는 것: a의 값\n볼 것: x의 계수',
        right:
            '① 상수함수가 되려면 x의 계수가 0이어야 해.\n② a−2=0이라서 a=2야.\n③ 검산: a=2이면 f(x)=3이라서 상수함수야.\n따라서 a=2야.\n※ 상수항 3과 헷갈려서 a=3이라고 하지 마. 0이 되어야 하는 건 x의 계수야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 상수함수의 개수',
        stem: 'X={1, 2, 3}에서 Y={a, b, c, d}로의 상수함수의 개수는?',
        options: ['1', '4', '3', '12', '64'],
        correctIndex: 1,
        left: '묻는 것: 상수함수의 개수\n볼 것: 공역에서 하나를 고르는 방법',
        right:
            '① 상수함수는 모든 x가 같은 값 하나를 골라.\n② 그 값은 공역 Y의 원소 4개 중 하나야.\n③ 그래서 상수함수는 4개야.\n따라서 상수함수는 4개야.\n※ 64는 상수가 아닌 것까지 센 함수의 개수(4³)야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 상수함수와 합성',
        stem: 'f(x)=5(상수함수), g(x)=2x+1일 때 (g∘f)(3)+(f∘g)(3)의 값은?',
        options: ['16', '11', '5', '21', '12'],
        correctIndex: 0,
        left: '묻는 것: (g∘f)(3)+(f∘g)(3)\n볼 것: 바깥 함수에 안쪽 값 넣기',
        right:
            '① (g∘f)(3)=g(f(3))=g(5)=2·5+1=11이야.\n② (f∘g)(3)=f(g(3))=f(7)=5야. f는 무엇을 넣어도 5야.\n③ 11+5=16이야.\n따라서 16이야.\n※ 바깥이 상수함수면 안쪽 g가 무엇이든 결과는 5야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 조건 두 개로 계수 찾기',
        stem: 'f(x)=(a−3)x+(b+1)이 상수함수이고 f(2)=6일 때 a+b의 값은?',
        options: ['5', '6', '8', '9', '11'],
        correctIndex: 2,
        left: '묻는 것: a+b\n볼 것: 상수함수 조건 → 함숫값 조건',
        right:
            '① 상수함수니까 x의 계수 a−3=0이라서 a=3이야.\n② 그러면 f(x)=b+1이고 f(2)=6이니까 b+1=6이라서 b=5야.\n③ a+b=3+5=8이야.\n따라서 a+b=8이야.\n※ f(2)=6에 x=2를 넣어서 (a−3)·2+(b+1)=6으로 풀면 식이 하나 모자라. 먼저 계수 조건을 써.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 상수가 아닌 함수의 개수',
        stem: 'X={1, 2, 3}에서 Y={a, b}로의 함수 중 상수함수가 아닌 것의 개수는?',
        options: ['2', '3', '8', '4', '6'],
        correctIndex: 4,
        left: '묻는 것: 상수가 아닌 함수의 개수\n볼 것: 전체 함수의 개수 − 상수함수의 개수',
        right:
            '① 함수는 1, 2, 3이 각각 a, b 중 하나를 골라서 2·2·2=8개야.\n② 상수함수는 모두 a이거나 모두 b인 2개야.\n③ 8−2=6이야.\n따라서 상수가 아닌 함수는 6개야.\n※ 8은 상수함수까지 포함한 전체 함수의 개수야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 응용: 정액 요금',
        stem:
            '한 놀이공원은 몇 시간을 이용해도 이용권이 5000원이야.\n이용 시간 x(시간)에 대한 요금을 f(x)(원)라 할 때 옳은 것은?',
        options: [
          'f는 일대일함수이다',
          'f는 항등함수이다',
          'f(2)=10000이다',
          'f는 상수함수이고 치역은 {5000}이다',
          '치역은 양의 실수 전체이다',
        ],
        correctIndex: 3,
        left: '묻는 것: 요금 함수의 종류\n볼 것: x가 달라도 값이 같은가',
        right:
            '① 이용 시간이 달라도 요금은 늘 5000원이야.\n② 그래서 f(x)=5000이라서 상수함수야.\n③ 선택받은 값은 5000 하나뿐이라서 치역은 {5000}이야.\n따라서 f는 상수함수이고 치역은 {5000}이야.\n※ 시간이 늘면 요금도 느는 함수(f(x)=2500x 같은 것)와 구별해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 심화: 정의역을 정해 상수함수 만들기',
        stem: 'f(x)=x²−2x+3을 정의역 X={0, a}에서 생각하자.\nf가 상수함수일 때 a(a≠0)의 값은?',
        options: ['2', '−2', '1', '3', '−1'],
        correctIndex: 0,
        left: '묻는 것: a의 값\n볼 것: f(0)=f(a)',
        right:
            '① 정의역에 0과 a뿐이라서 상수함수이려면 f(0)=f(a)여야 해.\n② f(0)=3이고 f(a)=a²−2a+3이야. 같다고 놓으면 a²−2a=0이야.\n③ a(a−2)=0에서 a=0 또는 a=2인데 a≠0이라서 a=2야. 검산: f(2)=4−4+3=3이야.\n따라서 a=2야.\n※ a=0이면 정의역에 원소가 하나뿐이야. 조건 a≠0을 꼭 써야 해.',
        polish: false,
      ),
    ],
    27: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 항등함수 고르기',
        stem: '정의역이 실수 전체일 때, 항등함수인 것은?',
        options: ['f(x)=x+1', 'f(x)=2x', 'f(x)=|x|', 'f(x)=3x−2x', 'f(x)=x²'],
        correctIndex: 3,
        left: '묻는 것: 항등함수\n볼 것: 정리했을 때 f(x)=x인가',
        right:
            '① 항등함수는 모든 x에서 f(x)=x야.\n② 3x−2x를 정리하면 x야.\n③ x+1은 f(0)=1, 2x는 f(1)=2, |x|는 f(−1)=1, x²은 f(2)=4라서 x와 달라.\n따라서 f(x)=3x−2x가 항등함수야.\n※ 식이 길어 보여도 정리해서 x가 되면 항등함수야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함숫값',
        stem: 'f가 항등함수일 때 f(5)+f(−2)의 값은?',
        options: ['3', '7', '−3', '−10', '10'],
        correctIndex: 0,
        left: '묻는 것: f(5)+f(−2)\n볼 것: 항등함수는 f(x)=x',
        right:
            '① 항등함수는 f(x)=x야.\n② f(5)=5, f(−2)=−2야.\n③ 5+(−2)=3이야.\n따라서 f(5)+f(−2)=3이야.\n※ −2의 함숫값을 절댓값으로 착각해서 5+2=7로 하지 마.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 성질',
        stem: 'X={1, 2, 3}에서 X로의 항등함수에 대해 옳은 것은?',
        options: [
          '일대일함수가 아니다',
          '일대일대응이고 역함수는 자기 자신이다',
          '치역이 원소 한 개로 이루어진다',
          '역함수가 없다',
          '상수함수이기도 하다',
        ],
        correctIndex: 1,
        left: '묻는 것: 항등함수의 성질\n볼 것: 1→1, 2→2, 3→3',
        right:
            '① 항등함수는 1→1, 2→2, 3→3이야.\n② 함숫값이 서로 다르고 치역이 {1, 2, 3}이라서 일대일대응이야.\n③ 화살표를 거꾸로 해도 똑같아서 역함수는 자기 자신이야.\n따라서 일대일대응이고 역함수는 자기 자신이야.\n※ 원소가 하나뿐인 집합이 아니라면 항등함수는 상수함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 그래프',
        stem: '항등함수의 그래프는?',
        options: [
          'x축에 평행한 직선',
          '원점을 지나는 직선 y=x',
          'y축에 평행한 직선',
          '원점을 지나고 기울기가 2인 직선',
          '점 (0, 1)을 지나는 직선 y=x+1',
        ],
        correctIndex: 1,
        left: '묻는 것: 항등함수의 그래프\n볼 것: y=x',
        right:
            '① 항등함수는 f(x)=x라서 y=x야.\n② 점 (0, 0), (1, 1), (2, 2)를 지나는 직선이야.\n③ 기울기가 2이면 y=2x이고, 점 (0, 1)을 지나면 y=x+1이라서 항등함수가 아니야.\n따라서 원점을 지나는 직선 y=x야.\n※ 기울기가 1이어도 원점을 지나지 않으면 항등함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함수모형',
        stem: 'X={1, 2, 3}에서 X로 가는 함수모형 중 항등함수인 것은?',
        options: [
          '1→2, 2→3, 3→1',
          '1→1, 2→1, 3→1',
          '1→1, 2→2, 3→3',
          '1→3, 2→2, 3→1',
          '1→1, 2→3, 3→2',
        ],
        correctIndex: 2,
        left: '묻는 것: 항등함수의 모형\n볼 것: 모든 원소가 자기 자신을 고르는가',
        right:
            '① 항등함수는 각 원소가 자기 자신을 골라.\n② 1→2, 2→3, 3→1은 모두 다른 원소를, 1→1, 2→1, 3→1은 모두 1을 골라.\n③ 1→3, 2→2, 3→1과 1→1, 2→3, 3→2는 일부만 자기 자신을 골라. 1→1, 2→2, 3→3만 전부야.\n따라서 1→1, 2→2, 3→3이 항등함수 모형이야.\n※ 일부 원소만 자기 자신을 고르는 대응은 항등함수가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 항등함수와 합성',
        stem: '항등함수 I와 g(x)=3x−2에 대해 (g∘I)(4)+(I∘g)(1)의 값은?',
        options: ['9', '10', '12', '1', '11'],
        correctIndex: 4,
        left: '묻는 것: (g∘I)(4)+(I∘g)(1)\n볼 것: I는 넣은 값을 그대로 둔다',
        right:
            '① (g∘I)(4)=g(I(4))=g(4)=3·4−2=10이야.\n② (I∘g)(1)=I(g(1))=I(1)=1이야. g(1)=3·1−2=1이야.\n③ 10+1=11이야.\n따라서 11이야.\n※ I를 합성해도 상대 함수의 값은 그대로야. 그래서 (g∘I)(4)=g(4)이고 (I∘g)(1)=g(1)이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 집합 위의 항등함수',
        stem: 'X={1, 2, 3}에서 X로의 일대일대응 f가 f(1)=1, f(3)=3을 만족할 때 f(2)의 값은?',
        options: ['1', '3', '0', '알 수 없다', '2'],
        correctIndex: 4,
        left: '묻는 것: f(2)\n볼 것: 일대일대응이라서 모든 원소가 한 번씩 선택받는다',
        right:
            '① f가 일대일대응이면 치역은 X={1, 2, 3}이고 함숫값이 서로 달라.\n② 1과 3은 f(1), f(3)이 이미 골랐어.\n③ 남은 2를 f(2)가 골라야 해. 그래서 f(2)=2이고 f는 항등함수야.\n따라서 f(2)=2야.\n※ f(2)가 1이나 3이면 함숫값이 겹쳐서 일대일이 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 계수 조건',
        stem: 'f(x)=(a−4)x+b−3이 항등함수일 때 a+b의 값은?',
        options: ['7', '6', '9', '8', '2'],
        correctIndex: 3,
        left: '묻는 것: a+b\n볼 것: 계수 비교: x의 계수 1, 상수항 0',
        right:
            '① 항등함수는 f(x)=x야. 그래서 x의 계수는 1, 상수항은 0이어야 해.\n② a−4=1이라서 a=5이고, b−3=0이라서 b=3이야.\n③ a+b=5+3=8이야.\n따라서 a+b=8이야.\n※ a−4=0으로 놓으면 상수함수 조건이야. 항등함수는 x의 계수가 1이어야 해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 서로 같은 함수',
        stem: 'X⊂{−1, 0, 1, 2}일 때 f(x)=x²과 항등함수 g(x)=x가 서로 같은 함수가 되는 가장 큰 X는?',
        options: ['{−1, 0, 1}', '{0, 1, 2}', '{0, 1}', '{1}', '{−1, 1}'],
        correctIndex: 2,
        left: '묻는 것: 가장 큰 X\n볼 것: f(x)=g(x)가 되는 x',
        right:
            '① 서로 같은 함수가 되려면 정의역의 모든 x에서 x²=x여야 해.\n② x²=x를 풀면 x(x−1)=0이라서 x=0 또는 x=1이야.\n③ 후보 −1, 0, 1, 2 중 이를 만족하는 건 0과 1이라서 X={0, 1}이야.\n따라서 X={0, 1}이야.\n※ {1}도 같은 함수가 되지만 가장 큰 X가 아니야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 합성해도 그대로인 함수',
        stem: 'f(x)=2x+1이고 (g∘f)(x)=2x+1일 때 g(x)는? (정의역은 실수 전체)',
        options: ['g(x)=2x+1', 'g(x)=x', 'g(x)=1', 'g(x)=2x', 'g(x)=x+1'],
        correctIndex: 1,
        left: '묻는 것: g(x)\n볼 것: g(f(x))=f(x)',
        right:
            '① g(f(x))=f(x)라서 g(2x+1)=2x+1이야.\n② 2x+1은 모든 실수를 덮으니까 u=2x+1로 놓으면 g(u)=u가 모든 u에서 성립해.\n③ 그래서 g는 항등함수 g(x)=x야.\n따라서 g(x)=x야.\n※ g(x)=2x+1을 넣으면 g(f(x))=2(2x+1)+1=4x+3이라서 안 맞아.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 심화: 두 번 합성하면 항등',
        stem: 'f(x)=ax+3이고 (f∘f)(x)=x일 때 a의 값은?',
        options: ['1', '−1', '0', '3', '−3'],
        correctIndex: 1,
        left: '묻는 것: a의 값\n볼 것: (f∘f)(x)를 구해서 x와 비교',
        right:
            '① (f∘f)(x)=f(ax+3)=a(ax+3)+3=a²x+3a+3이야.\n② 이것이 x와 같으려면 a²=1이고 3a+3=0이야.\n③ 3a+3=0에서 a=−1이야. a=−1이면 a²=1도 만족해.\n따라서 a=−1이야.\n※ a=1이면 a²=1이지만 3a+3=6≠0이야. f(f(x))=x여도 f가 항등함수는 아니야(f(x)=−x+3).',
        polish: false,
      ),
    ],
    28: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · f∘g 식',
        stem: 'f(x)=3x+1, g(x)=x−2일 때 (f∘g)(x)는?',
        options: ['3x−1', '4x−1', '3x−6', '3x+5', '3x−5'],
        correctIndex: 4,
        left: '묻는 것: (f∘g)(x)\n볼 것: 안쪽 g(x)를 f에 넣기',
        right:
            '① (f∘g)(x)=f(g(x))=f(x−2)야.\n② f(x−2)=3(x−2)+1=3x−6+1이야.\n③ 3x−6+1=3x−5야.\n따라서 (f∘g)(x)=3x−5야.\n※ 3x−1은 순서를 바꾼 (g∘f)(x)=(3x+1)−2야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 함숫값',
        stem: 'f(x)=2x+3, g(x)=x²일 때 (g∘f)(1)+(f∘g)(2)의 값은?',
        options: ['74', '16', '25', '11', '36'],
        correctIndex: 4,
        left: '묻는 것: (g∘f)(1)+(f∘g)(2)\n볼 것: 안쪽부터 계산',
        right:
            '① (g∘f)(1)=g(f(1))=g(5)=25야. f(1)=2·1+3=5야.\n② (f∘g)(2)=f(g(2))=f(4)=2·4+3=11이야.\n③ 25+11=36이야.\n따라서 합은 36이야.\n※ g(f(2))처럼 x값을 바꿔 넣거나 순서를 바꾸면 74나 16이 나와.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 표·화살표 합성',
        stem:
            'f(1)=b, f(2)=a, f(3)=c이고 g(a)=p, g(b)=q, g(c)=p일 때\n(g∘f)(1), (g∘f)(2), (g∘f)(3)을 차례로 쓴 것은?',
        options: ['p, q, p', 'b, a, c', 'p, p, q', 'q, p, p', 'q, q, p'],
        correctIndex: 3,
        left: '묻는 것: (g∘f)(1), (g∘f)(2), (g∘f)(3)\n볼 것: f가 보낸 값을 g에 넣기',
        right:
            '① (g∘f)(1)=g(f(1))=g(b)=q야.\n② (g∘f)(2)=g(a)=p, (g∘f)(3)=g(c)=p야.\n③ 차례로 q, p, p야.\n따라서 q, p, p야.\n※ b, a, c는 f의 함숫값이고, g를 한 번 더 거쳐야 해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 이차식이 들어간 합성',
        stem: 'f(x)=x²+1, g(x)=x−2일 때 (f∘g)(x)는?',
        options: ['x²−4x+5', 'x²−1', 'x²+x−1', 'x²−3', 'x²−4x−3'],
        correctIndex: 0,
        left: '묻는 것: (f∘g)(x)\n볼 것: g(x)를 f의 x 자리에 넣기',
        right:
            '① (f∘g)(x)=f(x−2)=(x−2)²+1이야.\n② (x−2)²=x²−4x+4이야.\n③ x²−4x+4+1=x²−4x+5야.\n따라서 (f∘g)(x)=x²−4x+5야.\n※ x²−1은 순서를 바꾼 (g∘f)(x)=(x²+1)−2야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · f∘g=g∘f가 되는 상수',
        stem: 'f(x)=2x+1, g(x)=3x+k일 때 f∘g=g∘f가 되도록 하는 k의 값은?',
        options: ['0', '2', '1', '3', '−1'],
        correctIndex: 1,
        left: '묻는 것: k의 값\n볼 것: 두 합성함수를 각각 구해 같다고 놓기',
        right:
            '① (f∘g)(x)=2(3x+k)+1=6x+2k+1이야.\n② (g∘f)(x)=3(2x+1)+k=6x+3+k야.\n③ 2k+1=3+k에서 k=2야.\n따라서 k=2야.\n※ x의 계수 6은 같아서 상수항만 비교하면 돼.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 응용: 환전과 수수료',
        stem:
            'x달러를 원으로 바꾸는 함수를 f(x)=1300x, 수수료 2000원을 빼는 함수를 g(x)=x−2000이라 하자.\n10달러를 바꿀 때 받는 금액(원)은?',
        options: ['13000', '15000', '10000', '11000', '−1990'],
        correctIndex: 3,
        left: '묻는 것: (g∘f)(10)\n볼 것: 먼저 환전, 그다음 수수료',
        right:
            '① 먼저 환전하면 f(10)=1300·10=13000이야.\n② 그다음 수수료를 빼면 g(13000)=13000−2000=11000이야.\n③ 그래서 (g∘f)(10)=11000이야.\n따라서 받는 금액은 11000원이야.\n※ 13000은 수수료를 안 뺀 금액이고, −1990은 g(10)이라서 순서를 거꾸로 한 값이야.',
        polish: false,
      ),
    ],
    29: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 역함수 식',
        stem: 'f(x)=3x−6의 역함수는?',
        options: ['(x−6)/3', '3x+6', 'x/3−6', '1/(3x−6)', '(x+6)/3'],
        correctIndex: 4,
        left: '묻는 것: f⁻¹(x)\n볼 것: y=f(x)에서 x를 y로 풀기',
        right:
            '① y=3x−6으로 놓아.\n② x에 대해 풀면 3x=y+6이라서 x=(y+6)/3이야.\n③ x와 y를 바꾸면 f⁻¹(x)=(x+6)/3이야.\n따라서 f⁻¹(x)=(x+6)/3이야.\n※ 검산: f(f⁻¹(3))=f(3)=3이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · f⁻¹(a)의 값',
        stem: 'f(x)=2x+5일 때 f⁻¹(9)의 값은?',
        options: ['23', '7', '2', '4', '14'],
        correctIndex: 2,
        left: '묻는 것: f⁻¹(9)\n볼 것: f(□)=9가 되는 □',
        right:
            '① f⁻¹(9)=t라고 하면 f(t)=9야.\n② 2t+5=9에서 2t=4야.\n③ t=2야.\n따라서 f⁻¹(9)=2야.\n※ f(9)=23은 역함수가 아니라 원래 함수의 값이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 역함수가 있는 함수',
        stem: '정의역과 공역이 모두 실수 전체일 때 역함수가 있는 함수는?',
        options: [
          'f(x)=−2x+7',
          'f(x)=x²+1',
          'f(x)=|x|',
          'f(x)=4',
          'f(x)=x²−2x',
        ],
        correctIndex: 0,
        left: '묻는 것: 역함수가 있는 함수\n볼 것: 일대일대응인가',
        right:
            '① 역함수가 있으려면 일대일대응이어야 해.\n② x²+1과 |x|와 x²−2x는 같은 y가 두 x에서 나와. 4는 상수함수야.\n③ f(x)=−2x+7은 가로선과 한 번씩 만나고 y가 모든 실수를 덮어.\n따라서 f(x)=−2x+7이야.\n※ 이차함수는 정의역을 제한하면 역함수를 만들 수 있지만 실수 전체에서는 없어.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 심화: f⁻¹=f',
        stem: 'f(x)=ax+3의 역함수가 자기 자신(f⁻¹=f)일 때 a의 값은?',
        options: ['1', '0', '−1', '3', '−3'],
        correctIndex: 2,
        left: '묻는 것: a의 값\n볼 것: (f∘f)(x)=x',
        right:
            '① f⁻¹=f이면 (f∘f)(x)=x야.\n② (f∘f)(x)=a(ax+3)+3=a²x+3a+3이야.\n③ a²=1이고 3a+3=0이라서 a=−1이야.\n따라서 a=−1이야.\n※ a=1이면 3a+3=6이라서 안 돼. a=0이면 상수함수라 역함수가 없어.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 정의역을 제한한 이차함수',
        stem: 'f(x)=x²+1 (x≥0)의 역함수 f⁻¹에 대해 f⁻¹(10)의 값은?',
        options: ['−3', '9', '3', '11', '3 또는 −3'],
        correctIndex: 2,
        left: '묻는 것: f⁻¹(10)\n볼 것: x²+1=10, x≥0',
        right:
            '① f⁻¹(10)=t라고 하면 f(t)=10이고 t≥0이야.\n② t²+1=10에서 t²=9야.\n③ t≥0이라서 t=3이야.\n따라서 f⁻¹(10)=3이야.\n※ 정의역이 x≥0이라서 −3은 안 돼. 역함수는 값이 하나여야 해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 응용: 요금에서 거리 구하기',
        stem:
            '택시 요금이 거리 x(km)에 대해 f(x)=1000x+3000(원)이다.\n요금이 8000원일 때 이동한 거리(km)는?',
        options: ['11', '8', '4', '6', '5'],
        correctIndex: 4,
        left: '묻는 것: f⁻¹(8000)\n볼 것: 요금 → 거리로 되돌리기',
        right:
            '① 거리를 t라고 하면 f(t)=8000이야.\n② 1000t+3000=8000에서 1000t=5000이야.\n③ t=5이야.\n따라서 이동한 거리는 5km야.\n※ 8000÷1000=8처럼 기본요금 3000원을 빼지 않고 나누면 틀려.',
        polish: false,
      ),
    ],
    30: [
      TheoryMcPage.encode(
        badge: '유형별 예제 · 분류 종합',
        stem: 'f: ℝ→ℝ, f(x)=−2x+6에 대해 옳은 것은?',
        options: [
          '일대일함수이지만 일대일대응은 아니다',
          '상수함수이다',
          '항등함수이다',
          '일대일대응이고 f⁻¹(x)=(6−x)/2이다',
          '역함수가 없다',
        ],
        correctIndex: 3,
        left: '묻는 것: 함수의 종류\n볼 것: 일대일 → 치역=공역 → 역함수',
        right:
            '① 기울기가 0이 아닌 직선이라서 일대일이고 치역이 실수 전체야.\n② 그래서 일대일대응이야.\n③ y=−2x+6에서 x=(6−y)/2라서 f⁻¹(x)=(6−x)/2야.\n따라서 일대일대응이고 역함수가 있어.\n※ 상수함수·항등함수가 아니라는 것도 같이 확인해.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 개수 종합',
        stem: 'X={1, 2, 3}에서 Y={a, b, c, d}로의 일대일함수의 개수는?',
        options: ['12', '24', '64', '81', '6'],
        correctIndex: 1,
        left: '묻는 것: 일대일함수의 개수\n볼 것: 1, 2, 3이 차례로 고르는 서로 다른 값',
        right:
            '① 1은 4가지를 고를 수 있어.\n② 2는 남은 3가지, 3은 남은 2가지야.\n③ 4·3·2=24야.\n따라서 일대일함수는 24개야.\n※ 64는 모든 함수(4³), 81은 3⁴이야. 일대일은 값이 겹치면 안 돼.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 합성과 역함수 표',
        stem:
            'f(1)=2, f(2)=3, f(3)=1이고 g(1)=3, g(2)=2, g(3)=1일 때 (g∘f)(2)+f⁻¹(2)의 값은?',
        options: ['2', '4', '3', '5', '6'],
        correctIndex: 0,
        left: '묻는 것: (g∘f)(2)+f⁻¹(2)\n볼 것: 합성은 안쪽부터, 역함수는 거꾸로 읽기',
        right:
            '① (g∘f)(2)=g(f(2))=g(3)=1이야.\n② f⁻¹(2)는 f(□)=2인 □라서 f(1)=2에서 1이야.\n③ 1+1=2야.\n따라서 합은 2야.\n※ (f∘g)(2)=f(2)=3처럼 순서를 바꾸면 4가 나와.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 합성의 역함수',
        stem: 'f(x)=3x−2, g(x)=x+4일 때 (g∘f)의 역함수 (g∘f)⁻¹(x)는?',
        options: ['(x+2)/3', '(x−10)/3', '(x−4)/3', '(x−2)/3', '3x+2'],
        correctIndex: 3,
        left: '묻는 것: (g∘f)⁻¹(x)\n볼 것: 먼저 g∘f를 구하기',
        right:
            '① (g∘f)(x)=g(3x−2)=3x+2야.\n② y=3x+2에서 x=(y−2)/3이야.\n③ 그래서 (g∘f)⁻¹(x)=(x−2)/3이야.\n따라서 (g∘f)⁻¹(x)=(x−2)/3이야.\n※ (x−10)/3은 f⁻¹∘g⁻¹ 대신 g⁻¹∘f⁻¹ 순서로 계산한 값이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 조건으로 미지수 구하기',
        stem: 'f(x)=ax+b에서 f(0)=5, f⁻¹(1)=2일 때 a+b의 값은?',
        options: ['2', '3', '7', '−3', '5'],
        correctIndex: 1,
        left: '묻는 것: a+b\n볼 것: f⁻¹(1)=2 ⇔ f(2)=1',
        right:
            '① f(0)=5라서 b=5야.\n② f⁻¹(1)=2이니까 f(2)=1이라서 2a+5=1, a=−2야.\n③ a+b=−2+5=3이야.\n따라서 a+b=3이야.\n※ f⁻¹(1)=2를 f(1)=2로 읽으면 a=−3이 돼서 a+b=2가 나와.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 정의역·치역이 정해진 일대일대응',
        stem:
            'f(x)=ax+1 (a>0)이 정의역 {x | 1≤x≤3}에서 공역 {y | 4≤y≤10}으로의 일대일대응일 때 a의 값은?',
        options: ['3', '2', '1', '4', '5'],
        correctIndex: 0,
        left: '묻는 것: a의 값\n볼 것: 양 끝점이 양 끝값으로 가는지',
        right:
            '① a>0이라 f가 증가해서 f(1)=4, f(3)=10이어야 해.\n② f(1)=a+1=4에서 a=3이야.\n③ 검산: f(3)=3·3+1=10이야.\n따라서 a=3이야.\n※ 끝점 하나만 맞추면 안 돼. 둘 다 맞아야 치역이 공역과 같아.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 그래프와 역함수의 교점',
        stem: 'f(x)=2x−3일 때 y=f(x)와 y=f⁻¹(x)의 그래프가 만나는 점의 x좌표는?',
        options: ['3', '−3', '0', '1', '3/2'],
        correctIndex: 0,
        left: '묻는 것: 교점의 x좌표\n볼 것: 증가함수는 y=x 위에서 만난다',
        right:
            '① f가 증가함수라서 f와 f⁻¹의 교점은 y=x 위에 있어.\n② f(x)=x에서 2x−3=x라서 x=3이야.\n③ 검산: f⁻¹(x)=(x+3)/2이고 x=3이면 3이야.\n따라서 x좌표는 3이야.\n※ 3/2는 f의 x절편이야. 교점 조건과 달라.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 응용: 할인 두 번과 역산',
        stem:
            '쿠폰으로 3000원을 깎는 함수 f(x)=x−3000, 그다음 반값으로 만드는 함수 g(x)=x/2가 있다.\n최종 결제 금액이 4000원이 되려면 처음 가격은?',
        options: ['14000', '7000', '8000', '5000', '11000'],
        correctIndex: 4,
        left: '묻는 것: (g∘f)⁻¹(4000)\n볼 것: 결제 순서의 반대로 되돌리기',
        right:
            '① (g∘f)(x)=(x−3000)/2야.\n② (x−3000)/2=4000에서 x−3000=8000이야.\n③ x=11000이야.\n따라서 처음 가격은 11000원이야.\n※ 14000은 반값을 먼저 한 순서(f∘g)로 푼 값이야.',
        polish: false,
      ),
      TheoryMcPage.encode(
        badge: '유형별 예제 · 옳지 않은 것 고르기',
        stem: '다음 중 옳지 않은 것은? (정의역은 원소가 둘 이상)',
        options: [
          '항등함수는 일대일대응이다',
          '상수함수는 일대일함수가 아니다',
          '일대일대응의 역함수는 일대일대응이다',
          '일대일함수이면 항상 역함수가 있다',
          'f∘g가 정의되려면 g의 치역이 f의 정의역에 들어가야 한다',
        ],
        correctIndex: 3,
        left: '묻는 것: 옳지 않은 것\n볼 것: 보기를 하나씩 참·거짓 판정',
        right:
            '① 항등함수와 일대일대응의 역함수는 일대일대응이라서 맞아.\n② 상수함수는 같은 값이 여러 번 나와서 일대일이 아니야. 합성 조건도 맞아.\n③ 일대일함수라도 치역이 공역보다 작으면 되돌릴 x가 없는 y가 있어서 역함수가 없을 수 있어.\n따라서 일대일함수이면 항상 역함수가 있다가 옳지 않아.\n※ 역함수는 일대일함수가 아니라 일대일대응일 때 있어.',
        polish: false,
      ),
    ],
  };

  static const _titles = {
    23: '함수의 정의',
    24: '일대일함수',
    25: '일대일대응',
    26: '상수함수',
    27: '항등함수',
    28: '합성함수',
    29: '역함수',
    30: '함수 일반 종합',
    12: '무리식의 뜻',
    13: '무리식 정의역',
    14: 'y=√x 기본 그래프',
    15: '상수 a · y=a√x',
    16: '좌우 이동 p · 시작점',
    17: '상하 이동 q',
    18: '표준형 y=a√(x−p)+q',
    19: '시작점·정의역',
    20: '식 → 그래프 (무리)',
    21: '그래프 → 식 (무리)',
    22: '무리함수 종합',
    31: '지수의 뜻',
    32: '지수법칙',
    33: '거듭제곱근·유리수 지수',
    34: '지수함수 정의',
    35: '지수함수 그래프',
    36: '지수방정식',
    37: '로그의 뜻',
    38: '로그의 성질',
    39: '밑 변환·상용로그',
    40: '로그함수 정의',
    41: '로그함수 그래프·역함수',
    42: '지수·로그 종합',
    43: '로그방정식',
    44: '지수·로그 부등식',
    45: '그래프 이동·교점',
    46: '지수로그 실전 종합',
  };

  // ═══════════════════════════════════════════════════════════
  // 함수의 일반 23~30
  // ═══════════════════════════════════════════════════════════

  /// 2026-11-10 Word 개정본을 기준으로 다시 배열한 함수의 정의 본문.
  /// 기존 그림 자산은 유지하되 개념 1→4, 개념이해 13문항 순서를 Word와 맞춘다.
  static final gen23Word = <String>[
    talk(
      '【개념 1. 함수는 무엇일까?】\n'
          'f:X→Y\n'
          'X의 모든 원소가\n'
          'Y의 원소를 정확히 하나씩 골라',
      '두 집합 X, Y를 놓고 생각해 보자. X의 원소는 고르는 쪽이고, Y의 원소는 선택받는 쪽이야. '
          'X의 모든 원소가 Y의 원소를 정확히 하나씩 고르면 X에서 Y로의 함수라고 하고 f:X→Y라고 써.\n\n'
          '여러 x가 같은 y를 골라도 괜찮아. Y에 한 번도 선택받지 못한 원소가 있어도 괜찮아. '
          '함수가 아닌 경우는 X의 원소가 아무것도 고르지 않거나 둘 이상을 고를 때야.',
    ),
    '__DIAGRAM:hfn_model_basic__',
    talk(
      '【함수모형 읽기】\n'
          '왼쪽 X: 고르는 쪽\n'
          '오른쪽 Y: 선택받는 쪽\n'
          '화살표: 골랐다는 뜻',
      '왼쪽 점마다 나가는 화살표의 개수를 세면 돼. 점마다 하나씩 나가면 함수야. '
          '세 점이 같은 한 점을 골라도 함수이고, 오른쪽에 선택받지 못한 점이 남아도 함수야. '
          '화살표가 없는 x가 있거나 한 x에서 화살표가 둘 나가면 함수가 아니야.',
    ),
    '__DIAGRAM:hfn_model_grid__',
    '__DIAGRAM:hfn_model_rows__',
    q(
      stem: '함수 f:X→Y의 뜻으로 가장 알맞은 것을 고르시오.',
      options: [
        'Y의 모든 원소가 X의 원소를 하나씩 고르는 대응',
        'X의 원소가 서로 다른 Y의 원소를 고르는 대응',
        'X의 모든 원소가 Y의 원소를 하나씩 고르는 대응',
        'X와 Y의 원소 개수가 같은 대응',
        'X의 원소 중 일부만 Y의 원소를 하나씩 고르는 대응',
      ],
      correctIndex: 2,
      left: 'X의 모든 원소가 하나씩',
      right:
          '고르는 쪽은 X야. X의 모든 원소가 Y 안에서 정확히 하나를 고르면 함수야. 서로 다른 x가 같은 y를 골라도 괜찮아.',
    ),
    ox(
      stem: 'Y의 원소 중 한 번도 선택받지 못한 것이 있으면 f:X→Y는 함수가 아니다.',
      answer: false,
      left: '선택받지 못한 y는 있어도 돼',
      right: '함수의 조건은 X의 각 원소가 하나씩 고르는 것이야. Y에 남는 원소가 있어도 함수야.',
    ),
    q(
      stem: 'X={1, 2, 3}에서 Y={a, b}로의 대응 중 함수인 것을 고르시오.',
      options: [
        '1→a, 1→b, 2→a, 3→b',
        '1→a, 3→b',
        '1→a, 2→c, 3→b',
        '1→b, 2→a, 3→a, 3→b',
        '1→a, 2→b, 3→b',
      ],
      correctIndex: 4,
      left: '1, 2, 3이 Y 안에서 하나씩',
      right: '1, 2, 3이 모두 Y 안의 원소를 하나씩 골라야 해. 1→a, 2→b, 3→b만 이 조건을 만족해.',
    ),
    talk(
      '【개념 2. 정의역·공역·치역】\n'
          '정의역 = X\n'
          '공역 = Y\n'
          '치역 = 실제 함숫값 전체',
      '고르는 쪽 X가 정의역이고, 선택받을 수 있도록 미리 정한 Y가 공역이야. '
          'Y 가운데 실제로 선택받은 원소만 모은 집합이 치역이야.\n\n'
          'X={1,2,3}, Y={a,b,c,d}에서 f(1)=a, f(2)=a, f(3)=c라면 치역은 {a,c}야. '
          '집합에서는 같은 원소를 한 번만 적어. 치역은 언제나 공역의 부분집합이야.',
    ),
    '__DIAGRAM:hfn_model_range__',
    q(
      stem:
          'X={1, 2, 3}, Y={a, b, c, d}에서 f(1)=a, f(2)=a, f(3)=c일 때 옳은 것을 고르시오.',
      options: [
        'b와 d는 공역의 원소이지만 치역의 원소는 아니다',
        '치역은 {a, b, c, d}이다',
        '치역은 {a, a, c}이다',
        'f(1)=f(2)이므로 함수가 아니다',
        '치역의 원소 수는 정의역의 원소 수와 항상 같다',
      ],
      correctIndex: 0,
      left: '실제로 나온 값은 a와 c',
      right: '공역은 Y 전체지만 실제로 선택받은 값은 a와 c뿐이야. 그래서 b와 d는 공역에는 있고 치역에는 없어.',
    ),
    ox(
      stem: '함수 f:X→Y에서 치역은 공역의 부분집합이다.',
      answer: true,
      left: '치역 ⊂ 공역 또는 치역 = 공역',
      right: '함숫값은 모두 Y 안에서 나오므로 치역은 공역 안에 있어.',
    ),
    q(
      stem: '정의역이 {−2, −1, 1, 2}인 함수 f(x)=x²−1의 치역을 고르시오.',
      options: [
        '{3, 0, 0, 3}',
        '{−2, −1, 1, 2}',
        '{−1, 0, 3}',
        '{0, 3}',
        '{0, 3, 4}',
      ],
      correctIndex: 3,
      left: '함숫값을 모두 구한 뒤 같은 값은 한 번만',
      right:
          'f(−2)=3, f(−1)=0, f(1)=0, f(2)=3이야. 같은 값은 한 번만 적으므로 치역은 {0, 3}이야.',
    ),
    talk(
      '【개념 3. 그래프로 함수 알아보기】\n'
          '세로선 x=k를 옮겨 봐\n'
          '정의역의 각 x에서 한 번 만나야 해',
      '세로선을 왼쪽에서 오른쪽으로 옮기면서 그래프와 만나는 점의 개수를 세어 봐. '
          '정의역에 속한 x마다 한 번 만나면 함수야. 두 번 이상 만나면 한 x가 y를 둘 이상 고른 것이고, '
          '정의역에 속하는데 만나지 않으면 그 x의 y값이 없는 거야.\n\n'
          '정의역을 따로 정하지 않았다면 그래프가 있는 x 전체를 정의역으로 봐. 그래서 y=1/x는 x=0에서 끊겨 있어도 함수야.',
    ),
    '__DIAGRAM:hfn_vertical_test__',
    talk(
      '【원과 함수】\n'
          'x²+y²=25\n'
          'x=3이면 y=4 또는 y=−4',
      '원 x²+y²=25에 x=3을 넣으면 y=4 또는 y=−4가 나와. 한 x에 y가 둘이라서 원 전체는 함수가 아니야. '
          '위쪽 반원만 남기면 각 x의 y가 하나라서 함수가 돼. 포물선도 이름이 아니라 열린 방향을 봐야 해.',
    ),
    '__DIAGRAM:hfn_circle__',
    talk(
      '【함수인 그래프】\n'
          'y=x, y=x², y=x³\n'
          'y=|x|, y=2, y=1/x',
      '직선인지, 휘었는지, 꺾였는지는 함수의 기준이 아니야. '
          'y=x, y=x², y=x³, y=|x|, y=2는 세로선이 한 번씩만 만나서 함수야. '
          'y=1/x도 x=0이 정의역에서 빠질 뿐, 정의역의 각 x에서는 y가 하나라서 함수야.',
    ),
    '__DIAGRAM:hfn_function_graphs__',
    talk(
      '【함수가 아닌 그래프】\n'
          '원, x=y², x²−y²=1, x=1',
      '원과 x=y², x²−y²=1은 어떤 세로선이 위와 아래에서 그래프를 두 번 만나. '
          'x=1은 세로선 그 자체라서 같은 x에 y가 여러 개야. 그래서 네 그래프는 y를 x의 함수로 나타내지 못해.',
    ),
    '__DIAGRAM:hfn_nonfunction_graphs__',
    q(
      stem:
          '원 x²+y²=25가 y를 x의 함수로 나타내지 못하는 이유로 알맞은 것을 고르시오. (식을 만족하는 실수 y가 있는 x 전체를 정의역으로 한다.)',
      options: [
        '그래프가 곡선이기 때문이다',
        'x=3일 때 y가 4와 −4 두 값이 되기 때문이다',
        'x=6일 때 y의 값이 없기 때문이다',
        'y의 값이 음수가 되는 경우가 있기 때문이다',
        '정의역이 −5 이상 5 이하로 제한되기 때문이다',
      ],
      correctIndex: 1,
      left: 'x=3에서 y가 둘',
      right: 'x=3을 넣으면 y=4와 y=−4가 모두 나와. 한 x의 y가 둘이므로 함수가 아니야.',
    ),
    ox(
      stem: '정의역을 따로 정하지 않았을 때 y=1/x의 그래프는 x=0에서 끊어져 있으므로 함수의 그래프가 아니다.',
      answer: false,
      left: '정의역은 x≠0인 실수 전체',
      right: 'x=0은 정의역 밖이야. 나머지 x에서는 y가 하나씩 정해지므로 함수야.',
    ),
    q(
      stem: '〈보기〉에서 y를 x의 함수로 나타낼 수 있는 식만을 있는 대로 고르시오.',
      options: ['ㄱ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ', 'ㄷ', 'ㄱ, ㄷ'],
      correctIndex: 4,
      left: 'ㄱ. y=−2x+3  ㄴ. x²−y²=4  ㄷ. y=|x|−2',
      right:
          'ㄱ과 ㄷ은 x를 정하면 y가 하나야. ㄴ은 예를 들어 x=3일 때 y=√5 또는 y=−√5가 나와. 따라서 ㄱ, ㄷ이야.',
    ),
    talk(
      '【개념 4. 식으로 주어진 함수】\n'
          '정의역이 없으면 식이 값을 가지는 실수 전체\n'
          '분모는 0이 될 수 없어',
      '정의역을 따로 말하지 않으면 식이 값을 가지는 실수 전체를 정의역으로 해. '
          'f(x)=1/(x−3)은 분모가 0이 되는 x=3을 빼야 해.\n\n'
          '함숫값을 구할 때 음수는 괄호로 감싸 대입해. f(x)=x²−4x라면 f(−1)=(−1)²−4·(−1)=5야. '
          'x와 y가 섞인 식은 x를 하나 정했을 때 y가 몇 개 나오는지 확인하면 돼.',
    ),
    talk(
      '【구간식과 함수】\n'
          '모든 x가 정확히 한 식에 들어가야 해\n'
          '경계가 두 식에 모두 들어가면 값이 같아야 해',
      '구간식은 그래프가 끊겼는지가 아니라 모든 x에 y값이 정확히 하나인지가 기준이야. '
          'x<a와 x≥a처럼 경계를 한 식만 맡으면 a와 관계없이 함수야. '
          'x<a와 x>a처럼 경계가 어느 식에도 없으면 x=a에서 값이 없어서 함수가 아니야.\n\n'
          'x≤a와 x≥a처럼 경계가 두 식에 모두 들어가면 두 식의 값이 같아야 해. '
          '다르면 x=a에서 y값이 둘이 돼.',
    ),
    q(
      stem:
          '다음 중 y를 x의 함수로 나타낼 수 있는 식을 고르시오. (식을 만족하는 실수 y가 있는 x 전체를 정의역으로 한다.)',
      options: ['xy=−4', 'x²+y²=9', 'y²=4x', '|y|=x', 'x²y²=16'],
      correctIndex: 0,
      left: 'x를 정했을 때 y가 하나인지',
      right:
          'xy=−4는 y=−4/x로 나타낼 수 있어서 x≠0인 각 x에 y가 하나야. 나머지는 어떤 x에서 y가 두 개 나와.',
    ),
    ox(
      stem: '정의역을 따로 정하지 않은 f(x)=1/(x−3)의 정의역은 x=3을 뺀 실수 전체이다.',
      answer: true,
      left: 'x−3≠0',
      right: '분모가 0이 되는 x=3만 빼면 함수값이 정해져.',
    ),
    q(
      stem:
          '정의역과 공역이 모두 실수 전체일 때, y=2x−1 (x<a), y=−x+8 (x≥a)에 대한 설명으로 옳은 것을 고르시오.',
      options: [
        'a=3일 때에만 함수이다',
        'a=3일 때에는 함수가 아니다',
        'a의 값에 관계없이 항상 함수이다',
        'a의 값에 관계없이 함수가 아니다',
        'a≥3이면 함수이고 a<3이면 함수가 아니다',
      ],
      correctIndex: 2,
      left: '경계 x=a는 둘째 식만 사용',
      right: 'x<a와 x≥a는 겹치지 않고 빈틈도 없어. a가 무엇이든 각 x는 식 하나만 사용하므로 함수야.',
    ),
    q(
      stem: '정의역과 공역이 모두 실수 전체일 때, 다음 중 함수인 것을 고르시오.',
      options: [
        'y=2x (x<2), y=x+3 (x>2)',
        'y=2x (x<2), y=x+3 (x≥2)',
        'y=2x (x≤2), y=x+3 (x≥2)',
        'y=2x (x≤3), y=x+3 (x≥2)',
        'y=2x (x<1), y=x+3 (x>2)',
      ],
      correctIndex: 1,
      left: '모든 실수 x에 식이 정확히 하나',
      right: 'x<2와 x≥2는 모든 실수를 겹침 없이 나눠. 다른 보기는 경계가 비거나 두 식이 겹치는 구간이 있어.',
    ),
  ];

  static final gen24Word = <String>[
    talk(
      '【1. 일대일함수의 뜻】\n'
          'x₁≠x₂이면 f(x₁)≠f(x₂)\n\n'
          '같은 말\n'
          'f(x₁)=f(x₂)이면 x₁=x₂',
      '함수는 정의역의 각 x가 공역에서 값을 하나씩 고르는 관계야. '
          '일대일함수는 여기에 조건이 하나 더 붙어. 서로 다른 x끼리는 같은 값을 고르면 안 돼.\n\n'
          '식으로는 x₁≠x₂이면 f(x₁)≠f(x₂)라고 써. 대우로 바꾸면 '
          'f(x₁)=f(x₂)이면 x₁=x₂라는 뜻이야. 식으로 판정할 때는 이 대우가 편해.\n\n'
          'f(x)=2x+1에서 f(x₁)=f(x₂)라 두면 2x₁+1=2x₂+1이고, 결국 x₁=x₂야. '
          '그래서 일대일함수야. 반면 f(x)=x²은 f(2)=f(−2)=4라서 일대일함수가 아니야.\n\n'
          '공역에 선택받지 못한 원소가 남아도 괜찮아. 중요한 건 한 y를 서로 다른 두 x가 함께 고르지 않는다는 점이야.',
    ),
    '__DIAGRAM:hfn_link_table__',
    TheoryMcPage.encode(
      badge: '개념이해 1-1',
      stem: '함수 f:X→Y가 일대일함수일 조건으로 알맞은 것은?',
      options: [
        'X의 모든 원소에 Y의 같은 원소가 대응한다.',
        'X의 서로 다른 원소에 Y의 서로 다른 원소가 대응한다.',
        'Y의 모든 원소가 선택받는다.',
        'X와 Y의 원소의 개수가 같다.',
        'X의 원소 하나가 Y의 원소를 하나만 고른다.',
      ],
      correctIndex: 1,
      left: '일대일함수의 조건을 확인해.',
      right:
          '일대일함수는 서로 다른 x가 서로 다른 함숫값을 가지는 함수야. X의 원소마다 값을 하나 고르는 것만으로는 함수의 조건만 만족해. 공역의 모든 원소가 선택받을 필요도 없어.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 1-2',
      stem: '일대일함수이면 공역 Y의 모든 원소가 선택받는다.',
      options: ['O', 'X'],
      correctIndex: 1,
      left: '공역에 남는 원소가 있어도 되는지 생각해.',
      right:
          '공역에 선택받지 못한 원소가 남아도 일대일함수일 수 있어. 한 y에 화살표가 두 개 이상 도착하지 않으면 돼. 공역 전체가 정확히 한 번씩 선택받는 조건은 다음 단원의 일대일대응에서 배워.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 1-3',
      stem: 'X={1,2,3}에서 Y={a,b,c,d}로의 대응 중 일대일함수인 것은?',
      options: [
        '1→a, 2→a, 3→c',
        '1→c, 2→b, 2→d, 3→a',
        '1→d, 3→b',
        '1→b, 2→d, 3→a',
        '1→b, 2→c, 3→c',
      ],
      correctIndex: 3,
      left: '먼저 함수인지, 다음으로 함숫값이 겹치는지 확인해.',
      right:
          '1, 2, 3이 각각 값을 하나씩 골라야 하고, 고른 값도 서로 달라야 해. 1→b, 2→d, 3→a만 두 조건을 모두 만족해. 공역의 c가 남아도 일대일함수에는 문제가 없어.',
      polish: false,
    ),
    talk(
      '【2. 그래프와 식으로 판정】\n'
          '가로선과 많아야 한 번 만남\n'
          '기울기가 0이 아닌 일차함수\n'
          '이차함수는 축의 한쪽으로 정의역 제한',
      '그래프에서는 가로선 y=k를 위아래로 옮겨 봐. 모든 가로선이 그래프와 많아야 한 번 만나면 일대일함수야. '
          '한 가로선이 두 점에서 만나면 서로 다른 두 x의 함숫값이 같다는 뜻이야.\n\n'
          '기울기가 0이 아닌 일차함수 y=ax+b는 계속 증가하거나 계속 감소하므로 일대일함수야. '
          'a=0이면 상수함수라서 일대일이 아니야.\n\n'
          '이차함수는 실수 전체에서 축의 양쪽이 함께 있어서 같은 함숫값이 두 번 나와. '
          '하지만 정의역을 축의 한쪽으로 제한하면 일대일함수가 될 수 있어. 축이 정의역의 끝에 걸치는 건 괜찮지만, 축이 정의역 안쪽에 들어오면 안 돼.',
    ),
    '__DIAGRAM:hfn_link_square__',
    TheoryMcPage.encode(
      badge: '개념이해 2-1',
      stem: '정의역이 실수 전체일 때, 다음 중 일대일함수인 것은?',
      options: ['y=−2x+5', 'y=x²+1', 'y=|x|+2', 'y=3', 'y=|x−4|'],
      correctIndex: 0,
      left: '가로선과 두 번 만나는지 확인해.',
      right:
          'y=−2x+5는 기울기가 −2라서 계속 감소해. 나머지는 같은 함숫값이 두 번 나오거나 모든 x에서 값이 같은 함수야. 따라서 y=−2x+5만 일대일함수야.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 2-2',
      stem: 'x가 커질 때 y가 계속 커지기만 하는 함수는 일대일함수이다.',
      options: ['O', 'X'],
      correctIndex: 0,
      left: '서로 다른 x에서 같은 y가 나올 수 있는지 생각해.',
      right:
          'x가 커질 때 y가 계속 커지면 x₁<x₂일 때 f(x₁)<f(x₂)야. 서로 다른 두 x의 함숫값이 같아질 수 없으므로 일대일함수야. 계속 감소하는 함수도 같은 이유로 일대일이야.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 2-3',
      stem: '함수 f(x)=x²−4x의 정의역이 다음과 같을 때 일대일함수인 것은?',
      options: ['x≥1', 'x≤3', '0≤x≤4', '1≤x≤3', 'x≥3'],
      correctIndex: 4,
      left: '축 x=2가 정의역의 안쪽에 들어오는지 확인해.',
      right:
          'f(x)=(x−2)²−4라서 축은 x=2야. x≥3은 축의 오른쪽에만 있어서 일대일이야. 다른 정의역은 축의 양쪽 값을 함께 포함하므로 같은 함숫값을 가지는 두 x가 생겨.',
      polish: false,
    ),
    talk(
      '【3. 두 직선으로 이루어진 함수】\n'
          '기울기의 부호가 같고 0이 아님\n'
          '경계에서 두 조각의 치역이 겹치지 않음',
      '구간마다 직선식이 다르면 두 조건을 확인해. 먼저 두 기울기의 부호가 같고 0이 아니어야 해. '
          '하나는 증가하고 다른 하나는 감소하면 정의역이 양쪽으로 끝없이 이어질 때 치역이 겹쳐.\n\n'
          '다음으로 경계값을 비교해. 두 조각이 모두 증가하면 왼쪽 경계값이 오른쪽 경계값보다 크지 않아야 해. '
          '둘 다 감소하면 부등호 방향을 바꿔 왼쪽 경계값이 오른쪽 경계값보다 작지 않아야 해.\n\n'
          '경계를 한쪽 조각만 포함하면 두 경계값이 같아도 괜찮아. 양쪽 조각이 모두 경계를 포함한다면 먼저 같은 x에서 값이 하나로 정해지는지부터 확인해야 해.',
    ),
    '__DIAGRAM:hfn_link_linear__',
    TheoryMcPage.encode(
      badge: '개념이해 3-1',
      stem: 'y=2x+1 (x≤1), y=−x+6 (x>1)이 일대일함수가 아닌 이유로 알맞은 것은?',
      options: [
        '경계 x=1에서 두 조각의 식의 값이 서로 다르기 때문이다.',
        '그래프가 직선이 아니기 때문이다.',
        '두 직선의 기울기의 부호가 달라 치역이 겹치기 때문이다.',
        '치역이 공역과 다르기 때문이다.',
        '정의역이 x=1에서 두 구간으로 나뉘어 있기 때문이다.',
      ],
      correctIndex: 2,
      left: '두 직선의 움직이는 방향부터 확인해.',
      right:
          '기울기가 2와 −1로 부호가 달라. 한 조각은 증가하고 다른 조각은 감소하므로 같은 y값을 가지는 서로 다른 x가 생겨. 구간식이 이어지지 않는다는 사실만으로 일대일이 아닌 건 아니야.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 3-2',
      stem: '다음 중 일대일함수인 것은?',
      options: [
        'y=x+1 (x≤2), y=2x (x>2)',
        'y=x+1 (x≤2), y=2x−3 (x>2)',
        'y=x+1 (x≤2), y=−x+6 (x>2)',
        'y=3x (x≤0), y=−2x (x>0)',
        'y=−x (x≤1), y=−2x+3 (x>1)',
      ],
      correctIndex: 0,
      left: '기울기 부호와 경계값을 차례로 확인해.',
      right:
          '첫 번째 함수는 기울기가 1, 2로 모두 양수이고, x=2에서 왼쪽 끝값 3보다 오른쪽 시작값 4가 커서 치역이 겹치지 않아. 나머지는 기울기 부호가 다르거나 경계에서 두 치역이 겹쳐.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 3-3',
      stem: 'y=x+4 (x<2), y=3x (x≥2)에 대한 설명으로 옳은 것은?',
      options: [
        '경계값이 같으므로 두 조각의 치역이 겹쳐 일대일함수가 아니다.',
        'x=2에서 y가 두 개이므로 함수가 아니다.',
        '두 기울기가 서로 다르므로 일대일함수가 아니다.',
        '왼쪽 식이 x=2를 포함하지 않아 일대일함수이다.',
        '경계값이 같으면 포함 여부나 기울기에 관계없이 항상 일대일함수이다.',
      ],
      correctIndex: 3,
      left: '경계 x=2를 어느 조각이 포함하는지 확인해.',
      right:
          '두 기울기는 모두 양수이고 경계값은 6으로 같아. 왼쪽은 x=2를 포함하지 않아 y<6이고 오른쪽은 x=2를 포함해 y≥6이야. 같은 y가 두 번 나오지 않으므로 일대일함수야.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 3-4',
      stem: '정의역이 실수 전체인 두 직선의 구간식에서 두 기울기의 부호가 같으면 항상 일대일함수이다.',
      options: ['O', 'X'],
      correctIndex: 1,
      left: '기울기 외에 확인할 조건을 떠올려.',
      right:
          '기울기의 부호가 같아도 경계값이 어긋나면 두 조각의 치역이 겹쳐. 기울기 부호와 경계값을 모두 확인해야 하므로 이 문장은 틀렸어.',
      polish: false,
    ),
    talk(
      '【4. 일대일함수의 개수】\n'
          'n(X)=m≤n(Y)=n\n'
          'n(n−1)…(n−m+1)\n\n'
          'n(X)>n(Y)이면 0개',
      '정의역의 원소가 차례로 공역의 서로 다른 원소를 고른다고 생각하면 돼. '
          'X의 원소가 3개이고 Y의 원소가 5개라면 첫 원소는 5가지, 둘째는 4가지, 셋째는 3가지라서 5×4×3=60개야.\n\n'
          'X의 원소가 Y보다 많으면 서로 다른 값을 모두 고를 수 없으므로 일대일함수는 0개야.\n\n'
          'f(1)=1처럼 값이 고정되면 그 값을 먼저 제외하고 나머지만 세. '
          'f(1)<f(2)<f(3)처럼 순서가 정해지면 서로 다른 세 값을 고른 뒤 작은 순서로 놓는 방법은 하나뿐이야.',
    ),
    TheoryMcPage.encode(
      badge: '개념이해 4-1',
      stem: 'X={1,2,3}에서 Y={a,b}로의 일대일함수에 대한 설명으로 옳은 것은?',
      options: [
        '일대일함수가 6개 존재한다.',
        '일대일함수가 존재하지 않는다.',
        '일대일함수가 8개 존재한다.',
        '일대일함수가 2개 존재한다.',
        '일대일함수가 3개 존재한다.',
      ],
      correctIndex: 1,
      left: '서로 다른 값을 세 개 고를 수 있는지 확인해.',
      right:
          'X의 원소는 3개인데 Y의 원소는 2개뿐이야. 세 원소가 서로 다른 함숫값을 가질 수 없으므로 일대일함수는 존재하지 않아.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 4-2',
      stem: 'X={1,2}에서 Y={a,b,c}로의 일대일함수는 모두 6개이다.',
      options: ['O', 'X'],
      correctIndex: 0,
      left: '첫째 원소와 둘째 원소의 선택 수를 곱해.',
      right: '1은 세 값 중 하나를 고르고, 2는 남은 두 값 중 하나를 골라. 3×2=6개이므로 맞는 문장이야.',
      polish: false,
    ),
    TheoryMcPage.encode(
      badge: '개념이해 4-3',
      stem: 'X={1,2,3}에서 Y={1,2,3,4}로의 일대일함수 중 f(1)=1인 것의 개수는?',
      options: ['3', '9', '12', '24', '6'],
      correctIndex: 4,
      left: 'f(1)=1을 먼저 고정하고 나머지만 세.',
      right:
          'f(1)=1로 정해졌어. f(2)는 남은 세 값 중 하나, f(3)은 다시 남은 두 값 중 하나를 골라. 따라서 3×2=6개야.',
      polish: false,
    ),
  ];

  static final gen24 = <String>[
    talk(
      '【1. 같은 함숫값】\n'
          'y=x²\n'
          'x=2이면 y=4\n'
          'x=−2여도 y=4\n\n'
          '한 줄\n'
          'x가 다르면 함숫값도 다른가',
      'y=x²에 x=2를 넣으면 y=4야. x=−2를 넣어도 y=4야. '
          'x는 서로 다른데 함숫값은 같아.\n\n'
          '그래도 이 식은 함수야. x 하나를 정하면 y는 하나만 나오거든. '
          '2에서는 4만 나오고, −2에서도 4만 나와.\n\n'
          '다만 서로 다른 x가 같은 함숫값을 가지니까, 이 함수는 일대일함수가 아니야. '
          '일대일함수는 x가 다르면 함숫값도 달라야 하는 함수야.\n\n'
          '한 줄: x가 다르면 함숫값도 다른가.\n\n'
          '다음 장에 −2와 2가 둘 다 4를 고르는 모형이 있어.',
    ),
    '__DIAGRAM:hfn_link_square__',
    talk(
      '【2. 일대일함수】\n'
          'x₁ ≠ x₂이면\n'
          'f(x₁) ≠ f(x₂)\n\n'
          '같은 말\n'
          'f(x₁)=f(x₂)이면\n'
          'x₁ = x₂\n\n'
          'f(x)=2x+1은 돼\n'
          'f(x)=3은 함수이지만\n'
          '일대일은 아니야',
      '정의역의 서로 다른 두 수 x₁, x₂를 골라 봐. '
          '그 함숫값 f(x₁)과 f(x₂)도 서로 다르면, 그 함수를 일대일함수라고 해.\n\n'
          '같은 말을 거꾸로 쓰면 이렇게 돼. 함숫값이 같으면, 넣었던 x도 같아야 해. '
          'f(x₁)=f(x₂)인데 x₁과 x₂가 다르면 일대일함수가 아니야.\n\n'
          'f(x)=2x+1을 볼게. f(1)=3, f(2)=5, f(3)=7이야. '
          'x가 커지면 함숫값도 같이 커져서, 서로 다른 x의 함숫값이 겹치지 않아. '
          '일대일함수야.\n\n'
          'f(x)=3은 x를 정하면 y가 3 하나로 정해지니까 함수야. '
          '다만 f(1)=f(2)=3이라서, 서로 다른 x의 함숫값이 같아. 일대일함수는 아니야.\n\n'
          '공역의 원소를 빠짐없이 채우는 일대일대응은 다음 단원에서 봐.\n\n'
          '다음 장에 1이 3을 고르고, 2가 5를 고르고, 3이 7을 고르는 모형이 있어. '
          '1, 2, 3이 모두 3만 고르는 모형도 있어.',
    ),
    '__DIAGRAM:hfn_link_linear__',
    TheoryMcPage.encode(
      badge: '개념이해',
      stem: '일대일함수의 뜻으로 옳은 것은?',
      options: [
        '함수이면 일대일함수이다',
        '서로 다른 x의 함숫값은 서로 다르다',
        '치역과 공역이 같아야 한다',
        '그래프가 직선이어야 한다',
        '공역의 원소가 모두 선택되어야 한다',
      ],
      correctIndex: 1,
      left: 'x가 다르면 함숫값도 달라',
      right:
          '일대일함수는 서로 다른 x의 함숫값이 서로 다른 함수야. '
          '함수라고 해서 모두 일대일인 건 아니고, 치역과 공역이 같아야 하거나 '
          '그래프가 직선이어야 하는 것도 일대일의 뜻은 아니야.',
      polish: false,
    ),
    talk(
      '【3. 표와 화살표】\n'
          '1→4, 2→5, 3→4\n'
          '함수, 일대일 아님\n\n'
          '1→4, 2→5, 3→7\n'
          '함수이고 일대일',
      '표를 먼저 봐. x가 1, 2, 3이고 y가 4, 5, 4이면, 각 x의 값은 하나야. '
          '그래서 함수야. 다만 1과 3이 같은 4를 고르니까 일대일은 아니야.\n\n'
          'y가 4, 5, 7이면 함숫값도 서로 달라. 함수이고 일대일함수야.\n\n'
          '화살표도 같아. x에서 나가는 화살표가 하나인지만 보면 함수인지가 갈려. '
          '1→4, 2→5, 3→4처럼 4로 가는 화살표가 둘이면, 함수이지만 일대일은 아니야. '
          '1→4, 2→5, 3→7이면 일대일함수야.\n\n'
          'X의 1과 3이 둘 다 4를 고르면, Y의 4는 두 번 선택받아. '
          '각 x는 하나씩 골랐으니까 함수야. 4가 두 원소에게 선택받았으니까 일대일은 아니야. '
          '일대일은 Y의 원소가 많아야 한 번 선택받는 함수야.\n\n'
          '같은 y가 보이면 함수가 아니라고 생각하기 쉬워. 그 생각은 함수와 일대일을 섞는 거야. '
          '같은 y는 일대일을 깨뜨려. 함수인지는 x마다 화살표가 하나인가로 봐.\n\n'
          '다음 장에 그 화살표를 타원 모형으로 다시 그렸어.',
    ),
    '__DIAGRAM:hfn_link_table__',
    TheoryMcPage.encode(
      badge: '개념이해',
      stem:
          '화살표가 1→4, 2→5, 3→4이고, 각 x에서 화살표는 하나야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '함수가 아니다. 4가 두 번 나왔다',
        '일대일함수이다. 화살표가 x마다 하나다',
        '함수가 아니다. 치역의 원소가 둘이다',
        '함수가 아니다. 3의 값이 4뿐이다',
        '함수이지만 일대일은 아니다',
      ],
      correctIndex: 4,
      left: '4를 두 x가 골랐어',
      right:
          '화살표는 x마다 하나야. 그래서 함수야. '
          '다만 1과 3이 모두 4를 고르니까 일대일은 아니야. '
          '같은 4가 두 번 나왔다고 함수가 아닌 건 아니야.',
      polish: false,
    ),
    talk(
      '【4. 가로선·식·정의역】\n'
          '가로선이 두 번이면 일대일 아님\n'
          '기울기 0이 아닌 일차는 일대일\n'
          '정의역을 자르면 판정이 바뀜\n'
          '계속 증가하거나 계속 감소하면 일대일',
      '그래프에서는 가로선을 그어 봐. 가로선이 그래프와 두 번 만나면, '
          '그 y를 함숫값으로 가지는 x가 둘이야. '
          'y=x²과 y=4는 (2,4), (−2,4)에서 만나. '
          '그래서 실수 전체에서 일대일이 아니야. 다만 세로선은 한 번만 만나니까 함수야.\n\n'
          '식이 일차식이고 기울기가 0이 아니면, 가로선과 한 번만 만나. '
          'y=2x+1이 그래. f(1)=3, f(2)=5, f(3)=7이야. '
          'y=3처럼 기울기가 0이면 가로선과 겹쳐. '
          'y=|x|는 |2|=|−2|=2라서, 왼쪽과 오른쪽에서 같은 값이 나와.\n\n'
          '정의역을 자르면 판정이 바뀌어. y=x²의 정의역을 x≥0으로 잡으면 '
          '왼쪽 조각이 빠져 일대일이 돼. −1은 그 정의역에 없어. '
          '반대로 정의역이 {−1,0,1}이면 f(−1)=f(1)=1이라 일대일이 아니야.\n\n'
          '정의역에서 x가 커질 때마다 y도 커지거나, 커질 때마다 y가 줄어들면 일대일이야. '
          'y=x³은 x가 커지면 y도 커져. y=x²은 0의 왼쪽에서 줄고 오른쪽에서 늘어서, '
          '실수 전체에서는 일대일이 아니야. '
          '계속 증가하거나 계속 감소하면 일대일이 되기에 충분해. '
          '기울기 공식을 구하지 않아도, 값이 한 방향으로만 움직이는지 보면 돼.',
    ),
    TheoryMcPage.encode(
      badge: '개념이해',
      stem: '실수 전체에서 f(x)=x²이 일대일함수가 아닌 이유로 옳은 것은?',
      options: [
        'f(1)과 f(−1)이 모두 1이기 때문이다',
        '그래프가 곡선이기 때문이다',
        '함숫값이 항상 0 이상이기 때문이다',
        '정의역이 실수 전체이기 때문이다',
        '공역을 다 채우지 못하기 때문이다',
      ],
      correctIndex: 0,
      left: 'f(1)=f(−1)=1',
      right:
          'f(1)=1, f(−1)=1이야. 1과 −1은 다른 x인데 함숫값이 같아. '
          '그래서 실수 전체에서 일대일함수가 아니야. '
          'y=x³도 곡선이지만 f(−1)=−1, f(1)=1이라 함숫값이 달라. '
          '곡선이라는 이유만으로 일대일이 아닌 건 아니야.',
      polish: false,
    ),
    talk(
      '【5. 확인 뒤 유형 연습】\n'
          'x가 다르면 함숫값도 다른가\n'
          '유형마다 10문항\n'
          '10개 중 9개 이상',
      '확인할 일은 하나야. 정의역에서 x가 다르면 함숫값도 다른가.\n\n'
          '연습은 여섯 유형이야. 일대일의 뜻, 표·화살표, 가로선, 식, '
          '정의역을 자른 경우, 증가·감소. 유형마다 나올 수 있는 문항은 10개야.\n\n'
          '유형은 하나, 여러 개, 또는 여섯 유형 전부를 한 회에 고를 수 있어. '
          '전부를 고르면 60문항이야. 유형마다 10개 중 9개 이상이면 그 유형을 통과해. '
          '여섯 유형이 모두 통과되면 다음 칸으로 가.\n\n'
          '여섯 유형은 숫자 연습으로 같은 풀이를 다른 수에 다시 써. '
          '그 연습은 유형 통과에 들어가지 않아.\n\n'
          '공역을 다 채우는 일대일대응은 다음 단원에서 봐.',
    ),
  ];

  static final gen25 = <String>[
    talk(
      '【1. 6이 남지 않았나】\n'
          '정의역 {1, 2}\n'
          '공역 {4, 5, 6}\n'
          'f(1)=4, f(2)=5\n\n'
          '한 줄\n'
          '일대일이면서 공역이 다 나왔나',
      '정의역의 1과 2를 공역 {4, 5, 6}으로 보내. f(1)=4, f(2)=5야. '
          '1은 4를 고르고, 2는 5를 골라. 4와 5는 선택받고, 6은 선택받지 않아. '
          'x 하나를 정하면 y는 하나만 나오니까 함수야. '
          '1과 2의 함숫값도 서로 달라. 일대일함수야.\n\n'
          '그런데 6은 한 번도 나오지 않아. 치역은 {4, 5}이고, 공역은 {4, 5, 6}이야. '
          '공역에 남은 원소가 있어.\n\n'
          '일대일함수여도, 공역을 다 채우지 못하면 그 대응은 일대일대응이 아니야. '
          '볼 일은 두 가지야. 일대일인가, 그리고 공역의 원소가 모두 함숫값으로 나왔는가.\n\n'
          '한 줄: 일대일이면서, 공역의 원소가 모두 나왔는가.\n\n'
          '다음 장에 1이 4를, 2가 5를 고르고 6은 남은 모형이 있어.',
    ),
    '__DIAGRAM:hfn_link_remain__',
    talk(
      '【2. 일대일대응】\n'
          '일대일함수\n'
          '치역 = 공역\n\n'
          '둘 다 있어야 해\n'
          'f(x)=2x+1은 돼\n'
          '치역만 같으면 부족',
      '일대일함수이면서 치역이 공역과 같으면, 그 함수를 일대일대응이라고 해. '
          'X의 원소가 서로 다른 y를 고르고, Y의 원소가 빠짐없이 한 번씩 선택받는 함수야. '
          '공역의 어떤 원소를 집어 내도, 그 값을 함숫값으로 가지는 x가 정의역에 하나 있어.\n\n'
          '정의역 {1, 2}, 공역 {4, 5}, f(1)=4, f(2)=5를 볼게. '
          '함숫값이 서로 다르고, 치역 {4, 5}가 공역과 같아. 일대일대응이야.\n\n'
          '정의역 {1, 2, 3}, 공역 {4, 5}, f(1)=4, f(2)=5, f(3)=4를 볼게. '
          '치역은 {4, 5}로 공역과 같아. 다만 f(1)=f(3)이라 일대일이 아니야. '
          '치역이 공역과 같아도, 일대일이 아니면 일대일대응이 아니야.\n\n'
          'f(x)=2x+1을 실수 전체에서 실수 전체로 보내. '
          'f(1)=3, f(2)=5, f(3)=7이야. 기울기가 0이 아니라 일대일이야. '
          '어떤 실수를 골라도 그 값이 나오는 x가 있어서, 치역이 실수 전체야. '
          '일대일대응이야.\n\n'
          '이렇게 공역의 값에서 x를 하나만 되돌릴 수 있을 때 역함수를 떠올리게 되고, '
          '역함수는 함수7에서 봐.\n\n'
          '다음 장에 1이 4를, 2가 5를 고르는 대응과, '
          '1과 3이 같은 4를 고르는 모형을 나란히 그렸어.',
    ),
    '__DIAGRAM:hfn_link_bij__',
    TheoryMcPage.encode(
      badge: '개념이해',
      stem: '일대일 대응함수에 대한 올바른 설명을 골라 봐.',
      options: [
        '일대일함수이면 일대일대응이다',
        '이차함수는 일대일 대응이다',
        '일대일함수이고 치역이 공역과 같다',
        '공역의 원소가 모두 정의역에 있어야 한다',
        '그래프가 직선이어야 한다',
      ],
      correctIndex: 2,
      left: '일대일, 그리고 치역 = 공역',
      right:
          '일대일함수이면서 치역이 공역과 같으면 일대일대응이야. '
          '일대일만 있어도, 치역이 공역과 같다는 것만 있어도 부족해. '
          'f(x)=x²을 실수에서 0 이상인 실수로 보내면 치역은 공역과 같지만, '
          'f(1)=f(−1)=1이라 일대일이 아니야. 일대일대응이 아니야. '
          '기울기가 0인 직선도 함수이지만 일대일이 아니야.',
      polish: false,
    ),
    talk(
      '【3. 같은 식, 다른 공역】\n'
          'f(x)=x²\n'
          '공역을 바꾸면 판정이 바뀜\n'
          '정의역을 잘라도 공역을 봐',
      'f(x)=x²을 실수 전체에서 실수 전체로 보내. '
          'f(2)=f(−2)=4라서 일대일이 아니야. '
          '−1은 함숫값으로 나오지 않아서 치역도 공역과 달라. '
          '일대일대응이 아니야.\n\n'
          '공역만 0 이상인 실수로 바꿔. 0 이상의 수는 함숫값으로 나오니까 '
          '치역은 공역과 같아. 그래도 f(2)=f(−2)라서 일대일이 아니야. '
          '공역을 치역에 맞췄다고 일대일대응이 되지는 않아.\n\n'
          '정의역을 x≥0으로 자르고, 공역도 0 이상인 실수로 둬. '
          '−2는 정의역에 없어. 이 범위에서 x가 커지면 x²도 커져서 일대일이야. '
          '치역도 공역과 같아. 이제 일대일대응이야.\n\n'
          '같은 식인데 정의역과 공역을 어떻게 잡았는지에 따라 판정이 바뀌어.\n\n'
          '다음 장에는 1이 4를, 2가 5를, 3이 7을 고르고 6은 남은 모형이 있어.',
    ),
    '__DIAGRAM:hfn_link_codomain__',
    TheoryMcPage.encode(
      badge: '개념이해',
      stem:
          '정의역 {1, 2, 3}, 공역 {4, 5, 6, 7}이고 화살표가 1→4, 2→5, 3→7이야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. 화살표가 x마다 하나다',
        '함수가 아니다. 6이 공역에 남았다',
        '치역이 공역과 같으므로 일대일대응이다',
        '일대일함수이지만 일대일대응은 아니다. 6이 치역에 없다',
        '일대일이 아니다. y가 셋이다',
      ],
      correctIndex: 3,
      left: '6이 한 번도 안 나옴',
      right:
          '화살표는 x마다 하나이고, 4, 5, 7은 서로 달라. 그래서 일대일함수야. '
          '다만 공역의 6은 함숫값으로 나오지 않아. 치역은 {4, 5, 7}이고 '
          '공역은 {4, 5, 6, 7}이야. 일대일대응은 아니야. '
          '공역에 원소가 남았다고 함수가 아닌 건 아니야.',
      polish: false,
    ),
    talk(
      '【4. 식·공역·개수】\n'
          '기울기 0이 아닌 일차는 실수에서 일대일대응\n'
          '공역을 키우면 빠지는 원소가 생겨\n'
          '유한집합은 원소 개수도 봐',
      '실수 전체에서 실수 전체로 보낼 때, 일차식의 기울기가 0이 아니면 일대일대응이야. '
          'y=2x+1이 그래. f(x)=3은 x를 정하면 y가 3 하나로 정해져서 함수이지만, '
          'f(1)=f(2)=3이고 치역은 {3}이라 일대일대응이 아니야. '
          'y=|x|는 |2|=|−2|=2라서 −1은 나오지 않아. '
          'y=x³은 x가 커지면 y도 커지고, f(−2)=−8, f(2)=8처럼 음수와 양수가 모두 나와. '
          '실수 전체에서 일대일대응이야. 기울기 공식을 구하지 않아도, '
          '값이 한 방향으로 움직이고 공역이 다 나왔는지 보면 돼.\n\n'
          '같은 대응이라도 공역을 키우면 판정이 바뀌어. '
          '1→4, 2→5, 3→7은 공역 {4, 5, 7}에서는 일대일대응이야. '
          '공역에 6을 넣어 {4, 5, 6, 7}로 키우면 일대일은 그대로이고, '
          '6이 치역에 없어서 일대일대응은 아니야.\n\n'
          '정의역과 공역이 유한집합이면 원소 개수도 봐. '
          '정의역이 3개이고 공역이 4개이면, 공역의 하나는 반드시 남아. '
          '정의역이 4개이고 공역이 3개이면, 서로 다른 x 중 적어도 둘은 같은 함숫값을 가져. '
          '개수가 같아도 같은 함숫값이 있으면 일대일대응이 아니야. '
          '개수가 같고 일대일이면, 치역이 공역과 같아서 일대일대응이야.',
    ),
    TheoryMcPage.encode(
      badge: '개념이해',
      stem: '실수 전체에서 실수 전체로 가는 f(x)=x²이 일대일대응이 아닌 이유로 옳은 것은?',
      options: [
        '그래프가 곡선이기 때문이다',
        'f(1)과 f(−1)이 모두 1이고, 음의 함숫값은 나오지 않기 때문이다',
        '일대일이므로 일대일대응이기 때문이다',
        '치역이 공역과 같기 때문이다',
        '함수가 아니기 때문이다',
      ],
      correctIndex: 1,
      left: 'f(1)=f(−1), −1은 안 나옴',
      right:
          'f(1)=1, f(−1)=1이야. 서로 다른 x의 함숫값이 같아. '
          '−1은 함숫값으로 나오지 않아서 치역이 실수 전체인 공역과 달라. '
          '그래서 일대일대응이 아니야. '
          'y=x³도 곡선이지만 f(−1)=−1, f(1)=1이고 치역이 실수 전체라 일대일대응이야. '
          '곡선이라는 이유만으로 일대일대응이 아닌 건 아니야.',
      polish: false,
    ),
    talk(
      '【5. 확인 뒤 유형 연습】\n'
          '일대일이면서 공역이 다 나왔나\n'
          '유형마다 10문항\n'
          '10개 중 9개 이상',
      '확인할 일은 두 가지야. 정의역에서 x가 다르면 함숫값도 다른가. '
          '공역의 원소가 빠짐없이 함숫값으로 나왔는가.\n\n'
          '연습은 여섯 유형이야. 일대일대응의 뜻, 표·화살표, 치역과 공역, 식, '
          '공역을 바꾼 경우, 원소 개수. 유형마다 나올 수 있는 문항은 10개야.\n\n'
          '유형은 하나, 여러 개, 또는 여섯 유형 전부를 한 회에 고를 수 있어. '
          '전부를 고르면 60문항이야. 유형마다 10개 중 9개 이상이면 그 유형을 통과해. '
          '여섯 유형이 모두 통과되면 다음 칸으로 가.\n\n'
          '여섯 유형은 숫자 연습으로 같은 풀이를 다른 수에 다시 써. '
          '그 연습은 유형 통과에 들어가지 않아.\n\n'
          '상수함수와 항등함수는 다음 단원에서 봐. 역함수는 함수7에서 봐.',
    ),
  ];

  static final gen26 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '상수함수\n'
          'f(x) = c\n\n'
          'x가 달라도\n'
          '함숫값은 항상 c',
      'X의 원소가 모두 같은 상수 c를 골라. 그래서 Y에서는 c만 선택받고, 치역은 {c}야. '
          '정의역의 원소가 둘 이상이면 c가 여러 번 선택받아서 일대일이 아니야.\n\n'
          '그래프는 가로 직선 y=c야.\n\n'
          '다음 장에 1, 2, 3이 모두 5를 고르는 모형이 있어. '
          '가로 직선 그림은 모형 다음 장에 있어.',
    ),
    '__DIAGRAM:hfn_link_const__',
    q(
      stem: '상수함수의 뜻으로 알맞은 것은?',
      options: [
        '모든 x에서 f(x)=x인 함수를 말한다',
        '서로 다른 x의 함숫값이 항상 다른 함수이다',
        '치역이 언제나 공역과 같은 함수라고 말한다',
        '모든 x에서 함숫값이 같은 상수인 함수이다',
      ],
      correctIndex: 3,
      left: 'f(x)=c\n치역 {c}',
      right:
          '상수함수는 x가 무엇이든 함숫값이 같은 수야. '
          '그래서 정의역의 여러 x가 하나의 값 c를 골라.',
    ),
    ..._ox26().take(2),
    talk(
      '【2. 왜 그런가】\n'
          '정의역의 원소가\n'
          '2개 이상이면\n'
          '일대일이 아님',
      '서로 다른 x의 함숫값이 같은 c니까\n'
          '일대일이 아니야.\n\n'
          'x가 어떤 수든 y값은 c 하나만 선택해.\n'
          '그래서 치역은 공역 전체가 아니라 {c}가 돼.',
    ),
    '__DIAGRAM:hfn_const__',
    _ox26()[2],
    talk(
      '【3. 예제】\n'
          'f(x)=5\n'
          '정의역은 실수 전체\n'
          '치역? 일대일?',
      '치역은 {5}야.\n'
          '1과 2의 함숫값이 모두 5라서 일대일이 아니야.\n\n'
          '그래프는 y=5인 가로 직선이야.\n'
          '가로 직선은 일대일함수의 그래프가 아니야.',
    ),
    q(
      stem: 'f(x)=5이고 정의역이 실수 전체일 때 옳은 것은?',
      options: [
        '치역은 {5}이고 일대일함수는 아니다',
        '치역이 실수 전체이므로 일대일대응이다',
        '치역은 실수 전체이고 일대일함수이다',
        '이 대응은 함수가 아니고 치역이 비어 있다',
      ],
      correctIndex: 0,
      left: '치역 {5}\n일대일 아님',
      right:
          'x값이 어떤 수든 y값은 5를 선택해. 그래서 치역은 {5}야. '
          '1과 2의 함숫값이 모두 5라서 서로 다른 x가 같은 값을 골라. '
          '따라서 일대일이 아니야.',
    ),
    talk(
      '【3-2. 식에서 상수함수 찾기】\nf(x)=ax+b\na=0이면 f(x)=b',
      'x의 계수가 0이면 x값이 바뀌어도 함숫값은 같아. 예를 들어 f(x)=(a−2)x+3에서 a=2이면 f(x)=3인 상수함수가 돼.',
    ),
    ..._ox26().skip(3),
    talk(
      '【4. 점검】\n'
          '· 함숫값이 x와 관계없이 같은가?\n'
          '· 그래프가 x축에 평행한 직선인가?\n'
          '· 치역을 한 원소 {c}로 썼나?',
      '상수함수인지 확인했으면\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final gen27 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '항등함수\n'
          'f(x) = x\n\n'
          'x가 그대로 함숫값',
      'X의 각 원소는 자기 자신을 골라. 1은 1을 고르니까, 고른 원소와 선택받은 원소가 같아.\n\n'
          '그래프는 원점을 지나는 직선 y=x야.\n'
          '일대일대응이고, 역함수는 자기 자신이야.\n\n'
          '다음 장에 1은 1을, 2는 2를, 3은 3을 고르는 모형이 있어.',
    ),
    '__DIAGRAM:hfn_link_id__',
    q(
      stem: '항등함수의 뜻으로 알맞은 것은?',
      options: [
        '모든 x에서 함숫값이 같은 상수인 함수이다',
        '모든 x에서 f(x)=0인 함수를 말한다',
        '모든 x에서 f(x)=x인 함수를 말한다',
        '함숫값이 절댓값인 함수를 항등이라 한다',
      ],
      correctIndex: 2,
      left: 'f(x)=x',
      right:
          '항등함수는 모든 x에서 f(x)=x야. '
          '상수함수, f(x)=0, f(x)=|x|는 항등함수가 아니야.',
    ),
    ..._ox27().take(2),
    talk(
      '【2. 왜 그런가】\n'
          '오직 f(x)=x\n'
          '2x, x+1, −x, |x|는\n'
          '항등이 아님',
      '다른 함수와 합성해도, 항등함수 쪽은 상대를 바꾸지 않아.\n\n'
          '합성이 가능한 정의역에서 항등함수 f를 앞이나 뒤에 합성하면 f∘g=g, g∘f=g가 돼. '
          '자기 자신을 그대로 고르기 때문이야.',
    ),
    '__DIAGRAM:hfn_identity__',
    _ox27()[2],
    talk(
      '【3. 예제】\n'
          'f(x)=x\n'
          'g(x)=2x\n'
          '어느 쪽이 항등?',
      'f만 항등함수야.\n'
          'g는 함숫값이 x의 두 배야.\n\n'
          '그래프가 y=x인지,\n'
          '모든 x에서 f(x)=x인지 확인해 봐.',
    ),
    q(
      stem: 'f(x)=x와 g(x)=2x 중 항등함수는?',
      options: [
        'f와 g 모두 항등함수이다',
        'f만 항등함수이고 g는 아니다',
        'g만 항등함수이고 f는 아니다',
        'f와 g 모두 항등함수가 아니다',
      ],
      correctIndex: 1,
      left: 'f(x)=x만\n항등함수',
      right: 'f(x)=x만 항등함수야. g(x)=2x는 x를 두 배로 만들어.',
    ),
    talk(
      '【3-2. 항등함수와 합성】\nf(x)=x\nf∘g=g, g∘f=g',
      '항등함수에서는 각 x가 자기 자신을 골라. g(x)=3x−2라면 f(g(4))도 g(f(4))도 10이야. 앞이나 뒤에 항등함수를 합성해도 원래 함수는 바뀌지 않아.',
    ),
    ..._ox27().skip(3),
    talk(
      '【4. 점검】\n'
          '· 그래프가 y=x인가?\n'
          '· 모든 x에서 f(x)=x인가?\n'
          '· 상수함수와 구별했나?',
      '다음은 합성함수야.\n'
          '안쪽 함수부터 계산해.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final gen28 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '합성함수\n'
          '(f∘g)(x) = f(g(x))\n\n'
          '안쪽 g 먼저, 바깥 f',
      'x가 g에서 고른 값 g(x)가 이번에는 f에서 고르는 쪽이 돼. '
          '그 값이 f의 정의역에 있어야 f가 Y의 원소를 다시 골라.\n\n'
          '기호는 오른쪽 함수가 안쪽이야.\n'
          '읽는 순서는 안쪽에서 바깥쪽이야.',
    ),
    q(
      stem: '(f∘g)(x)의 뜻으로 알맞은 것은?',
      options: [
        'g(x)를 먼저 구하고 그 값을 f에 넣는다',
        'f(x)를 먼저 구하고 그 값을 g에 넣는다',
        '두 함숫값을 차례로 서로 곱해서 얻는 값이다',
        '두 함숫값을 차례로 서로 더해서 얻는 값이다',
      ],
      correctIndex: 0,
      left: '안쪽 g 먼저',
      right: '(f∘g)(x)는 f(g(x))야. g의 함숫값이 f의 정의역에 들어가야 해.',
    ),
    ..._ox28().take(2),
    talk(
      '【2. 왜 그런가】\n'
          'f∘g와 g∘f는\n'
          '일반적으로 다름\n\n'
          'g의 치역이\n'
          'f의 정의역에 포함',
      '순서를 바꾸면 중간의 함숫값이 달라져서 결과도 달라져.\n\n'
          'g의 함숫값이 f의 정의역에 들어가지 않으면\n'
          '합성함수가 정의되지 않아.',
    ),
    _ox28()[2],
    talk(
      '【3. 예제】\n'
          'f(x)=2x\n'
          'g(x)=x+3\n\n'
          '(f∘g)(x), (g∘f)(x)',
      '(f∘g)(x)=f(x+3)=2(x+3)=2x+6\n'
          '(g∘f)(x)=g(2x)=2x+3\n'
          '두 식은 달라.\n\n'
          'x=1이면 f∘g는 8, g∘f는 5야.\n\n'
          '다음 장에 1이 거쳐 가는 두 순서를 그렸어.',
    ),
    '__DIAGRAM:hfn_link_comp__',
    q(
      stem: 'f(x)=2x, g(x)=x+3일 때 (f∘g)(x)는?',
      options: ['2x+3', '3x+3', '2x²+6x', '2x+6'],
      correctIndex: 3,
      left: '(f∘g)(x)=2x+6',
      right: 'g(x)=x+3을 먼저 구하고 f에 넣으면 2(x+3)=2x+6이야.',
    ),
    talk(
      '【3-2. 합성의 조건과 반복】\ng의 치역 ⊂ f의 정의역\nf∘f는 f를 두 번 적용',
      'g에서 나온 값을 f에 넣을 수 있어야 합성이 가능해. f(x)=2x−1이면 f(f(x))=2(2x−1)−1=4x−3이야. f를 두 번 적용하는 것과 함숫값을 제곱하는 것은 달라.',
    ),
    ..._ox28().skip(3),
    talk(
      '【4. 점검】\n'
          '· 안쪽부터 계산했나?\n'
          '· 순서를 바꾼 식과 비교했나?\n'
          '· g의 치역이 f의 정의역에 들어가는가?',
      '합성은 안쪽 함수부터야.\n\n'
          '다음은 역함수야.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final gen29 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '역함수\n\n'
          '일대일대응일 때만\n'
          'f⁻¹가 있어\n\n'
          'y=f(x)이면\n'
          'x=f⁻¹(y)',
      '선택받은 y가, 자기를 고른 x를 다시 고르는 함수야. '
          'y가 정확히 한 번 선택받았을 때만 되돌릴 x가 하나라서 역함수가 돼.\n\n'
          '그래프는 직선 y=x에 대하여 대칭이야.\n\n'
          '예를 들어 1이 3을, 2가 5를, 3이 7을 고르면, '
          '역으로 3이 1을, 5가 2를, 7이 3을 골라. '
          '다음 장에 그 모형이 있어.',
    ),
    '__DIAGRAM:hfn_link_inv__',
    q(
      stem: '역함수가 존재하려면 어떤 조건이 필요한가?',
      options: [
        '어떤 함수이든 언제나 역함수를 가진다',
        '일대일대응이면 그때 역함수를 가진다',
        '상수함수이면 언제나 역함수를 가진다',
        '이차함수이면 실수에서 역함수를 가진다',
      ],
      correctIndex: 1,
      left: '일대일대응일 때\n역함수',
      right:
          '일대일대응이면 함숫값마다 x가 하나니까 역함수가 있어. '
          '상수함수와 실수 전체의 x²에는 역함수가 없어.',
    ),
    ..._ox29().take(2),
    talk(
      '【2. 왜 그런가】\n'
          'f(f⁻¹(x))=x\n'
          'f⁻¹(f(x))=x\n\n'
          '일대일이 아니거나\n'
          '치역이 공역보다 작으면\n'
          '되돌릴 짝이 없음',
      '일대일이 아니거나 치역이 공역보다 작으면\n'
          '되돌릴 x가 없거나 둘이 돼.\n\n'
          'x²은 정의역을 x≥0처럼 제한해야\n'
          '역함수 √x를 얻어.\n\n'
          '상수함수는 되돌릴 수 없어.\n'
          '항등함수의 역함수는 자기 자신이야.',
    ),
    '__DIAGRAM:hfn_identity__',
    _ox29()[2],
    talk(
      '【3. 예제】\n'
          'f(x)=2x+1의 역함수\n\n'
          'y로 두고 x를 푼 뒤\n'
          '문자를 바꿈',
      'y=2x+1에서 x=(y−1)/2야.\n'
          'f⁻¹(x)=(x−1)/2야.\n\n'
          '검산: f(f⁻¹(3))=f(1)=3이야.\n\n'
          '일대일대응인지,\n'
          '그래프가 y=x에 대칭인지 확인해 봐.',
    ),
    q(
      stem: 'f(x)=2x+1의 역함수로 옳은 것은?',
      options: ['(x+1)/2', '1/(2x+1)', '(x−1)/2', '(1−x)/2'],
      correctIndex: 2,
      left: 'f⁻¹(x)=(x−1)/2',
      right: 'y=2x+1을 x에 대해 풀면 x=(y−1)/2야. 문자를 바꾸면 f⁻¹(x)=(x−1)/2야.',
    ),
    talk(
      '【3-2. 역함수 구하는 순서】\n① y=f(x)로 쓰기\n② x에 관해 풀기\n③ x와 y 바꾸기',
      'y=3x−6에서 x=(y+6)/3으로 정리한 뒤 x와 y를 바꾸면 역함수는 y=(x+6)/3이야. 원래 함수의 정의역과 치역도 서로 바뀐다는 점을 확인하자.',
    ),
    ..._ox29().skip(3),
    talk(
      '【4. 점검】\n'
          '· 일대일대응인가?\n'
          '· y=f(x)에서 x를 풀었나?\n'
          '· f(f⁻¹(x))=x로 검산했나?',
      '다음은 함수 일반의 종합이야.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final gen30 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '함수 일반 종합\n\n'
          '① 함수인가\n'
          '   세로로 그은 직선\n'
          '② 일대일인가\n'
          '   가로로 그은 직선\n'
          '③ 치역이 공역과 같은가\n'
          '④ 합성 · 역함수',
      '먼저 X의 원소가 Y의 원소를 하나씩 고르는지 봐. '
          '그다음 선택받은 y가 한 원소에게만 갔는지, 공역의 원소가 빠짐없이 선택받았는지 봐.\n'
          '순서는 함수, 일대일함수, 일대일대응,\n'
          '합성함수, 역함수야.\n\n'
          '다음 장에 네 칸으로 모아 뒀어. '
          '일대일이 아닌 제곱, 일대일대응, 상수함수, 항등함수야.',
    ),
    '__DIAGRAM:hfn_link_review__',
    q(
      stem: 'f(x)=x²을 실수에서 실수로 보낼 때 옳은 것은?',
      options: [
        '이 대응은 함수도 아니고 일대일도 아니다',
        '함수이고 일대일대응이라 역함수가 있다',
        '함수이고 일대일이며 치역은 실수가 아니다',
        '함수이나 일대일이 아니어서 역함수가 없다',
      ],
      correctIndex: 3,
      left: '함수야\n일대일 아님',
      right:
          '세로 직선과는 한 번만 만나니까 함수야. '
          'f(1)=f(−1)이라 일대일이 아니고, 실수 전체에서는 역함수가 없어.',
    ),
    ..._ox30().take(2),
    talk(
      '【2. 왜 헷갈리나】\n'
          '자주 섞는 것\n'
          '· 치역과 공역\n'
          '· f∘g의 순서\n'
          '· x²의 역함수',
      '공역은 정해 둔 집합이고, 치역은 실제로 나온 함숫값이야.\n'
          '합성은 안쪽 함수부터야.\n'
          '역함수는 일대일대응일 때 있어.\n'
          '필요할 때는 정의역을 제한해.',
    ),
    _ox30()[2],
    talk(
      '【3. 예제】\n'
          'f(x)=x²\n'
          '실수 → 실수',
      'f(x)=x²은 함수야.\n'
          '일대일은 아니야. 가로 직선 y=1과 두 번 만나.\n'
          '치역은 {y | y≥0}이라서 공역과 달라.\n'
          '실수 전체에서는 역함수가 없어.\n'
          '정의역을 {x | x≥0}으로 좁히면 역함수는 √x야.\n\n'
          'f(x)=2x+1을 실수에서 실수로 보내면\n'
          '일대일대응이고, 역함수는 (x−1)/2야.',
    ),
    q(
      stem: '실수 전체의 f(x)=x²에 역함수를 만들려면?',
      options: [
        '정의역을 x≥0처럼 한쪽으로 제한한다',
        '공역만 실수보다 크게 잡으면 역함수가 된다',
        '이차식에 상수만 더해도 역함수가 생긴다',
        '그래프를 x축 방향으로 옮기면 역함수가 된다',
      ],
      correctIndex: 0,
      left: '정의역을\n한쪽으로',
      right:
          '정의역을 {x | x≥0}으로 두고 공역을 {y | y≥0}으로 잡으면 일대일대응이야. '
          '역함수는 √x야.',
    ),
    talk(
      '【2-2. 판정 순서】\n함수 → 일대일 → 일대일대응 → 역함수',
      '각 x가 공역에서 정확히 하나의 값을 고르는지 먼저 보자. 서로 다른 x가 다른 값을 고르면 일대일이야. 치역이 공역 전체와 같으면 일대일대응이라 역함수를 정의할 수 있어. 합성에서는 앞 함수의 함숫값이 다음 함수의 정의역에 속하는지도 확인하자.',
    ),
    ..._ox30().skip(3),
    talk(
      '【4. 다음】\n'
          '유리함수 · 무리함수\n'
          '표준형 · 점근선 · 시작점',
      '다음에는 유리함수와 무리함수의 식과 그래프를 살펴보자.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 무리식·무리함수 12~22
  // ═══════════════════════════════════════════════════════════

  static final rad12 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '무리식\n'
          '= 근호 안에 문자가 있는 식\n\n'
          '예) √x, √(x+1), √(2−x)\n\n'
          '무리함수\n'
          '= y=(무리식) 꼴의 함수',
      '유리식은 다항식끼리 나눈 꼴이었지? '
          '무리식은 문자가 근호(√) 안에 들어가 있는 식이야.\n\n'
          '√2처럼 근호 안이 숫자뿐이면 그냥 수야. '
          '√(x+1)처럼 근호 안에 x가 있어야 무리식이야.\n\n'
          '고등학교에서 다루는 무리함수는 제곱근 √만 써.',
    ),
    talk(
      '【2. 왜 조건이 붙나】\n'
          '실수 범위에서\n'
          '√(음수)는 없어\n\n'
          '→ 근호 안 ≥ 0',
      '제곱해서 −4가 되는 실수가 있을까? '
          '어떤 실수든 제곱하면 0 이상이니까 없어.\n\n'
          '그래서 √(−4)는 실수가 아니야. '
          '무리식이 실숫값을 가지려면 근호 안이 0 이상이어야 해.\n\n'
          '이 조건이 앞으로 정의역을 정하는 출발점이야.',
    ),
    talk(
      '【3. 예제】\n'
          '√(x+1), (x+1)/(x−2)\n'
          '어느 쪽이 무리식?',
      '√(x+1)은 근호 안에 x가 있으니까 무리식이야.\n\n'
          '(x+1)/(x−2)는 다항식을 다항식으로 나눈 꼴이니까 유리식이야.',
    ),
    talk(
      '【4. 기억할 것】\n'
          '· 근호 안에 문자가 있나?\n'
          '· 근호 안 ≥ 0',
      '무리식을 보면 "근호 안이 0 이상"부터 떠올려.\n\n'
          '다음은 이 조건으로 정의역을 구해 볼 거야.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad13 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '무리함수의 정의역\n\n'
          'y=√(식)\n'
          '→ 식 ≥ 0 인 x 전체\n\n'
          '예) y=√(x−2)\n'
          'x−2≥0 → x≥2',
      '정의역은 "함숫값을 계산할 수 있는 x"를 모은 거야.\n\n'
          '무리함수는 근호 안이 음수가 되면 값이 없으니까, '
          '근호 안 ≥ 0 이라는 부등식을 풀면 정의역이 나와.',
    ),
    talk(
      '【2. 왜 그런가】\n'
          '근호 안 = 0 인 곳\n'
          '= 그래프가 시작하는 곳',
      'y=√(x−2)에 x=1을 넣으면 √(−1)이라 값이 없어. '
          'x=2를 넣으면 √0=0이야.\n\n'
          '그래서 그래프는 점 (2, 0)에서 처음 나타나. '
          '이 점을 시작점이라고 부를게.',
    ),
    talk(
      '【3. 예제】\n'
          'y=√(3−x)\n'
          '정의역은?',
      '3−x≥0 을 풀면 x≤3 이야. '
          'x 앞이 마이너스라서 부등호 방향이 x≥ 가 아니라 x≤ 로 나와.\n\n'
          '이렇게 근호 안 x의 계수가 음수면 그래프가 왼쪽으로 뻗어. '
          '네 방향은 뒤의 「시작점·정의역」 장에서 바깥 계수(위·아래)와 안쪽 계수(좌·우)로 나누어 하나씩 정리할게.',
    ),
    talk(
      '【4. 기억할 것】\n'
          '· 근호 안 ≥ 0 으로 부등식\n'
          '· 부등호 방향 확인\n'
          '· 등호(=0)도 포함',
      '시작점의 x도 정의역에 들어가. '
          'x>2가 아니라 x≥2인 거 잊지 마.\n\n'
          '다음은 가장 기본인 y=√x 그래프야.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad14 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          'y=√x\n\n'
          '시작점 (0, 0)\n'
          '정의역 x≥0\n'
          '치역 y≥0\n'
          '오른쪽 위로 증가',
      '점을 몇 개 찍어 보자. '
          'x=0, 1, 4, 9일 때 y는 0, 1, 2, 3이야.\n\n'
          'x는 점점 크게 벌어지는데 y는 천천히 커지지? '
          '그래서 처음엔 가파르다가 점점 완만해지는 곡선이 돼.',
    ),
    talk(
      '【2. 어디서 왔나】\n'
          'y=x² (x≥0)\n'
          '을 거꾸로 읽기',
      'y=x²에서 x≥0인 오른쪽 반쪽만 떼어 보자. '
          '이 반쪽에서는 y 하나에 x가 하나라서 거꾸로 읽을 수 있어.\n\n'
          '거꾸로 읽은 함수가 바로 y=√x야. '
          '그래서 y=√x 그래프는 반쪽 포물선 y=x² (x≥0)을 직선 y=x에 대하여 대칭이동한 모양이야.',
    ),
    '__DIAGRAM:hfn_rad_base__',
    talk(
      '【3. 기억할 것】\n'
          '· 시작점 (0, 0)\n'
          '· 제1사분면에만 있음\n'
          '· 정의역 x≥0, 치역 y≥0',
      '√x는 0 이상의 값만 나오니까 그래프가 x축 아래로 내려가지 않아. '
          'x<0 쪽에도 그래프가 없어.\n\n'
          '다음은 앞에 곱한 a가 그래프를 어떻게 바꾸는지 볼 거야.\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad15 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          'y=a√x\n\n'
          'a>0 → 위쪽 (제1사분면)\n'
          'a<0 → 아래쪽 (제4사분면)\n'
          '|a|가 클수록 가파름',
      'a는 √x의 값에 곱해지는 수야. '
          'x=4일 때 y=√x는 2인데, y=3√x는 6, y=−√x는 −2가 돼.\n\n'
          '그러니까 a는 그래프를 세로로 늘리거나 줄이고, '
          '음수면 x축에 대하여 뒤집어.',
    ),
    talk(
      '【2. 왜 그런가】\n'
          'a는 y값에만 곱함\n'
          '→ 정의역은 그대로',
      'a를 곱해도 근호 안은 그대로 x야. '
          '그래서 정의역은 계속 x≥0이고 시작점도 원점이야.\n\n'
          '대신 치역은 바뀌어. a>0이면 y≥0, a<0이면 y≤0이야.\n\n'
          '여기서는 근호 바깥에 곱한 a만 다뤄. 근호 안 x의 부호가 바뀌는 경우는 뒤에서 따로 볼게.',
    ),
    '__DIAGRAM:hfn_rad_a__',
    talk(
      '【3. 예제】\n'
          'y=2√x, y=−√x',
      'y=2√x는 y=√x보다 두 배 빨리 올라가는 곡선이야.\n\n'
          'y=−√x는 y=√x를 x축에 대하여 대칭이동한 거야. '
          '원점에서 시작해서 오른쪽 아래로 내려가.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad16 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '좌우 이동\n'
          'y=√(x−p)\n\n'
          '시작점 (p, 0)\n'
          '정의역 x≥p',
      '평행이동 규칙은 이차함수·유리함수와 똑같아. '
          'x 대신 x−p를 넣으면 x축 방향으로 p만큼 가.\n\n'
          '√에서 눈여겨볼 건 시작점이야. '
          '√(x+2)=√(x−(−2))니까 시작점이 (−2, 0)으로 가.',
    ),
    talk(
      '【2. 왜 그런가】\n'
          '근호 안 = 0 이 되는 x\n'
          '= 시작점의 x좌표',
      'y=√x는 x=0에서 시작했지? '
          'y=√(x−p)는 근호 안 x−p가 0이 되는 x=p에서 시작해.\n\n'
          '그래서 시작점이 원점에서 (p, 0)으로 옮겨 가고, '
          '정의역도 x−p≥0, 즉 x≥p가 돼.',
    ),
    '__DIAGRAM:hfn_rad_p__',
    talk(
      '【3. 예제】\n'
          'y=√(x+1)\n'
          '시작점·정의역',
      'x+1=0에서 x=−1이니까 시작점은 (−1, 0)이야. '
          '정의역은 x≥−1이야.\n\n'
          '"x+1이니까 오른쪽"이라고 착각하기 쉬워. '
          '근호 안이 0이 되는 x를 직접 구하면 안 헷갈려.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad17 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '상하 이동\n'
          'y=√x+q\n\n'
          '시작점 (0, q)\n'
          '치역 y≥q',
      '이것도 이차함수·유리함수와 같은 규칙이야. '
          '식 뒤에 q를 더하면 y축 방향으로 q만큼 가.\n\n'
          '√에서는 시작점의 y좌표와 치역의 끝이 같이 q로 바뀌어.',
    ),
    talk(
      '【2. 왜 그런가】\n'
          '모든 y값에 q를 더함',
      '같은 x에서 y값이 전부 q씩 커지니까 그래프 전체가 위아래로 움직여.\n\n'
          '근호 안은 그대로라서 정의역은 x≥0 그대로야. '
          '바뀌는 건 시작점의 y좌표와 치역이야.',
    ),
    '__DIAGRAM:hfn_rad_q__',
    talk(
      '【3. 예제】\n'
          'y=√x−2\n'
          '시작점·치역',
      '시작점은 (0, −2)이고, 거기서 위로 올라가니까 치역은 y≥−2야.\n\n'
          '정의역은 여전히 x≥0이야. '
          'q는 정의역을 바꾸지 않는다는 거 기억해.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad18 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '표준형\n'
          'y=a√(x−p)+q\n\n'
          '시작점 (p, q)\n'
          '정의역 x≥p',
      'y=a√x를 x축 방향으로 p, y축 방향으로 q만큼 평행이동한 식이야.\n\n'
          '그러니까 원점에 있던 시작점이 (p, q)로 옮겨 가. '
          '모양과 방향은 a가 정해.',
    ),
    talk(
      '【2. 유리함수와 비교】\n'
          '유리: 점근선이 뼈대\n'
          '무리: 시작점이 뼈대',
      '유리함수는 점근선 두 개를 먼저 그리고 곡선을 붙였지? '
          '무리함수는 점근선이 없어. 대신 시작점을 먼저 찍고 a의 부호를 보고 위나 아래로 곡선을 그리면 돼.',
    ),
    '__DIAGRAM:hfn_rad_std__',
    talk(
      '【3. 예제】\n'
          'y=−2√(x−1)+3',
      'p=1, q=3이니까 시작점은 (1, 3)이고 정의역은 x≥1이야.\n\n'
          'a=−2<0이라서 시작점에서 오른쪽 아래로 내려가. '
          '그래서 치역은 y≤3이야.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad19 = <String>[
    talk(
      '【1. 기본 구조】\n'
          'y = α√(a(x−p)) + q\n\n'
          'α: 바깥 계수\n'
          'a: 근호 안 x의 계수\n'
          'p, q: 평행이동\n\n'
          '시작점 (p, q)',
      '지금까지는 바깥에 곱한 수만 봤지? '
          '이제 근호 안 x에 곱한 수까지 넣어서 전체 구조를 보자. '
          '바깥 계수는 α, 안쪽 계수는 a라고 부를게. '
          '문제에서 y=a√(x−p)+q라고 쓰면 그 a는 여기 α 자리야.\n\n'
          '한꺼번에 외우지 말고 다음 카드부터 하나씩 볼 거야. '
          '순서는 바깥 α, 안쪽 a, 평행이동 p·q야.',
    ),
    talk(
      '【2. 바깥 계수 α】\n'
          'α의 부호\n'
          '음수 → 위↔아래\n\n'
          '|α|\n'
          '클수록 세로로 늘어남',
      '· α의 부호: 음수면 x축에 대하여 뒤집혀서 위↔아래가 바뀌어.\n'
          '· |α|: 클수록 세로로 늘어나 가팔라져.\n\n'
          '바깥에 곱한 수는 y값에만 영향을 줘서 정의역은 그대로야.',
    ),
    talk(
      '【3. 안쪽 계수 a】\n'
          'a의 부호\n'
          '음수 → 오른쪽↔왼쪽\n\n'
          '|a|\n'
          '클수록 가로로 줄어듦',
      '· a의 부호: 음수면 y축에 대하여 뒤집혀서 오른쪽↔왼쪽이 바뀌어.\n'
          '· |a|: 클수록 가로로 줄어들어. '
          '그런데 √(4x)=2√x처럼 √|a|를 밖으로 꺼낼 수 있어서, '
          '결국 세로로 √|a|배 늘인 것과 같아.',
    ),
    talk(
      '【4. 평행이동 p, q】\n'
          'p: 좌우\n'
          'q: 상하\n\n'
          '시작점 (p, q)',
      '· p, q: 시작점을 (p, q)로 옮겨. '
          '평행이동 규칙은 이차·유리함수와 같아.\n\n'
          'x−p의 p가 오른쪽으로 옮긴 양이고, 뒤에 더한 q가 위로 옮긴 양이야.',
    ),
    talk(
      '【5. 네 방향 정리】\n'
          '정의역은 a, 치역은 α\n\n'
          'a>0, α>0 → 오른쪽 위\n'
          '  x≥p, y≥q\n'
          'a>0, α<0 → 오른쪽 아래\n'
          '  x≥p, y≤q\n'
          'a<0, α>0 → 왼쪽 위\n'
          '  x≤p, y≥q\n'
          'a<0, α<0 → 왼쪽 아래\n'
          '  x≤p, y≤q',
      '왜 이렇게 나뉠까? '
          '정의역은 근호 안 a(x−p)≥0에서 나와. '
          'a>0이면 x≥p, a<0이면 부등호가 뒤집혀서 x≤p야. '
          '그러니까 오른쪽/왼쪽은 a가 정해.\n\n'
          '치역은 √(…)≥0에서 나와. '
          'α>0이면 α√(…)≥0이라 y≥q, α<0이면 α√(…)≤0이라 y≤q야. '
          '그러니까 위/아래는 α가 정해.\n\n'
          '외울 건 하나야. 시작점 (p, q)를 찍고, '
          'a로 좌우, α로 상하를 정하면 끝이야.',
    ),
    '__DIAGRAM:hfn_rad_std__',
    talk(
      '【6. 예제】\n'
          'y=−2√(−(x−1))+3',
      'p=1, q=3이니까 시작점은 (1, 3)이야.\n\n'
          'a=−1<0이라 왼쪽으로 뻗고, 정의역은 x≤1이야. '
          'α=−2<0이라 아래로 향하고, 치역은 y≤3이야. '
          '그래서 왼쪽 아래로 뻗는 곡선이야.\n\n'
          '확인해 볼까? x=−3이면 근호 안이 −(−4)=4라서 '
          'y=−2·2+3=−1, 점 (−3, −1)을 지나.\n\n'
          '교실의 「그래프 연구소」 → 「무리함수 연구소」에서 '
          '상수를 직접 바꿔 보면서 네 방향을 눈으로 확인해 봐. '
          '연구소에서는 y=a√(bx+c)+q 꼴로 적으니까 '
          '거기 a가 여기 α, b가 여기 a야.',
    ),
    talk(
      '【7. 일차식을 묶어서 시작점 찾기】\n'
          'y=√(2x−4)\n'
          '= √(2(x−2))\n'
          '→ 시작점 x=2, x≥2\n\n'
          'y=√(−x+3)\n'
          '= √(−(x−3))\n'
          '→ 시작점 x=3, x≤3',
      '근호 안이 그냥 x−p가 아니라 2x−4처럼 일차식이면 어떻게 될까? '
          'x의 계수로 묶어서 a(x−p) 꼴을 만들어야 시작점이 보여.\n\n'
          '왜 그럴까? 시작점은 근호 안이 0이 되는 x야. '
          '2x−4=0을 풀면 x=2지? '
          '묶은 꼴 √(2(x−2))에서 읽은 2와 똑같아. '
          '그러니까 묶기가 헷갈리면 "근호 안=0"을 풀어도 돼.\n\n'
          '계수가 음수여도 마찬가지야. '
          '−x+3=0에서 x=3이고, −(x−3)으로 묶으면 a=−1<0이라 왼쪽으로 뻗어. '
          '(묶은 뒤 읽는 법은 「좌우 이동」 장의 √(x+2)와 같아.)\n\n'
          '⚠ 흔한 실수\n'
          '· √(2x−4)에서 시작점을 x=4나 x=−4로 읽기 → 맞는 건 x=2\n'
          '· √(−x+3)에서 시작점을 x=−3으로 읽기 → 맞는 건 x=3\n\n'
          '덤으로, 묶은 수가 제곱수면 밖으로 꺼낼 수 있어. '
          '√(4x−8)=√(4(x−2))=2√(x−2)야.\n\n'
          '기억할 것: 근호 안 상수는 시작점이 아니야. x 계수로 묶거나, 근호 안=0을 풀어.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad20 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '식 → 그래프\n\n'
          '1) 시작점 (p, q) 찍기\n'
          '2) a 부호로 위/아래\n'
          '3) 한 점 대입해 확인',
      '그래프를 그릴 때는 순서가 중요해. '
          '시작점을 먼저 찍고, a의 부호로 방향을 정하고, '
          '근호 안이 제곱수가 되는 x를 하나 넣어서 지나는 점을 확인해.',
    ),
    talk(
      '【2. 왜 그런가】\n'
          '정의역 밖에는 그래프 없음',
      '시작점의 왼쪽은 근호 안이 음수라서 점이 하나도 없어. '
          '그래서 곡선은 시작점에서 딱 끊기고 한쪽으로만 뻗어.',
    ),
    '__DIAGRAM:hfn_rad_std__',
    talk(
      '【3. 예제】\n'
          'y=2√(x−1)+1',
      '시작점은 (1, 1)이고 a=2>0이니까 위로 올라가.\n\n'
          'x=5를 넣으면 근호 안이 4라서 y=2·2+1=5야. '
          '그러니까 점 (5, 5)를 지나.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad21 = <String>[
    talk(
      '【1. 무엇을 보나】\n'
          '그래프 → 식\n\n'
          '1) 시작점 → p, q\n'
          '2) 지나는 한 점 → a\n'
          '3) y=a√(x−p)+q',
      '이번엔 거꾸로야. '
          '그래프에서 시작점을 읽으면 p, q가 바로 나와. '
          '남은 건 a 하나니까 지나는 점 하나만 대입하면 끝나.',
    ),
    talk(
      '【2. 왜 점 하나면 되나】\n'
          '모르는 수가 a 하나',
      '시작점으로 p, q를 정하고 나면 식에 남은 미지수는 a뿐이야. '
          '미지수가 하나면 식도 하나면 충분하잖아.\n\n'
          '유리함수에서 점근선으로 p, q를 읽고 한 점으로 k를 구한 것과 같은 방법이야.',
    ),
    '__DIAGRAM:hfn_rad_std__',
    talk(
      '【3. 예제】\n'
          '시작점 (2, 1)\n'
          '점 (6, 5)를 지남',
      'y=a√(x−2)+1에 (6, 5)를 넣으면 5=a√4+1, 즉 5=2a+1이야. '
          '그래서 a=2이고 식은 y=2√(x−2)+1이야.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
  ];

  static final rad22 = <String>[
    talk(
      '【1. 한눈에 정리】\n'
          '· 근호 안 ≥ 0 → 정의역\n'
          '· 표준형 y=a√(x−p)+q\n'
          '· 시작점 (p, q)\n'
          '· a 부호 → 위/아래, 치역',
      '무리함수는 시작점 하나에 정보가 다 모여 있어.\n\n'
          '시작점에서 정의역과 치역이 나오고, '
          'a의 부호와 크기가 방향과 가파른 정도를 정해.',
    ),
    talk(
      '【2. 자주 하는 실수】\n'
          '· √(x+1)을 오른쪽 이동으로\n'
          '· q를 빼먹은 시작점\n'
          '· a<0인데 치역 y≥q',
      '시작점은 근호 안이 0이 되는 x에서 직접 구해 봐.\n\n'
          '그다음 그 x를 식에 넣어서 y좌표까지 확인하면 q를 빼먹지 않아. '
          '치역은 마지막에 a의 부호를 보고 정해.',
    ),
    talk(
      '【3. 미니 점검】\n'
          'y=−√(x+1)+2',
      '시작점은 (−1, 2), 정의역은 x≥−1이야.\n\n'
          'a=−1<0이라서 아래로 내려가니까 치역은 y≤2야.\n\n'
          '「문제 시작」으로 연습해 봐!',
    ),
    talk(
      '【4. 다음】\n'
          '지수·로그\n'
          '지수 = 반복 곱\n'
          '로그 = 지수를 묻는 질문',
      '함수 일반, 유리함수, 무리함수 다음은 지수와 로그야.\n\n'
          '평행이동과 시작점·점근선을 읽는 방법은 거기서도 그대로 써.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 지수·로그 31~46
  // 지수 = 반복 곱, 로그 = 지수를 묻는 질문
  // ═══════════════════════════════════════════════════════════

  static final e31 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수 = \'반복 곱\'\n\n'
          'aⁿ = a·a·… (n번)\n'
          '밑 a, 지수 n\n\n'
          'a⁰=1 (a≠0)\n'
          'a⁻ⁿ=1/aⁿ',
      '지수는 \'몇 번 곱하나\'를 세는 수.\n'
          '구하는 것: 거듭제곱 값·뜻.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'a³=a·a·a\n'
          '지수 0·음수는 규칙을 연장',
      'aⁿ·a⁰=aⁿ 이려면 a⁰=1.\n'
          'aⁿ·a⁻ⁿ=a⁰=1 이려면 a⁻ⁿ=1/aⁿ.\n\n'
          '반복 곱의 언어를 0·음수까지 확장.',
    ),
    d(
      '【3. 예제】\n'
          '2⁴, 5⁰, 3⁻²',
      '2⁴=16\n'
          '5⁰=1\n'
          '3⁻²=1/9',
    ),
    d(
      '【4. 점검】\n'
          '· 밑과 지수를 구별했나?\n'
          '· 0·음수 지수를 규칙대로?',
      '다음: 지수법칙 (같은 밑끼리).\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 부호와 괄호】\n'
          '(−2)² 와 −2²\n'
          '(−2)³',
      '(−2)²=4,  −2²=−(2²)=−4.\n'
          '괄호가 없으면 2² 만 먼저 계산해.\n'
          '(−2)³=(−2)·(−2)·(−2)=−8.',
    ),
    d(
      '【6. 점검】\n'
          '· a⁰=1 (a≠0)\n'
          '· a⁻ⁿ=1/aⁿ',
      '밑과 지수를 먼저 읽고\n'
          '0제곱·음수 지수는 규칙으로 바꿔.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final e32 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수법칙 (같은 밑)\n\n'
          'aᵐ·aⁿ = aᵐ⁺ⁿ\n'
          'aᵐ/aⁿ = aᵐ⁻ⁿ\n'
          '(aᵐ)ⁿ = aᵐⁿ\n'
          '(ab)ⁿ = aⁿbⁿ',
      '반복 곱을 묶는 규칙.\n'
          '밑이 같을 때 지수끼리 계산.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '곱 = 횟수 더하기\n'
          '거듭제곱의 거듭제곱 = 횟수 곱',
      'a²·a³ = (a·a)(a·a·a)=a⁵\n'
          '→ 지수 2+3.\n\n'
          '밑이 다르면 먼저 통일\n'
          '(4=2² 등).',
    ),
    d(
      '【3. 예제】\n'
          '① 2³·2⁴\n'
          '② (3²)⁴\n'
          '③ 8/2³',
      '① 2⁷=128\n'
          '② 3⁸\n'
          '③ 2³/2³=2⁰=1\n'
          '   (8=2³)',
    ),
    d(
      '【4. 점검】\n'
          '· 밑을 통일했나?\n'
          '· +/−/× 지수를 섞지 않았나?',
      '다음: 거듭제곱근·유리수 지수.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 밑이 다를 때】\n'
          '8 / 2³\n'
          '4³',
      '8=2³ 이므로 8/2³=2³/2³=2⁰=1.\n'
          '4³=(2²)³=2⁶.\n'
          '밑을 같게 만든 뒤 지수법칙을 써.',
    ),
    d(
      '【6. 점검】\n'
          '· 곱 → 지수 합\n'
          '· 몫 → 지수 차\n'
          '· (aᵐ)ⁿ → 지수 곱',
      '밑이 같을 때만 지수끼리 계산해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final e33 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '유리수 지수\n\n'
          'a¹ᐟⁿ = ⁿ√a\n'
          'aᵐᐟⁿ = ⁿ√(aᵐ)\n\n'
          'a>0 (짝수 근)',
      '거듭제곱근과 지수를 한 기호로.\n'
          '반복 곱의 언어를 분수 지수로 확장.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '(a¹ᐟⁿ)ⁿ = a¹ = a\n'
          '→ a¹ᐟⁿ 은 n제곱해서 a 되는 수',
      '근호의 정의와 맞물려.\n'
          'aᵐᐟⁿ = (a¹ᐟⁿ)ᵐ = (aᵐ)¹ᐟⁿ',
    ),
    d(
      '【3. 예제】\n'
          '8¹ᐟ³, 16³ᐟ⁴',
      '8¹ᐟ³=2\n'
          '16³ᐟ⁴=(2⁴)³ᐟ⁴=2³=8\n'
          '또는 (16¹ᐟ⁴)³=2³=8',
    ),
    d(
      '【4. 점검】\n'
          '· 짝수 근에서 a>0 인가?\n'
          '· m/n 을 근호로 바꿨나?',
      '다음: 지수함수 y=aˣ.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 근호와 분수 지수】\n'
          '8^{2/3}\n'
          '9^{1/2}',
      '8^{2/3}=(8^{1/3})²=2²=4.\n'
          '9^{1/2}\n  =√9=3.\n'
          '짝수 거듭제곱근은 밑이 0 이상일 때 실수야.',
    ),
    d(
      '【6. 점검】\n'
          '· a^{1/n}=n제곱근\n'
          '· a^{m/n}=(a^{1/n})ᵐ',
      '분수 지수는 근호로 바꿔 계산해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final e34 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수함수\n'
          'y = aˣ\n'
          '(a>0, a≠1)\n\n'
          '정의역 ℝ\n'
          '치역 (0,∞)\n'
          'y절편 1',
      '지수가 변수 x 인 함수 y=aˣ 이야.\n'
          '정의역은 실수 전체이고, 함숫값은 항상 양수야.\n'
          '반복 곱의 횟수가 실수 전체로 확장돼.\n\n'
          '항상 양수. 원점을 지나지 않아.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'a>1 증가\n'
          '0<a<1 감소\n'
          'a=1 이면 상수 1 (제외)',
      '밑이 1보다 크면 곱할수록 커지고,\n'
          '0과 1 사이면 곱할수록 작아져.\n'
          'aˣ>0 이라 치역은 양수.',
    ),
    d(
      '【3. 예제】\n'
          'y=2ˣ, y=(1/2)ˣ\n'
          'x=0,1,−1',
      '2ˣ: 1, 2, 1/2 (증가)\n'
          '(1/2)ˣ: 1, 1/2, 2 (감소)\n'
          '공통: (0,1) 통과.',
    ),
    d(
      '【4. 점검】\n'
          '· 밑 조건 a>0, a≠1?\n'
          '· 치역이 양수인가?',
      '다음: 지수함수 그래프.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 함숫값】\n'
          'f(x)=2ˣ\n'
          'x=0, 1, −1',
      'f(0)=2⁰=1,  f(1)=2,  f(−1)=1/2.\n'
          '밑 a 는 상수(a>0, a≠1)이고\n'
          '지수 자리의 x 가 변수야.',
    ),
    d(
      '【6. 점검】\n'
          '· 정의역: 모든 실수\n'
          '· 치역: y>0\n'
          '· 점 (0,1)',
      'a>1 이면 증가, 0<a<1 이면 감소야.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final e35 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수함수 그래프\n\n'
          'a>1: 우상향\n'
          '0<a<1: 우하향\n'
          '점근선 y=0\n'
          '공통점 (0,1)',
      '밑이 클수록(>1) 더 가파르게 증가.\n'
          'x축에 다가가지만 만나지 않음.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'aˣ → 0 (x→−∞, a>1)\n'
          'aˣ → ∞ (x→∞, a>1)',
      '음수 지수 = 역수 반복 곱 → 0 쪽.\n'
          '양수 지수는 커짐.',
    ),
    '__DIAGRAM:hfn_exp__',
    d(
      '【3. 예제 · 점검】\n'
          'y=3ˣ 와 y=(1/3)ˣ\n'
          '모양 비교',
      '서로 y축 대칭(같은 밑의 역수).\n'
          '둘 다 (0,1), 점근선 y=0.\n\n'
          '다음: 지수방정식.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 두 그래프】\n'
          'y=2ˣ\n'
          'y=(1/2)ˣ',
      '둘 다 (0,1) 을 지나고 수평점근선은 y=0 이야.\n'
          'y=(1/2)ˣ=2⁻ˣ 이므로\n'
          'y=2ˣ 와 y축 대칭이야.\n'
          'x축과는 만나지 않아.',
    ),
    d(
      '【6. 점검】\n'
          '· a>1 우상향\n'
          '· 0<a<1 우하향\n'
          '· 점근선 y=0',
      '밑이 1보다 클수록 x>0 에서 더 가팔라.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final e36 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수방정식\n\n'
          '밑 통일 후\n'
          '지수 등식\n'
          '또는 치환',
      '반복 곱이 같을 때\n'
          '횟수(지수)가 같다 — 가 기본 아이디어.\n\n'
          '구하는 것: 지수에 들어 있는 x.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'aˣ = aᵏ (a>0,a≠1)\n'
          '⇒ x = k\n\n'
          '밑이 다르면 거듭제곱으로 통일',
      '같은 밑의 지수함수는 일대일\n'
          '→ 지수가 같아야 함숫값 같음.',
    ),
    d(
      '【3. 예제】\n'
          '① 2ˣ=8\n'
          '② 4ˣ=2ˣ⁺¹',
      '① 8=2³ → x=3\n'
          '② (2²)ˣ=2ˣ⁺¹ → 2x=x+1 → x=1\n\n'
          '검산: 2¹=2, 4¹=4, 2²=4 ✓',
    ),
    d(
      '【4. 점검】\n'
          '· 밑을 통일했나?\n'
          '· 검산(대입) 했나?',
      '다음: 로그 — 지수를 묻는 질문.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 밑 통일과 치환】\n'
          '4ˣ=2ˣ⁺¹\n'
          '4ˣ−2ˣ⁺¹−8=0',
      '4=2² 로 밑 통일하면 2x=x+1, x=1.\n'
          '같은 꼴이 반복되면 t=2ˣ (t>0) 로 치환해.\n'
          '구한 x 는 원래 식에 넣어 확인해.',
    ),
    d(
      '【6. 점검】\n'
          '· 밑이 같으면 지수가 같아\n'
          '· 다르면 밑 통일\n'
          '· 반복되면 치환',
      '지수방정식은 밑을 맞춘 뒤 지수를 비교해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l37 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '로그 = \'지수를 묻는 질문\'\n\n'
          'log_a b = c\n'
          '⇔ aᶜ = b\n\n'
          'a>0, a≠1, b>0',
      '“a를 몇 번 곱해야 b가 되나?”\n'
          '그 답이 로그.\n\n'
          '지수와 역관계 (거꾸로 읽기).',
    ),
    d(
      '【2. 왜 그런가】\n'
          '지수 aᶜ=b 를\n'
          'c에 대해 푼 것\n\n'
          '진수 b>0, 밑 조건',
      'aᶜ 은 항상 양수이므로 b>0.\n'
          '밑 a는 지수함수와 같은 조건.',
    ),
    d(
      '【3. 예제】\n'
          'log₂ 8, log₃ 1, log₅ 5',
      '2³=8 → log₂ 8 = 3\n'
          '3⁰=1 → log₃ 1 = 0\n'
          '5¹=5 → log₅ 5 = 1',
    ),
    d(
      '【4. 점검】\n'
          '· 지수식으로 바꿔 읽었나?\n'
          '· 진수·밑 조건은?',
      '한 줄: 로그 = 지수를 묻는 질문.\n\n'
          '다음: 로그의 성질.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 지수로 되돌려 읽기】\n'
          'log_2 32\n'
          'log_3 (1/9)',
      '2를 몇 번 곱해야 32인가 → 5번, log_2 32=5.\n'
          '3⁻²=1/9 이므로 log_3 (1/9)=−2.\n'
          '진수는 양수, 밑은 0보다 크고 1이 아니야.',
    ),
    d(
      '【6. 점검】\n'
          '· log_a b=c ⇔ aᶜ=b\n'
          '· log_a 1=0\n'
          '· log_a a=1',
      '로그는 지수를 묻는 질문이야.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l38 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '로그 성질\n\n'
          'log(MN)=log M+log N\n'
          'log(M/N)=log M−log N\n'
          'log(Mᵏ)=k log M\n'
          'log_a a=1, log_a 1=0',
      '지수법칙을 \'질문\' 쪽으로 옮긴 것.\n'
          '진수 조건 M,N>0 유지.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '곱의 지수 = 지수 합\n'
          '→ 로그 합',
      'aᵖ=M, aᵍ=N 이면 aᵖ⁺ᵍ=MN\n'
          '→ log(MN)=p+q=log M+log N.\n\n'
          '거듭제곱 지수는 앞으로 나옴.',
    ),
    d(
      '【3. 예제】\n'
          'log₂ 3 + log₂ 5\n'
          'log₃ 9²',
      'log₂ 15\n'
          '2·log₃ 9 = 2·2 = 4\n'
          '(또는 log₃ 81=4)',
    ),
    d(
      '【4. 점검】\n'
          '· 진수 >0 을 지켰나?\n'
          '· 합·차·상수배를 맞게 썼나?',
      '다음: 밑 변환·상용로그.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 합은 되고, 합의 로그는 안 됨】\n'
          'log_2 3+log_2 5\n'
          'log_2 (3+5)',
      'log_2 3+log_2 5=log_2 15.\n'
          'log_2 (3+5)=log_2 8=3.\n'
          '둘은 달라.\n'
          'log(Mᵏ)=k log M 처럼 거듭제곱은 앞으로 나와.',
    ),
    d(
      '【6. 점검】\n'
          '· 곱 → 로그의 합\n'
          '· 몫 → 로그의 차\n'
          '· 진수 > 0',
      '성질을 쓰기 전 진수가 양수인지 확인해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l39 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '밑 변환\n'
          'log_a b = log_c b / log_c a\n\n'
          '상용 log₁₀\n'
          '자리수와 관련',
      '계산기·비교에 밑을 바꿔.\n'
          'log_a b · log_b a = 1.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'b = aᵏ 이면\n'
          'log_c b = k log_c a\n'
          '→ k = log_c b / log_c a',
      '같은 지수를 다른 밑의 로그 비로 표현.\n'
          '상용로그는 10이 밑이라 자릿수에 유리.',
    ),
    d(
      '【3. 예제】\n'
          'log₂ 8 을 상용으로\n'
          'log₂ 8 · log₈ 2',
      'log₁₀ 8 / log₁₀ 2 = 3\n'
          '곱 = 1 (역수 관계).',
    ),
    d(
      '【4. 점검】\n'
          '· 분자·분모 밑을 통일했나?\n'
          '· log_a b · log_b a =1 ?',
      '다음: 로그함수 정의.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 정수 부분·소수 부분】\n'
          'log 200≈2.3010\n'
          '자리수',
      '2.3010 에서 정수 부분은 2,\n'
          '소수 부분은 0.3010 이야.\n'
          '1 이상인 수의 자리수는\n'
          '상용로그의 정수 부분에 1을 더한 값이야.\n'
          'log 2≈0.3010 이면\n'
          'log(2¹⁰)=3.010 → 정수 부분 3, 자리수 4.',
    ),
    d(
      '【6. 점검】\n'
          '· log_a b=log_c b / log_c a\n'
          '· 정수 부분, 소수 부분\n'
          '· 자리수 = 정수 부분+1',
      '밑 변환 뒤에도 정수 부분과 소수 부분을 나눠.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l40 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '로그함수\n'
          'y = log_a x\n\n'
          '정의역 x>0\n'
          '치역 ℝ\n'
          'x절편 1',
      '지수함수 y=aˣ 의 역함수\n'
          '(거꾸로 읽기).\n\n'
          '점근선 x=0.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '진수 x>0\n'
          'y=aˣ 와 y=x 대칭',
      '지수함수 치역 (0,∞)이\n'
          '로그 정의역이 돼.\n'
          '역함수이므로 치역·정의역이 뒤바뀜.',
    ),
    d(
      '【3. 예제】\n'
          'y=log₂ x\n'
          'x=1,2,4,1/2',
      'y=0,1,2,−1\n'
          '증가( a>1 ), (1,0) 통과.',
    ),
    d(
      '【4. 점검】\n'
          '· 정의역 x>0?\n'
          '· 지수함수와 역관계?',
      '다음: 로그 그래프·역함수 그림.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 정의역과 점】\n'
          'y=log_2 x\n'
          'x=1, 2, 1/2',
      '진수가 변수 x 이고 밑 2는 상수야.\n'
          '정의역은 x>0, 치역은 모든 실수야.\n'
          'log_2 1=0, log_2 2=1, log_2 (1/2)=−1.\n'
          '수직점근선은 x=0 이야.',
    ),
    d(
      '【6. 점검】\n'
          '· 정의역 x>0\n'
          '· 점 (1,0)\n'
          '· 점근선 x=0',
      '로그함수는 y=aˣ 의 역함수야.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l41 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '로그 그래프 · 역\n\n'
          'a>1 증가\n'
          '0<a<1 감소\n'
          'y=aˣ 와 y=x 대칭',
      '같은 밑 지수·로그는 서로 역함수.\n'
          '교점·대칭으로 검산.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '역함수 그래프 =\n'
          'y=x 반사',
      '점 (p,q) 가 지수 위면\n'
          '(q,p) 가 로그 위.\n'
          '공통: 지수 (0,1) ↔ 로그 (1,0).',
    ),
    '__DIAGRAM:hfn_log__',
    d(
      '【3. 예제 · 점검】\n'
          'y=2ˣ 와 y=log₂ x\n'
          '대칭·점근선',
      '대칭축 y=x\n'
          '지수 점근 y=0, 로그 점근 x=0.\n\n'
          '다음: 지수·로그 종합.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 같은 밑의 두 관계】\n'
          'log_a (aˣ)=x\n'
          'a^{log_a x}=x',
      'log_a (aˣ)=x 이고 a^{log_a x}=x 이야.\n'
          'y=aˣ 와 y=log_a x 는 서로 역함수이고\n'
          '그래프는 y=x 에 대칭이야.\n'
          '점 (3,8) 이 y=2ˣ 위에 있으면\n'
          '대응점 (8,3) 은 y=log_2 x 위에 있어.',
    ),
    d(
      '【6. 점검】\n'
          '· 역함수\n'
          '· 대칭축 y=x\n'
          '· log_a (aˣ)=x',
      '지수 점근선은 y=0, 로그 점근선은 x=0 이야.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final el42 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수·로그 종합\n\n'
          '지수법칙 ↔ 로그성질\n'
          '방정식: 밑 통일\n'
          '그래프: 역·점근선',
      '진수>0, 밑 조건 점검이\n'
          '채점 포인트.',
    ),
    d(
      '【2. 왜 헷갈리나】\n'
          '로그=질문, 지수=반복 곱\n'
          '을 잊고 기호만 조작',
      '막히면 aᶜ=b 로 되돌려 읽기.\n'
          '그래프는 서로 y=x 대칭.',
    ),
    d(
      '【3. 미니 점검】\n'
          'log₂ 8 + 2³\n'
          '밑 조건·진수',
      '3+8=11\n'
          '진수 8>0, 밑 2 OK.\n\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【4. 다음】\n'
          '로그방정식 · 부등식\n'
          '이동·교점 · 실전',
      '조건(진수·밑)을 항상 먼저.',
    ),
    d(
      '【5. 되돌려 읽기】\n'
          '2³=8\n'
          'log_2 8=3',
      '막히면 aᶜ=b 로 되돌려.\n'
          '2^{log_2 9}=9, log_3 1=0.\n'
          '그래프는 서로 y=x 대칭이고\n'
          '점근선은 지수 y=0, 로그 x=0 이야.',
    ),
    d(
      '【6. 점검】\n'
          '· 진수>0, 밑>0, 밑≠1\n'
          '· 법칙 뒤 검산\n'
          '· 역함수는 y=x 대칭',
      '조건(진수·밑)을 먼저 적고 변형해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final l43 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '로그방정식\n\n'
          '① 진수>0\n'
          '② 밑 통일·성질\n'
          '③ 지수로 변환\n'
          '④ 검산(진수)',
      '겉보기 해가 진수 조건을 깨면 제외.\n'
          '구하는 것: 로그 안·밖의 x.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '정의 자체가 진수>0\n'
          '검산이 필수인 이유',
      '성질을 쓸 때 진수가 바뀌어도\n'
          '원래 식의 진수 조건을 지켜야 함.',
    ),
    d(
      '【3. 예제】\n'
          'log₂ (x−1)=3',
      'x−1=2³=8 → x=9\n'
          '진수 x−1=8>0 ✓\n\n'
          '만약 x=1 이 나오면 진수 0 → 제외.',
    ),
    d(
      '【4. 점검】\n'
          '· 진수 조건을 먼저/마지막에?\n'
          '· 지수로 바꿔 풀었나?',
      '다음: 지수·로그 부등식.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 치환과 검증】\n'
          't=log_2 x\n'
          '진수 조건',
      '차수가 높아 보이면 치환 t=log_2 x (x>0) 로 둬.\n'
          '구한 뒤 원래 진수에 넣어 검증해.\n'
          '진수가 0 이하인 후보는 무연근이라 탈락이야.\n'
          'log_4 처럼 밑이 다르면 밑을 맞춘 뒤 검증해.',
    ),
    d(
      '【6. 점검】\n'
          '· 진수>0 을 먼저\n'
          '· 치환 후 검증\n'
          '· 무연근은 제외',
      '로그방정식은 풀고 나서 진수 조건으로 검증해.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final el44 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '지수·로그 부등식\n\n'
          '밑>1: 방향 유지\n'
          '0<밑<1: 방향 반전\n'
          '+ 진수>0',
      '로그 부등식은 밑 구간을 먼저!\n'
          '지수 부등식도 밑>1 / 0<밑<1 구분.',
    ),
    d(
      '【2. 왜 그런가】\n'
          '증가함수면 방향 유지\n'
          '감소함수면 방향 반전',
      'a>1 이면 aˣ, log_a 모두 증가.\n'
          '0<a<1 이면 감소 → 부등식 방향 뒤집힘.',
    ),
    d(
      '【3. 예제】\n'
          '① 2ˣ > 8\n'
          '② log₂ x < 3 (x>0)',
      '① 2ˣ>2³ → x>3\n'
          '② x<2³=8 이고 x>0 → 0<x<8',
    ),
    d(
      '【4. 점검】\n'
          '· 밑>1 인가 0<밑<1 인가?\n'
          '· 진수 조건을 교집합으로?',
      '다음: 그래프 이동·교점.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 크기 비교와 치환】\n'
          '2⁵ 와 2³\n'
          't=2ˣ',
      '크기 비교: 밑이 1보다 크면 2⁵>2³ 이야.\n'
          '0<a<1 이면 부등호 방향이 반전돼.\n'
          '양변이 양수일 때 로그를 취할 수 있어.\n'
          '같은 꼴이 반복되면 t=2ˣ (t>0) 로 치환해.',
    ),
    d(
      '【6. 점검】\n'
          '· 크기 비교는 밑 구간부터\n'
          '· a>1 유지, 0<a<1 반전\n'
          '· 진수 조건과 교집합',
      '부등식은 밑을 보고 방향을 정한 뒤 진수 조건을 겹쳐.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final el45 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '이동 · 교점\n\n'
          'y=aˣ⁺ᵖ + q\n'
          'y=log_a(x−p)+q\n'
          '교점: 연립',
      '평행이동 후 점근선·절편 다시 읽기.\n'
          '교점은 대입·그래프로.',
    ),
    d(
      '【2. 왜 그런가】\n'
          'p,q 이동은 유리·무리와 동일 사고\n'
          '점근선도 함께 이동',
      '지수: 수평 점근 y=q\n'
          '로그: 수직 점근 x=p',
    ),
    '__DIAGRAM:hfn_exp__',
    d(
      '【3. 예제 · 점검】\n'
          'y=2ˣ⁻¹ +1 의\n'
          '점근선·(절편 감각)',
      '수평 y=1, 오른쪽으로 1·위로 1.\n'
          'x=1 → y=2.\n\n'
          '다음: 지수로그 실전 종합.\n'
          '「문제 시작」으로 연습!',
    ),
    d(
      '【5. 점근선도 함께 이동】\n'
          'y=2ˣ⁻¹+1\n'
          'y=log_2 (x+2)',
      'y=2ˣ⁻¹+1 은 y=2ˣ 를 오른쪽 1, 위 1.\n'
          '수평점근선은 y=1 이야.\n'
          'y=log_2 (x+2) 의 정의역은 x>−2,\n'
          '수직점근선은 x=−2 이야.\n'
          'y=2⁻ˣ 는 y=2ˣ 와 y축 대칭이야.',
    ),
    d(
      '【6. 점검】\n'
          '· 지수: 수평점근선 y=q\n'
          '· 로그: 수직점근선 x=p\n'
          '· 교점은 대입',
      '이동 뒤 점근선·정의역·교점을 다시 읽어.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static final el46 = <String>[
    d(
      '【1. 무엇을 보나】\n'
          '실전 종합\n\n'
          '· 조건(진수·밑)\n'
          '· 법칙·치환\n'
          '· 그래프 이동\n'
          '· 부등식 방향',
      '한 문제에 조건+계산+그래프가 섞여.\n'
          '지수=반복 곱, 로그=지수를 묻는 질문.',
    ),
    d(
      '【2. 왜 헷갈리나】\n'
          '조건 생략\n'
          '밑 구간에 따른 방향\n'
          '역함수 대칭 누락',
      '항상: 밑·진수 → 변형 → 검산.\n'
          '그래프면 점근선·절편·대칭.',
    ),
    d(
      '【3. 미니 루틴】\n'
          '방정식/부등식/그래프\n'
          '체크리스트',
      '① 밑·진수 조건\n'
          '② 밑 통일·성질\n'
          '③ 일대일/증가감소\n'
          '④ 대입 검산\n\n'
          '「문제 시작」으로 마무리 연습!',
    ),
    d(
      '【4. 한 줄】\n'
          '함수 줄기 전체 지도',
      '지수·로그의 식을 유리·무리로 옮길 때도\n'
          '점근선과 정의역을 다시 읽어.\n'
          '지수(반복 곱)·로그(질문)·역관계로 돌아가.\n'
          '막히면 의미 페이지로 돌아가기!',
    ),
    d(
      '【5. 실전에서 같이 보는 것】\n'
          '조건 → 변형 → 검증\n'
          '자리수 · 그래프',
      '실전에서는 밑·진수 조건을 적고 식을 변형한 뒤 검증해.\n'
          'log 2≈0.3010 이면 2¹⁰ 의 자리수는 4야.\n'
          '그래프는 점근선, 절편, 대칭을 함께 봐.',
    ),
    d(
      '【6. 점검】\n'
          '· 조건, 변형, 검증\n'
          '· 부등식 방향\n'
          '· 활용(증가·반감기)',
      '막히면 지수=반복 곱, 로그=지수를 묻는 질문으로 돌아가.\n'
          '「문제 시작」으로 연습!',
    ),
  ];
}
