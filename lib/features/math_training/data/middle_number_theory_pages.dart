import 'package:morpheusmath/features/math_training/data/middle_abs_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_divm_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_exp_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_mul_div_thin_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_mono_poly_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_poly_factor_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 중등 「수와 연산」 탭 개념 정리 — 좌 요점 / 우 설명.
///
/// 줄기: 사칙(정수·유리·무리) · 지수 · 약수배수·최대공약수·최소공배수 · 곱셈공식·인수분해
/// 덧셈·뺄셈: [MiddleAddSubTheoryPages] (상세·단계형)
class MiddleNumberTheoryPages {
  MiddleNumberTheoryPages._();

  static String d(String left, String right) =>
      DualPaneText.encode(left, right);

  static bool hasTheory(String levelId) {
    // 정수로 표현하기 (수와 연산 맨 앞)
    if (levelId.startsWith('M-INT-')) {
      final n = int.tryParse(levelId.split('-').last);
      return n != null && n >= 1 && n <= 1;
    }
    // 절댓값
    if (levelId.startsWith('M-ABS-')) {
      final n = int.tryParse(levelId.split('-').last);
      return n != null && n >= 1 && n <= 1;
    }
    // M-DIVM 을 M-DIV 보다 먼저 (접두어 충돌)
    if (levelId.startsWith('M-DIVM-')) {
      final n = int.tryParse(levelId.substring(7));
      // 10=구 자연수의 구분(→01) 호환 유지. 슬롯 공백 없음(01~09,11~29)
      return n != null && n >= 1 && n <= 29;
    }
    if (levelId.startsWith('M-ADD-')) {
      final n = int.tryParse(levelId.split('-').last);
      return n != null && n >= 1 && n <= 12;
    }
    if (levelId.startsWith('M-SUB-')) {
      final n = int.tryParse(levelId.split('-').last);
      return n != null && n >= 1 && n <= 11;
    }
    if (levelId.startsWith('M-MUL-') || levelId.startsWith('M-DIV-')) {
      final n = int.tryParse(levelId.split('-').last);
      return n != null && n >= 1 && n <= 12;
    }
    if (levelId.startsWith('M-EXP-')) {
      final n = int.tryParse(levelId.substring(6));
      return n != null && n >= 1 && n <= 12;
    }
    if (levelId.startsWith('M-MONO-') || levelId.startsWith('M-POLY-')) {
      if (MiddleMonoPolyTheoryPages.hasTheory(levelId)) return true;
    }
    if (levelId.startsWith('M-POLY-')) {
      final n = int.tryParse(levelId.substring(7));
      return n != null && n >= 12 && n <= 23;
    }
    return false;
  }

