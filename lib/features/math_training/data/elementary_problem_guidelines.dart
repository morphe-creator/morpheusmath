/// 초등 연산훈련소 — 문제 생성 품질 가이드라인
///
/// 세분화된 스킬트리(소수·분수·E-* 레벨)에 적용하는 공통 원칙.
/// 새 레벨·생성기 추가 시 이 파일의 상수와 헬퍼를 따릅니다.
///
/// ## 1. 변형 수
/// - 레벨당 **질문 스타일 ≥ [minQuestionStyles]** (식, □, 문장제, 개념 설명 등)
/// - 스타일 × 파라미터 스윕으로 **설계 변형 ≥ [minDesignedVariants]**
/// - `tool/audit_elementary_operation_variants.dart`에 등록·검증
///
/// ## 2. 중복 방지
/// - 한 세션에서 **연속 동일 문장** 금지 ([maxDuplicateRetries]회 재시도)
/// - 문제 생성 시 같은 템플릿의 숫자만 조금 바꾸는 반복을 피하고,
///   가능한 한 서로 다른 문제 유형·질문 관점·파라미터 구조가 섞이도록 검토합니다.
///
/// ## 3. 문장·답 형식
/// - 문장제: [wordContextCount]종 이상 맥락, 단위 일관
/// - □ 문제: 빈칸은 **정답 1개**만 (답 문자열과 일치)
/// - explanation: 계산 한 줄 + 결과 (왜? 한 문장 권장)
/// - 분수: 레벨 요구에 맞게 약분/통분 명시
/// - 소수: 자릿수 맞춤, [formatDecimal] 사용
///
/// ## 3-1. 정답 형식 (주관식 우선)
/// - **기본은 주관식**(숫자·부등호·식 문자열 직접 입력).
/// - **객관식은 예외**: 필기 입력·버튼 터치로 답하기 곤란할 때만 (도형 터치, OX, 복잡한 기호 선택 등).
/// - **도형·그래프 배치**: **주관식 → 항상 문제 아래** (그래프 탭 중복 없음).
///   객관식 → 정답 입력란(오른쪽 그래프 탭) 쪽. (구현: `_showGeometryDiagramOnLeft`)
///
/// ## 3-2. 정답 입력 호환성
/// - 정답 문자열은 실제 입력기가 제공하는 키로만 입력 가능해야 합니다.
/// - 단위(cm, 원, 개, 조각, L, 명 등)는 문제·해설에 쓰고 정답에는 넣지 않습니다.
/// - 분수 정답은 `3/4`처럼 `/` 입력 기준으로 작성합니다.
/// - 객관식 정답은 보기 번호(`1`~`4` 등)만 저장하고, 보기는 중복되지 않게 합니다.
/// - 문자 정답은 지원 키(`a`, `b`, `x`, `y`, `i`) 범위에서만 사용합니다.
/// - 자세한 공통 규칙은 `docs/math_problem_authoring_guidelines.md`를 따릅니다.
///
/// ## 4. 난이도
/// - 레벨 타이틀·스킬 목표와 일치 (선행 레벨 내용 반복 금지)
/// - 시각 레벨(E-ADD-25 등): 수식은 동일, 질문 문구만 다양화 가능
///
/// ## 5. 초등 도형 스킬트리 — 줄기(trunk)와 잎(leaf)
/// 큰 문제 영역은 **줄기**, 세부 문제 유형은 **잎**으로 부릅니다.
///
/// | 줄기 | 잎 ID 접두 | 생성기 | 내용 |
/// |------|-----------|--------|------|
/// | 삼각형·기본 도형 개념 | E-GEO, E-TRI | foundation / middleGeometry | 개념·성질(E-GEO-01~16), 분류(E-TRI-01~08) |
/// | 삼각형 측정 | E-TRM | elementaryGeometry | 둘레·넓이·역산·문장제 (E-TRM-01~10) |
/// | 사각형 | E-QUAD | elementaryGeometry / concept | 둘레·넓이·역산·문장제·분류 (E-QUAD-01~15) |
/// | 원 | E-CIR | elementaryGeometry / concept | 둘레·넓이·역산·문장제·원주율의 뜻 (E-CIR-01~11) |
/// | 겉넓이·입체 | E-SOL | elementaryGeometry / concept | 부피→겉넓이→역산→구성요소·단위 (E-SOL-01~18) |
/// | 어림·범위 | E-RND | curriculumGap | 이상·이하·초과·미만, 올림·버림·반올림 |
/// | 사칙 혼합 | E-MIX | curriculumGap | ×÷ 우선·괄호·문장제 |
/// | 시각·시간 | E-TIME | curriculumGap | 시·분·초 환산, 시각 계산 |
/// | 측정 단위 | E-UNIT | curriculumGap | 길이·들이·무게 환산·연산 |
/// | 각·각도 | E-ANG | curriculumGap | 예각·직각·둔각, 내각의 합, 수직·평행 |
/// | 자료·가능성 | E-DATA | curriculumGap | 표·막대·꺾은선·평균·가능성 |
///
/// **폐기 ID**: `E-DOH-*`는 `E-QUAD`/`E-TRM`/`E-CIR`/`E-SOL`로 대체되었습니다. 새 코드·라우팅에 추가하지 않습니다.
///
/// ### 잎 작성 원칙 (도형 측정 E-QUAD/E-TRM/E-CIR/E-SOL)
/// - **geometryExtras** 다이어그램 권장 (평면: 변·높이 라벨, 원: 반지름/지름)
/// - 주관식 도형 문제의 다이어그램은 원칙적으로 문제 아래쪽에 표시하고,
///   객관식 도형 문제의 다이어그램은 정답 입력 영역 쪽에 표시합니다.
/// - 답은 **숫자만** 서술형 (단위는 문제·해설에 표기, 정답 문자열과 일치)
/// - 역산 잎: 빠진 변·높이·반지름 등 **한 가지**만 묻기
/// - 문장제 잎: [wordContextCount]종 이상 맥락, **도형과 맥락 일치** (캔→원기둥, 상자→직육면체)
/// - 선행 잎과 중복 금지 (예: E-TRM 둘레 잎에서 E-GEO 내각의 합 반복 X)
/// - E-CIR: 원주율이 3.14이면 **객관식**, 3이면 **주관식**으로 제시합니다.
///   원주율을 문제에 명시하고, 반올림 없이 정확히 계산한 답을 사용합니다.
/// - E-TRM/E-QUAD 삼각형·사다리꼴 넓이: ÷2 결과를 반올림하지 않음 ([formatHalfOf] — 정수·.5 소수 정확값)
/// - 분수 넓이 객관식: 보기 2행×2열 그리드 ([multipleChoiceGridLayout])
///
/// ### E-SOL(겉넓이·입체) 추가 원칙
/// - 오답 보기: 흔한 실수 반영 (한 면만 곱하기, 부피·겉넓이 혼동, π 생략 등)
/// - 원기둥: 원주율≈3.14, 역산 문제는 검증된 (r,h) 조합만 사용
/// - E-SOL-05: 정육면체·직육면체·원기둥 높이 역산 혼합
/// - E-SOL-09: 겉넓이→변 / 한 면→변 / 직육면체 높이 역산 혼합
/// - E-SOL-10~12: 정육면체·직육면체·원기둥 맥락 분리
///
/// ## 6. 스킬트리 levelIds 목록 (컴파일 규칙)
/// - `for` 루프·`padLeft`·함수 호출로 만든 ID 목록은 **`const` 불가** → `final ... = <String>[...]` 사용
///   (`equation_skill_tree.dart`의 `_middleExpressionCalcIds` 패턴)
/// - 리터럴만 있는 섹션은 `const EquationSkillTreeSection(...)` 가능
/// - 런타임 목록을 참조하는 섹션은 `final` 배열 안에 비-const `EquationSkillTreeSection`으로 배치
/// - `const` 목록에 `final` 변수를 넣으면 `List<dynamic>` 오류가 납니다 — 섹션 전체를 `final`로 선언
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// 초등 분수 문제에 보이는 분모(피연산자·통분 공통분모·답)의 최댓값.
/// 예외: 소수·백분율을 분수로 바꾸는 풀이의 자릿값 분모(10, 100)는 풀이에만 허용.
const int maxElementaryDenominator = 20;

class ElementaryProblemGuidelines {
  ElementaryProblemGuidelines._();

  /// 세분화 레벨 최소 질문 유형 수
  static const int minQuestionStyles = 10;

  /// audit 등록 최소 설계 변형 수
  static const int minDesignedVariants = 50;

  /// 연속 중복 회피 최대 재시도
  static const int maxDuplicateRetries = 50;

  /// 문장제 최소 맥락 종류
  static const int wordContextCount = 8;

  static const fractionWordContexts = [
    ('피자', '조각', '먹'),
    ('케이크', '조각', '나누'),
    ('사과', '개', '모으'),
    ('물', 'L', '따르'),
    ('리본', 'm', '쓰'),
    ('색종이', '장', '쓰'),
    ('초콜릿', '개', '나누'),
    ('주스', 'L', '마시'),
  ];

  /// 분수 문장제 — 한 판(통·장)을 1로 보는 맥락: (물건, 세는 말, 한 일)
  static const fractionWholeContexts = [
    ('피자', '판', '먹었습니다'),
    ('케이크', '판', '먹었습니다'),
    ('수박', '통', '먹었습니다'),
    ('색종이', '장', '썼습니다'),
  ];

  /// 분수 문장제 — 양을 재는 맥락: (물건, 단위, 한 일). 단위는 수 뒤에 띄어 씀 (예: 8/7 L)
  static const fractionMeasureContexts = [
    ('우유', 'L', '마셨습니다'),
    ('주스', 'L', '마셨습니다'),
    ('물', 'L', '썼습니다'),
    ('리본', 'm', '썼습니다'),
    ('철사', 'm', '썼습니다'),
    ('밀가루', 'kg', '썼습니다'),
  ];