  static String headerTitle(String levelId) {
    if (levelId.startsWith('M-INT-')) {
      return '정수로 표현하기 · 기준 0과 방향';
    }
    if (levelId.startsWith('M-ABS-')) {
      return '절댓값 · 0에서의 거리';
    }
    if (levelId.startsWith('M-DIVM-')) {
      return switch (levelId) {
        'M-DIVM-01' || 'M-DIVM-10' => '약수·배수 · 자연수의 구분',
        'M-DIVM-02' => '약수·배수 · 소인수분해',
        'M-DIVM-03' => '약수·배수 · 약수의 뜻',
        'M-DIVM-04' => '약수·배수 · 배수의 뜻',
        'M-DIVM-05' => '약수·배수 · 약수 나열',
        'M-DIVM-06' => '약수·배수 · 약수의 개수',
        'M-DIVM-07' => '약수·배수 · 배수의 개수',
        'M-DIVM-08' => '약수·배수 · 구분',
        'M-DIVM-09' => '약수·배수 · 응용',
        'M-DIVM-11' => '최대공약수 · 공약수의 뜻',
        'M-DIVM-12' => '최대공약수 · 뜻',
        'M-DIVM-13' => '최대공약수 · 나열·개수',
        'M-DIVM-14' => '최대공약수 · 두 수',
        'M-DIVM-15' => '최대공약수 · 소인수분해',
        'M-DIVM-16' => '최대공약수 · 세 수',
        'M-DIVM-17' => '최대공약수 · 약분',
        'M-DIVM-18' => '최대공약수 · 응용',
        'M-DIVM-19' => '최대공약수 · 종합',
        'M-DIVM-20' => '최소공배수 · 공배수의 뜻',
        'M-DIVM-21' => '최소공배수 · 뜻',
        'M-DIVM-22' => '최소공배수 · 나열·개수',
        'M-DIVM-23' => '최소공배수 · 두 수',
        'M-DIVM-24' => '최소공배수 · 소인수분해',
        'M-DIVM-25' => '최소공배수 · 세 수',
        'M-DIVM-26' => '최소공배수 · 최대공약수·최소공배수 관계',
        'M-DIVM-27' => '최소공배수 · 통분',
        'M-DIVM-28' => '최소공배수 · 응용',
        'M-DIVM-29' => '최소공배수 · 종합',
        _ => '약수·배수',
      };
    }
    if (MiddleAddSubTheoryPages.isAddOrSub(levelId)) {
      return MiddleAddSubTheoryPages.headerTitle(levelId);
    }
    if (levelId.startsWith('M-MUL-')) {
      final n = int.tryParse(levelId.split('-').last) ?? 0;
      return '곱셈 · ${_arithTitle(n, '곱셈')}';
    }
    if (levelId.startsWith('M-DIV-')) {
      if (levelId == 'M-DIV-01') {
        return '나눗셈 · 괄호 2항 — 방향 먼저, 칸 수 나중';
      }
      if (levelId == 'M-DIV-02') {
        return '나눗셈 · 괄호 여러 항 — 왼쪽부터 차례로 계산하기';
      }
      if (levelId == 'M-DIV-03') {
        return '나눗셈 · 정수 2항 — 부호를 보고 바로 계산하기';
      }
      if (levelId == 'M-DIV-04') {
        return '나눗셈 · 정수 여러 항 — 왼쪽부터 빠르게 계산하기';
      }
      final n = int.tryParse(levelId.split('-').last) ?? 0;
      return '나눗셈 · ${_arithTitle(n, '나눗셈')}';
    }
    if (levelId.startsWith('M-EXP-')) {
      return switch (int.tryParse(levelId.substring(6))) {
        1 => '지수 · 거듭제곱의 뜻',
        2 => '지수 · 같은 밑의 곱',
        3 => '지수 · 같은 밑의 나눗셈',
        4 => '지수 · 거듭제곱의 거듭제곱',
        5 => '지수 · 곱의 거듭제곱',
        6 => '지수 · 지수 0',
        7 => '지수 · 한 문자 혼합',
        8 => '지수 · 계수 있는 법칙',
        9 => '지수 · 여러 문자',
        10 => '지수 · 부호와 여러 문자',
        11 => '지수 · 음수의 거듭제곱',
        12 => '지수 · 음수 지수',
        _ => '지수법칙',
      };
    }
    if (MiddleMonoPolyTheoryPages.hasTheory(levelId)) {
      return MiddleMonoPolyTheoryPages.headerTitle(levelId);
    }
    if (levelId.startsWith('M-POLY-')) {
      return switch (levelId) {
        'M-POLY-12' => '곱셈공식 · (a±b)²·합차',
        'M-POLY-18' => '곱셈공식 · (x+a)(x+b) 전개',
        'M-POLY-13' => '곱셈공식 · 활용 수 계산',
        'M-POLY-19' => '곱셈공식 · 활용 식 간단히',
        'M-POLY-23' => '곱셈공식 · 변형으로 식의 값 구하기',
        'M-POLY-20' => '곱셈공식 · 두 근 제곱 합·차',
        'M-POLY-14' => '인수분해 · 공통인수',
        'M-POLY-16' => '인수분해 · 완전제곱',
        'M-POLY-15' => '인수분해 · a²−b²',
        'M-POLY-17' => '인수분해 · 합과 곱',
        'M-POLY-21' => '인수분해 · ax²+bx+c',
        'M-POLY-22' => '인수분해 · 종합',
        _ => '곱셈공식·인수분해',
      };
    }
    return '수와 연산 — 개념 정리';
  }