  /// 분수 덧셈 문장제. [wholeOk] (합이 1 이하)이면 '한 판의 몇 분의 몇' 맥락도 씁니다.
  /// 예: `피자 한 판의 2/7과 3/7을 먹었습니다. 모두 합하면 한 판의 몇 분의 몇인가요?`
  static String fractionAddSentence(
    Random r,
    String f1,
    String f2, {
    required bool wholeOk,
  }) {
    if (wholeOk && r.nextBool()) {
      final (item, unit, did) =
          fractionWholeContexts[r.nextInt(fractionWholeContexts.length)];
      return '$item 한 $unit의 ${gwaWa(f1)} ${eulReul(f2)} $did. '
          '모두 합하면 한 $unit의 몇 분의 몇인가요?';
    }
    final (item, unit, _) =
        fractionMeasureContexts[r.nextInt(fractionMeasureContexts.length)];
    return '$item ${gwaWa('$f1 $unit')} ${eulReul('$f2 $unit')} 합하면 '
        '모두 몇 $unit인가요?';
  }

  /// 분수 뺄셈 문장제. [wholeOk] (처음 양이 1 이하)이면 '한 판의 몇 분의 몇' 맥락도 씁니다.
  /// 예: `피자 한 판의 5/7가 남아 있었는데 1/7을 먹었습니다. 남은 피자는 한 판의 몇 분의 몇인가요?`
  static String fractionSubSentence(
    Random r,
    String f1,
    String f2, {
    required bool wholeOk,
  }) {
    if (wholeOk && r.nextBool()) {
      final (item, unit, did) =
          fractionWholeContexts[r.nextInt(fractionWholeContexts.length)];
      return '$item 한 $unit의 ${iGa(f1)} 남아 있었는데 ${eulReul(f2)} $did. '
          '남은 ${eunNeun(item)} 한 $unit의 몇 분의 몇인가요?';
    }
    final (item, unit, did) =
        fractionMeasureContexts[r.nextInt(fractionMeasureContexts.length)];
    return '$item $f1 $unit 중에서 ${eulReul('$f2 $unit')} $did. '
        '남은 ${eunNeun(item)} 몇 $unit인가요?';
  }

  static const integerWordContexts = [
    ('연필', '자루'),
    ('사탕', '개'),
    ('스티커', '장'),
    ('구슬', '개'),
    ('책', '권'),
    ('우유', '팩'),
    ('공', '개'),
    ('종이컵', '개'),
  ];

  /// 초등 도형 — 평면 측정 문장제 맥락
  static const geometryWordContexts = [
    '화단',
    '운동장',
    '바닥',
    '벽지',
    '종이',
    '천',
    '땅',
    '연못',
  ];

  /// 초등 도형 — 입체·겉넓이 문장제 맥락
  static const solidWordContexts = [
    '상자',
    '수조',
    '책상 서랍',
    '아이스박스',
    '벽돌',
    '주사위 모양 블록',
    '음료 캔',
    '화분',
  ];

  static String pickGeometryContext(Random r) =>
      geometryWordContexts[r.nextInt(geometryWordContexts.length)];

  static String pickSolidContext(Random r) =>
      solidWordContexts[r.nextInt(solidWordContexts.length)];

  static int pickStyle(Random r, {int count = minQuestionStyles}) =>
      r.nextInt(count);

  static (String, String, String) pickFractionContext(Random r) =>
      fractionWordContexts[r.nextInt(fractionWordContexts.length)];

  static (String, String) pickIntegerContext(Random r) =>
      integerWordContexts[r.nextInt(integerWordContexts.length)];

  static String decStr(double v, int places) => formatDecimal(v, places);
}