  static String _arithTitle(int n, String op) => switch (n) {
    1 || 2 => '괄호 있는 $op',
    3 || 4 => '정수 $op',
    5 || 6 => '유리수 $op',
    7 => '무리수 혼합 $op',
    8 => '동류 무리수 $op',
    9 => '제곱 인수분해 후 $op',
    10 => '여러 무리수 $op',
    11 => '유리·무리 혼합 $op',
    12 => '순환소수와 분수',
    _ => op,
  };

  static List<String> pagesFor(String levelId) {
    if (levelId.startsWith('M-INT-')) {
      return _intExprPages();
    }
    if (levelId.startsWith('M-ABS-')) {
      return _absPages();
    }
    if (levelId.startsWith('M-DIVM-')) {
      return MiddleDivmTheoryPages.pagesFor(levelId);
    }
    if (MiddleAddSubTheoryPages.isAddOrSub(levelId)) {
      return MiddleAddSubTheoryPages.pagesFor(levelId);
    }
    if (levelId.startsWith('M-MUL-')) {
      return MiddleMulDivThinTheoryPages.pagesFor(levelId);
    }
    if (levelId.startsWith('M-DIV-')) {
      final n = int.tryParse(levelId.split('-').last) ?? 1;
      if (n == 1) return _div01Pages();
      if (n == 2) return _div02Pages();
      if (n == 3) return _div03Pages();
      if (n == 4) return _div04Pages();
      return MiddleMulDivThinTheoryPages.pagesFor(levelId);
    }
    if (levelId.startsWith('M-EXP-')) {
      return MiddleExpTheoryPages.pagesFor(levelId);
    }
    if (MiddleMonoPolyTheoryPages.hasTheory(levelId)) {
      return MiddleMonoPolyTheoryPages.pagesFor(levelId);
    }
    if (levelId.startsWith('M-POLY-')) {
      return MiddlePolyFactorTheoryPages.pagesFor(levelId);
    }
    return const [];
  }

  // ── 정수로 표현하기 (수와 연산 맨 앞 · M-INT-01) ────────
  // 절댓값(거리)·정수 덧셈(이동)과 같은 수직선 언어.
  // 부호 = 방향, 숫자 = 0에서 몇 칸. | | 기호는 다음 레벨.

  static List<String> _intExprPages() => [
    d(
      '【1. 정수는 수직선 위의 자리】\n'
          '양수: 0의 오른쪽\n'
          '음수: 0의 왼쪽\n'
          '0: 기준점\n'
          '한 줄: 정수 = 방향 + 0에서 몇 칸',
      '초등에서 쓰던 1, 2, 3은 모두 0의 오른쪽에 있습니다. 반대쪽(왼쪽)에도 수가 있고, 그것을 음수라고 합니다.\n'
          '+3과 −3은 방향만 다르고 0에서 떨어진 칸 수는 같습니다. 이 칸 수가 다음에 배울 절댓값입니다.',
    ),
    '__DIAGRAM:mint01_pos__',
    d(
      '【2. 기준을 정하면 부호가 정해진다】\n'
          '한쪽을 + 로 정하면 반대는 −\n'
          '먼저 0(기준)을 찾는다\n'
          '한 줄: 부호 = 방향, 숫자 = 거리',
      '높이·돈·이동은 모두 같은 약속입니다. 기준이 없으면 +와 −를 정할 수 없습니다.\n'
          '정수 덧셈에서는 이 부호가 이동 방향이 됩니다. 지금은 상황을 수직선의 한 점으로 나타내는 일만 합니다.',
    ),
    d(
      '【3. 위·아래 (해발·온도·층)】\n'
          '기준 0: 해수면 · 0 ℃ · 지상\n'
          '위·영상 → +\n'
          '  해발 5 m → +5,  영상 3 ℃ → +3\n'
          '아래·영하 → −\n'
          '  해저 4 m → −4,  영하 3 ℃ → −3\n'
          '  지하 2층 → −2\n'
          '한 줄: 위는 +, 아래는 −',
      '해발은 해수면보다 위이므로 양수, 해저는 아래이므로 음수입니다. 영하는 0 ℃보다 아래이므로 음수입니다.\n'
          '단위(m, ℃, 층)는 문장에 두고 답은 정수만 씁니다.',
    ),
    '__DIAGRAM:mint01_neg__',
    d(
      '【4. 이익·손해, 앞·뒤】\n'
          '본전 · 출발점 = 0\n'
          '이익 5000원 → +5000\n'
          '손해 2000원 → −2000\n'
          '앞으로 7 → +7\n'
          '뒤로 4 → −4\n'
          '한 줄: 같은 방향 +, 반대 방향 −',
      '손해를 그냥 2000이라고 쓰면 이익과 구별되지 않습니다. 반대 방향은 반드시 −를 붙입니다.\n'
          '앞을 양수로 약속하면 뒤는 음수입니다. 문제에 적힌 약속을 따릅니다.',
    ),
    d(
      '【5. 쓰는 순서】\n'
          '① 기준 0을 찾는다\n'
          '② + 방향을 정한다\n'
          '③ 반대면 −를 붙인다\n'
          '양수는 +를 생략해도 된다\n'
          '음수는 −를 빼면 안 된다',
      '해저 35 m → −35. 이익 12만원 → 120000 (또는 +120000). 뒤로 9걸음 → −9. 해수면 → 0.\n'
          '다음에 배울 절댓값은 이 수가 0에서 몇 칸인지를 묻습니다. 정수 덧셈은 그 자리에서 방향만큼 이동합니다.',
    ),
    d(
      '【6. 정리】\n'
          '정수 = 기준 0에서의 자리\n'
          '부호 = 방향\n'
          '숫자 = 0에서 떨어진 칸 수\n'
          '+4와 −4는 다른 수',
      '같은 칸 수라도 방향이 다르면 자리와 의미가 반대입니다. +4는 오른쪽 4칸, −4는 왼쪽 4칸입니다.\n'
          '다음: 절댓값의 뜻 — 0까지의 거리.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  // ── 절댓값 (M-ABS-01) ───────────────────────────────────
  // 방향(부호)과 크기(| |)를 분리해 이후 정수 연산의 공통 언어로 씀.

  // 개정 개념 1~6(문답 핵심·기억할 것)과 개념이해 문항은 middle_abs_theory_pages.dart.
  static List<String> _absPages() => MiddleAbsTheoryPages.pages();

  /// 나눗셈 · 괄호 2항 (M-DIV-01)
  static List<String> _div01Pages() => [
    d(
      '【1. 나눗셈은 몇 번 담기는가】\n'
          '(a) ÷ (b)\n'
          'a를 b의 크기만큼 몇 번 나누는가\n'
          '한 줄: 방향 먼저, 칸 수 나중',
      '덧셈·뺄셈은 수직선 위 이동입니다. 나눗셈은 “몇 번 담기는가”와 결과의 방향을 함께 봅니다. 괄호가 있어도 계산 순서는 그대로 왼쪽의 수를 오른쪽의 수로 나눕니다.',
    ),
    d(
      '【2. 결과의 부호】\n'
          '같은 부호 → +\n'
          '다른 부호 → −\n'
          '(+)÷(+) = +,  (−)÷(−) = +\n'
          '(+)÷(−) = −,  (−)÷(+) = −\n'
          '한 줄: 부호가 같으면 양수, 다르면 음수',
      '곱셈과 같은 방향 규칙입니다. 같은 방향으로 나누면 몇 배인지만 묻고 결과는 앞(+)입니다. 다른 방향이면 결과가 뒤(−)입니다.',
    ),
    d(
      '【3. 칸 수는 절댓값 나눗셈】\n'
          '|a| ÷ |b|\n'
          '이 레벨은 나누어떨어지는 정수\n'
          '한 줄: 크기는 자연수처럼 나눈다',
      '부호를 정한 뒤에는 절댓값만 나눕니다. 12÷4=3 이므로 12÷(−4)의 칸 수도 3입니다. 부호만 −를 붙입니다.',
    ),
    d(
      '【4. 예제】\n'
          '12÷(−4)=−3\n'
          '(−18)÷3=−6\n'
          '(−20)÷(−5)=4\n'
          '0÷(−7)=0\n'
          '한 줄: 0은 방향이 없다',
      '① 앞÷뒤 → 뒤, 12÷4=3 → −3.\n'
          '② 뒤÷앞 → 뒤, 18÷3=6 → −6.\n'
          '③ 뒤÷뒤 → 앞, 20÷5=4 → 4.\n'
          '④ 0은 방향이 없으므로 0입니다.',
    ),
    d(
      '【5. 검산 · 0으로 나누기】\n'
          '몫 × 나누는 수 = 처음 수\n'
          '나누는 수가 0이면 안 됨\n'
          '한 줄: 곱해서 처음 수가 되면 맞다',
      '12÷(−4)=−3이면 (−3)×(−4)=12이라 맞습니다. 0으로 나누는 나눗셈은 만들지 않습니다.',
    ),
    d(
      '【6. 정리 · 다음】\n'
          '① 부호(같으면 +, 다르면 −)\n'
          '② |a|÷|b|\n'
          '③ 부호를 붙인다\n'
          '다음: 괄호 있는 나눗셈 여러 항',
      '먼저 방향을 말하고, 그다음 칸 수만 나눕니다. 검산은 곱셈의 방향 규칙으로 확인합니다.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  /// 나눗셈 · 괄호 여러 항 (M-DIV-02)
  static List<String> _div02Pages() => [
    d(
      '【1. 여러 항의 나눗셈도 2항 계산의 반복】\n'
          '(−24)÷(−6)÷2\n'
          '먼저 (−24)÷(−6)=4\n'
          '이어서 4÷2=2\n'
          '한 줄: 여러 항 = 두 항을 왼쪽부터 반복',
      '나눗셈이 3~5항으로 늘어나도 새로운 부호 규칙이 생기는 것은 아닙니다. 앞에서 배운 두 정수의 나눗셈을 반복하면 됩니다.\n'
          '예를 들어 (−24)÷(−6)÷2는 먼저 (−24)÷(−6)=4를 계산하고, 이어서 4÷2=2를 계산합니다.',
    ),
    d(
      '【2. 나눗셈은 반드시 왼쪽부터 계산한다】\n'
          '24÷6÷2 = 4÷2 = 2\n'
          '24÷(6÷2) = 24÷3 = 8 (다른 답)\n'
          '(−48)÷(−6)÷(−2)=−4\n'
          '한 줄: 순서를 바꾸거나 마음대로 묶으면 안 된다',
      '덧셈과 달리 나눗셈은 계산 순서를 마음대로 바꾸거나 묶으면 안 됩니다.\n'
          '24÷6÷2는 왼쪽부터 24÷6=4, 4÷2=2입니다. 24÷(6÷2)로 묶으면 24÷3=8이 되어 전혀 다른 답이 됩니다.\n'
          '괄호가 각 정수의 부호를 나타내는 식에서는 왼쪽에서 오른쪽으로 차례로 나눕니다.',
    ),
    d(
      '【3. 매 단계마다 부호를 다시 확인한다】\n'
          '같은 부호 → 양수, 다른 부호 → 음수\n'
          '(−36)÷6÷(−2): −6 다음 3\n'
          '음수 짝수 개 → 양수\n'
          '음수 홀수 개 → 음수\n'
          '한 줄: 계산은 왼쪽부터, 부호는 매 단계',
      '두 수를 나눌 때마다 같은 부호이면 양수, 다른 부호이면 음수가 됩니다.\n'
          '(−36)÷6=−6, (−6)÷(−2)=3입니다. 처음부터 마지막 부호만 외우기보다 한 단계씩 계산하면 실수를 줄일 수 있습니다.\n'
          '또는 음수의 개수로 마지막 부호를 빠르게 확인할 수 있습니다. (−48)÷(−4)÷(−3)은 음수가 3개이므로 최종이 음수이고, 실제로 12÷(−3)=−4입니다.',
    ),
    d(
      '【4. 1과 −1이 나오면 빠르게 계산할 수 있다】\n'
          '÷1 → 값이 그대로\n'
          '÷(−1) → 부호만 반대\n'
          '(−8)÷1÷1=−8\n'
          '8÷(−1)=−8, (−8)÷(−1)=8\n'
          '12÷(−1)÷(−1)=12\n'
          '한 줄: ÷1은 그대로, ÷(−1)은 부호만 바꾼다',
      '1로 나누면 수의 값이 변하지 않습니다. 반대로 −1로 나누면 절댓값은 그대로이고 부호만 바뀝니다.\n'
          '따라서 12÷(−1)÷(−1)은 12에서 부호가 두 번 바뀌므로 다시 12가 됩니다.',
    ),
    d(
      '【5. 0이 포함되면 나누는 위치를 확인한다】\n'
          '0÷a=0  (a≠0)\n'
          'a÷0 은 계산할 수 없음\n'
          '0÷(−8)÷7÷(−5)=0\n'
          '12÷3÷0 → 계산 불가\n'
          '한 줄: 0을 나누는 것은 가능, 0으로 나누기는 불가',
      '0을 0이 아닌 수로 나누면 결과는 0입니다. 첫 계산에서 0÷(−8)=0이면 이후에도 0을 0이 아닌 수로 나누므로 계속 0입니다.\n'
          '하지만 나누는 수가 0이면 계산할 수 없습니다. 12÷3÷0은 마지막에 4÷0이 됩니다. 식에 0이 있으면 0이 나누어지는 수인지, 나누는 수인지 반드시 확인합니다.',
    ),
    d(
      '【6. 괄호 여러 항 나눗셈 정리】\n'
          '① 왼쪽 두 수부터 나눈다\n'
          '② 같은 부호인지 확인한다\n'
          '③ 절댓값끼리 나눈다\n'
          '④ 결과를 다음 수로 다시 나눈다\n'
          '(−72)÷(−6)÷3÷(−2)=−2\n'
          '한 줄: 왼쪽부터 하나씩 나누며 부호를 확인한다',
      '(−72)÷(−6)=12, 12÷3=4, 4÷(−2)=−2이므로 결과는 −2입니다.\n'
          '같은 부호 → 양수, 다른 부호 → 음수. 나눗셈 여러 항은 왼쪽부터. ÷1은 그대로, ÷(−1)은 부호만 반대로. 0÷a=0(a≠0), a÷0은 계산할 수 없습니다.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  /// 나눗셈 · 정수 2항 (M-DIV-03)
  static List<String> _div03Pages() => [
    d(
      '【1. 정수 나눗셈은 부호와 절댓값을 따로 본다】\n'
          '−24÷6=−4\n'
          '−24÷−6=4\n'
          '한 줄: 부호 먼저 결정 → 절댓값끼리 나누기',
      '정수 두 개를 나눌 때는 먼저 두 수의 부호를 보고 결과의 부호를 결정합니다. 그다음 절댓값끼리 자연수처럼 나누면 됩니다.\n'
          '예를 들어 −24÷6은 부호가 다르므로 음수이고 24÷6=4이므로 −24÷6=−4입니다. 반대로 −24÷−6은 부호가 같으므로 4입니다.',
    ),
    d(
      '【2. 같은 부호는 양수, 다른 부호는 음수】\n'
          '24÷6=4\n'
          '−24÷−6=4\n'
          '24÷−6=−4\n'
          '−24÷6=−4\n'
          '한 줄: 같은 부호 → +, 다른 부호 → −',
      '나눗셈의 부호 규칙은 곱셈과 같습니다. 두 수가 모두 양수이거나 모두 음수이면 결과는 양수입니다. 한 수는 양수이고 다른 수는 음수이면 결과는 음수입니다.\n'
          '숫자가 달라도 부호만 보면 결과가 양수인지 음수인지 먼저 판단할 수 있습니다.',
    ),
    d(
      '【3. 부호를 정한 뒤 숫자를 나눈다】\n'
          '−35÷5=−7\n'
          '42÷−6=−7\n'
          '−48÷−8=6\n'
          '① 두 수의 부호 확인\n'
          '② 결과의 부호 결정\n'
          '③ 절댓값끼리 나누기\n'
          '한 줄: 부호와 숫자 계산을 한꺼번에 하지 않는다',
      '부호를 판단했다면 나머지는 절댓값끼리 나누는 계산입니다. −35÷5는 부호가 달라 음수이고 35÷5=7이므로 −7입니다. 42÷−6도 부호가 달라 −7입니다. −48÷−8은 부호가 같아 6입니다.',
    ),
    d(
      '【4. 1, −1, 같은 수의 나눗셈】\n'
          '÷1 → 원래 수 그대로\n'
          '÷−1 → 부호만 반대\n'
          '8÷1=8,  −8÷1=−8\n'
          '8÷−1=−8,  −8÷−1=8\n'
          '7÷7=1,  −7÷7=−1\n'
          '한 줄: 절댓값이 같으면 몫은 1 또는 −1',
      '1로 나누면 원래 수가 그대로입니다. −1로 나누면 절댓값은 그대로이고 부호만 반대로 바뀝니다. 0이 아닌 같은 수끼리 나누면 절댓값의 몫이 1입니다. 부호가 같으면 1, 다르면 −1입니다.',
    ),
    d(
      '【5. 0이 있는 나눗셈】\n'
          '0÷5=0,  0÷−8=0\n'
          '5÷0, −7÷0 → 계산 불가\n'
          '한 줄: 0÷a=0 (a≠0) / a÷0은 불가',
      '0을 0이 아닌 수로 나누면 결과는 0입니다. 하지만 0으로 나누는 것은 불가능합니다. 나눗셈 a÷b에서 나누는 수 b는 0이 될 수 없습니다.',
    ),
    d(
      '【6. 정수 2항 나눗셈 정리】\n'
          '같은 부호 → 양수\n'
          '다른 부호 → 음수\n'
          '절댓값 → 자연수처럼 나눈다\n'
          '÷1 그대로, ÷−1 부호 반대\n'
          '−54÷9=−6,  −54÷−9=6\n'
          '한 줄: 두 부호를 먼저 비교하면 자연수처럼 계산한다',
      '0÷a=0(a≠0), a÷0은 계산할 수 없습니다. −54÷9는 부호가 달라 음수이고 54÷9=6이므로 −6입니다. 반대로 −54÷−9는 부호가 같아 6입니다.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  /// 나눗셈 · 정수 여러 항 (M-DIV-04)
  static List<String> _div04Pages() => [
    d(
      '【1. 여러 항도 2항 나눗셈의 반복】\n'
          '−36÷(−3)÷2\n'
          '먼저 −36÷(−3)=12\n'
          '이어서 12÷2=6\n'
          '한 줄: 왼쪽부터 두 수씩 차례로',
      '정수가 3~5개로 늘어나도 새로운 계산법이 필요한 것은 아닙니다. 앞에서 배운 두 정수의 나눗셈을 왼쪽부터 반복하면 됩니다.\n'
          '나눗셈은 덧셈처럼 항의 순서를 마음대로 바꾸어 계산할 수 없습니다.',
    ),
    d(
      '【2. 계산할 때마다 부호를 다시 결정한다】\n'
          '같은 부호 → 양수\n'
          '다른 부호 → 음수\n'
          '−48÷(−4)÷(−3)=−4\n'
          '한 줄: 한 번 나눌 때마다 부호 → 절댓값',
      '각 단계에서는 두 수의 부호를 확인한 뒤 절댓값끼리 나눕니다. −48÷(−4)=12이고, 12÷(−3)=−4입니다.\n'
          '첫 계산의 결과가 다음 계산의 첫 번째 수가 되므로, 중간값의 부호를 정확히 확인하는 것이 중요합니다.',
    ),
    d(
      '【3. 음수의 개수로 마지막 부호를 확인할 수 있다】\n'
          '음수 짝수 개 → 양수\n'
          '음수 홀수 개 → 음수\n'
          '−72÷(−6)÷3=4  (음수 2개)\n'
          '−72÷6÷(−3)÷(−2)=−2  (음수 3개)\n'
          '한 줄: 음수 개수는 마지막 부호를 빠르게 확인한다',
      '0이 없고 모든 나눗셈이 가능한 식에서는 음수가 몇 개인지 세어 최종 결과의 부호를 빠르게 확인할 수 있습니다.\n'
          '이 방법은 최종 부호를 확인하는 데 유용하지만, 숫자 계산은 여전히 왼쪽부터 해야 합니다.',
    ),
    d(
      '【4. 1과 −1은 빠르게 처리한다】\n'
          '÷1 → 값이 그대로\n'
          '÷(−1) → 부호만 반대\n'
          '12÷3÷1=4\n'
          '3÷(−1)÷(−1)=3\n'
          '한 줄: ÷1은 그대로, ÷(−1)은 부호만 바꾼다',
      '1로 나누면 값이 변하지 않습니다. −1로 나누면 절댓값은 그대로이고 부호만 바뀝니다. 8÷(−1)=−8, −8÷(−1)=8입니다.\n'
          '따라서 3÷(−1)÷(−1)은 3→−3→3으로 부호가 두 번 바뀌어 다시 3이 됩니다.',
    ),
    d(
      '【5. 0이 있으면 위치를 먼저 확인한다】\n'
          '0÷(−2)÷(−4)=0\n'
          '24÷3÷0 → 계산 불가\n'
          '한 줄: 0을 나누는 것은 가능, 0으로 나누기는 불가',
      '0이 첫 번째 수라면 뒤의 나누는 수들이 모두 0이 아닌 경우 결과는 계속 0입니다.\n'
          '24÷3÷0은 먼저 24÷3=8이 되고, 다음이 8÷0이므로 계산할 수 없습니다. 0이 나누어지는 수인지, 나누는 수인지 확인해야 합니다.',
    ),
    d(
      '【6. 정수 여러 항 나눗셈 정리】\n'
          '① 왼쪽 두 수부터\n'
          '② 부호 확인 → 절댓값 나눗셈\n'
          '③ 결과를 다음 수로 다시 나눈다\n'
          '−96÷(−8)÷(−3)÷2=−2\n'
          '한 줄: 왼쪽부터 계산하고, 음수 개수로 마지막 부호를 확인한다',
      '−96÷(−8)=12, 12÷(−3)=−4, −4÷2=−2이므로 결과는 −2입니다.\n'
          '순서를 바꾸지 않는다. 같은 부호 → 양수, 다른 부호 → 음수. ÷1은 그대로, ÷(−1)은 부호 반대. 0으로 나눔은 불가능합니다.\n'
          '「문제 시작」으로 연습!',
    ),
  ];
}
