import 'package:morpheusmath/l10n/app_localizations.dart';

/// 도형 스킬트리 가로 분기
enum GeometrySkillBranch {
  pointLinePlane,
  triangle,
  quadrilateral,
  circle,
  solid,
}

/// 트리 재편성 전에 저장된 중등 도형 레벨의 호환용 연결표.
///
/// 현재 트리에는 없는 ID를 다시 노출하지 않고, 가장 가까운 현행 단원으로
/// 열어 기존 학습 기록·오답 문항이 빈 문제 화면으로 끝나지 않게 합니다.
const middleGeometryLegacyLevelRedirects = <String, String>{
  'M-GEO-16': 'M-GEO-35', // 구 피타고라스 정리의 역
  'M-GEO-17': 'M-GEO-37', // 구 삼각비 정의
  'M-GEO-33': 'M-GEO-34', // 구 피타고라스 도입 → 현행 피타고라스1
};

String resolveMiddleGeometryLevelId(String levelId) =>
    middleGeometryLegacyLevelRedirects[levelId] ?? levelId;

class GeometrySkillTreeSection {
  const GeometrySkillTreeSection({
    required this.branch,
    required this.levelIds,
  });

  final GeometrySkillBranch branch;
  final List<String> levelIds;
}

extension GeometrySkillBranchL10n on GeometrySkillBranch {
  /// [forHighGeometry]: 고등 도형 탭일 때 명칭
  /// 공수2: 도형의 방정식 / (대수) 삼각함수
  String label(AppLocalizations l10n, {bool forHighGeometry = false}) =>
      switch (this) {
        GeometrySkillBranch.pointLinePlane =>
          forHighGeometry ? '도형의 방정식' : '점·선·면',
        GeometrySkillBranch.triangle => '삼각형',
        GeometrySkillBranch.quadrilateral => '사각형',
        GeometrySkillBranch.circle => forHighGeometry ? '삼각함수(대수)' : '원',
        GeometrySkillBranch.solid => '입체',
      };
}

// ── 중등 도형: 줄기별 교육 순서 (ID 유지, 표시 Lv는 1..N) ──

/// 점·선·면 / 기본도형·작도 Lv1~14
const middlePointLinePlaneLevelIds = <String>[
  'M-GEO-01', // 기본도형 Lv1 점·선·면과 기호
  'M-GEO-02', // 기본도형 Lv2 선분·반직선·직선
  'M-GEO-03', // 기본도형 Lv3 거리·중점·선분의 합
  'M-GEO-04', // 기본도형 Lv4 각·평각·직각·예각·둔각
  'M-GEO-05', // 기본도형 Lv5 맞꼭지각·동위각·엇각
  'M-GEO-06', // 기본도형 Lv6 수직과 최단거리
  'M-GEO-07', // 기본도형 Lv7 평면에서 점·두 직선
  'M-GEO-08', // 기본도형 Lv8 공간에서 두 직선·꼬인 위치
  'M-GEO-09', // 기본도형 Lv9 직선과 평면
  'M-GEO-10', // 기본도형 Lv10 두 평면·교선
  'M-GEO-11', // 기본도형 Lv11 평행선의 성질과 판정
  'M-GEO-12', // 기본도형 Lv12 작도의 뜻과 기본 작도
  'M-GEO-13', // 기본도형 Lv13 이등분 작도
  'M-GEO-14', // 기본도형 Lv14 삼각형 명칭과 작도
];

/// 삼각형 Lv1~28 (합동 → 이등변 → 외심·내심 → 피타고라스1 → 피타고라스2 → 삼각비 → 닮음)
/// 합동 4단원은 점·선·면 07~13과 충돌하지 않도록 M-GEO-58~61.
const middleTriangleLevelIds = <String>[
  'M-GEO-58', // 합동조건 구분
  'M-GEO-59', // 합동조건 완성
  'M-GEO-60', // 합동이 아닌 경우
  'M-GEO-61', // 직각삼각형의 합동
  'M-GEO-15', // 빗변·밑변·높이
  'M-GEO-18', // 같은 변과 같은 각
  'M-GEO-19', // 같은 각과 같은 변
  'M-GEO-20', // 꼭지각·밑각 계산
  'M-GEO-21', // 이등변삼각형 판단
  'M-GEO-22', // 외심과 수직이등분선
  'M-GEO-23', // 외심 위치
  'M-GEO-24', // 외심 거리 성질
  'M-GEO-25', // 직각삼각형의 외심
  'M-GEO-26', // 외심과 원주각 (외심·외접원의 연장 — 원 줄기로 이동하지 않음)
  'M-GEO-27', // 내심과 각의 이등분선
  'M-GEO-28', // 내심 거리 성질
  'M-GEO-29', // 내심 각 계산
  'M-GEO-30', // 무게중심
  'M-GEO-31', // 중선·중점연결
  'M-GEO-32', // 삼각형 넓이
  'M-GEO-34', // 피타고라스1 (자연수 길이)
  'M-GEO-35', // 피타고라스1 역
  'M-GEO-67', // 피타고라스2 (제곱근 길이)
  'M-GEO-36', // 피타고라스2 특수각
  'M-GEO-37', // 삼각비 대응변
  'M-GEO-38', // 삼각비 길이 계산
  'M-GEO-39', // 삼각형 닮음조건
  'M-GEO-40', // 닮음비 길이 계산
  'M-GEO-74', // 넓이비·부피비
  'M-GEO-75', // 평행선과 선분의 비
  'M-GEO-76', // 무게중심과 넓이
  'M-GEO-77', // 특수각의 삼각비
  'M-GEO-78', // 삼각비의 활용
  'M-GEO-81', // 외심과 내심 함께. 표시 번호는 뒤에 이어 붙인다.
  'M-GEO-82', // 피타고라스 심화 (Lv35, 앱 이식 전 잠금). 기존 번호를 밀지 않도록 뒤에 붙인다.
  'M-GEO-83', // 무게중심 심화 (Lv36, 앱 이식 전 잠금)
];

/// 사각형
const middleQuadrilateralLevelIds = <String>[
  'M-GEO-41',
  'M-GEO-42',
  'M-GEO-43',
  'M-GEO-44',
  'M-GEO-45',
  'M-GEO-46',
  'M-GEO-65',
  'M-GEO-73',
  'M-GEO-80',
];

/// 원
const middleCircleLevelIds = <String>[
  'M-GEO-47',
  'M-GEO-48',
  'M-GEO-49',
  'M-GEO-50',
  'M-GEO-51',
  'M-GEO-64',
  'M-GEO-66',
  'M-GEO-79',
];

/// 입체
const middleSolidLevelIds = <String>[
  'M-GEO-52',
  'M-GEO-53',
  'M-GEO-54',
  'M-GEO-55',
  'M-GEO-56',
  'M-GEO-57',
  'M-GEO-62',
  'M-GEO-63',
];

/// 개념별 원 줄 끝에 이어 보이는 중1 부채꼴 보강 레벨.
/// 기존 원 줄 순서(M-GEO-79까지)는 그대로 두고 뒤에 붙인다.
const middleCircleConceptExtraLevelIds = <String>[
  'M-GEO-69', // 부채꼴 중심각의 성질
  'M-GEO-70', // 색칠한 부분
];

/// 개념별 입체 줄 끝에 이어 보이는 중1 입체 보강 레벨.
const middleSolidConceptExtraLevelIds = <String>[
  'M-GEO-68', // 다면체의 구성
  'M-GEO-71', // 원뿔 전개도·원뿔대
  'M-GEO-72', // 구와 원기둥
];

/// 중등 도형 줄기 안 표시 레벨 (1부터). 없으면 null.
int? middleGeometryDisplayLevel(String levelId) {
  for (final order in [
    middlePointLinePlaneLevelIds,
    middleTriangleLevelIds,
    middleQuadrilateralLevelIds,
    middleCircleLevelIds,
    middleSolidLevelIds,
  ]) {
    final idx = order.indexOf(levelId);
    if (idx >= 0) return idx + 1;
  }
  final circleExtra = middleCircleConceptExtraLevelIds.indexOf(levelId);
  if (circleExtra >= 0) return middleCircleLevelIds.length + circleExtra + 1;
  final solidExtra = middleSolidConceptExtraLevelIds.indexOf(levelId);
  if (solidExtra >= 0) return middleSolidLevelIds.length + solidExtra + 1;
  return null;
}

/// 초등 도형 — 줄기 4개(삼각형·사각형·원·겉넓이·입체)
/// + 각(E-ANG) · 시간·단위(E-TIME/E-UNIT) 교육과정 결손 보강
const elementaryGeometrySkillTreeSections = [
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.pointLinePlane,
    levelIds: ['E-SHP-01', 'E-CMP-01'],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.triangle,
    levelIds: [
      // 각·각도 (3~4학년 도형의 기초)
      'E-ANG-01',
      'E-ANG-02',
      'E-ANG-03',
      'E-ANG-04',
      'E-ANG-05',
      'E-GEO-01',
      'E-GEO-02',
      'E-GEO-03',
      'E-GEO-11',
      'E-GEO-12',
      'E-GEO-13',
      'E-GEO-14',
      'E-GEO-15',
      'E-GEO-16',
      'E-TRM-01',
      'E-TRM-02',
      'E-TRM-03',
      'E-TRM-04',
      'E-TRM-05',
      'E-TRM-06',
      'E-TRM-07',
      'E-TRM-08',
      'E-TRM-09',
      'E-TRM-10',
      'E-SYM-01',
      'E-SYM-02',
      'E-SYM-03',
    ],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.quadrilateral,
    levelIds: [
      'E-QUAD-01',
      'E-QUAD-02',
      'E-QUAD-03',
      'E-QUAD-04',
      'E-QUAD-05',
      'E-QUAD-06',
      'E-QUAD-07',
      'E-QUAD-08',
      'E-QUAD-09',
      'E-QUAD-10',
      'E-QUAD-11',
      'E-QUAD-12',
      'E-QUAD-13',
      'E-QUAD-14',
      'E-QUAD-15',
    ],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.circle,
    levelIds: [
      'E-CIR-01',
      'E-CIR-02',
      'E-CIR-03',
      'E-CIR-04',
      'E-CIR-05',
      'E-CIR-06',
      'E-CIR-07',
      'E-CIR-08',
      'E-CIR-09',
      'E-CIR-10',
      'E-CIR-11',
    ],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.solid,
    levelIds: [
      // 시간·단위 측정 (도형과 측정 영역)
      'E-TIME-01',
      'E-TIME-02',
      'E-TIME-03',
      'E-TIME-04',
      'E-TIME-05',
      'E-UNIT-01',
      'E-UNIT-02',
      'E-UNIT-03',
      'E-UNIT-04',
      'E-UNIT-05',
      'E-UNIT-06',
      'E-SOL-01',
      'E-SOL-02',
      'E-SOL-03',
      'E-SOL-05',
      'E-SOL-06',
      'E-SOL-07',
      'E-SOL-09',
      'E-SOL-10',
      'E-SOL-11',
      'E-SOL-12',
      'E-SOL-13',
      'E-SOL-14',
      'E-SOL-15',
      'E-SOL-16',
      'E-SOL-17',
      'E-SOL-18',
      // 중1 미리보기(심화): 기존 ID는 유지하고 초등 줄의 끝에 둔다.
      'E-GEO-04',
      'E-GEO-05',
      'E-GEO-06',
      'E-GEO-07',
      'E-GEO-08',
      'E-GEO-09',
      'E-GEO-10',
      'E-SOL-04',
      'E-SOL-08',
    ],
  ),
];

/// 중등 도형 — 점·선·면 → 삼각형 → 사각형 → 원 → 입체
const geometrySkillTreeSections = [
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.pointLinePlane,
    levelIds: [...middlePointLinePlaneLevelIds],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.triangle,
    levelIds: [...middleTriangleLevelIds],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.quadrilateral,
    levelIds: [...middleQuadrilateralLevelIds],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.circle,
    levelIds: [...middleCircleLevelIds, ...middleCircleConceptExtraLevelIds],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.solid,
    levelIds: [...middleSolidLevelIds, ...middleSolidConceptExtraLevelIds],
  ),
];

/// 고등 도형 — 2022 공통수학2 「도형의 방정식」 + (대수) 삼각함수
///
/// 도형의 방정식 줄기 (v5 학생이해본):
///   거리와 위치 → 중점·내분·외분·무게중심 → 직선 기본형 → 원(접선 뒤 두 원) → 이동
/// 삼각함수 줄기: 호도법·그래프·방정식 (공수2 아님, 대수)
const highGeometrySkillTreeSections = [
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.pointLinePlane,
    levelIds: [
      // 거리와 위치
      'H-GEO-22', 'H-GEO-23', 'H-GEO-24', 'H-GEO-25', 'H-GEO-26', 'H-GEO-27',
      // 분점과 중심: 중점 → 내분1 → 내분2 → 외분 → 무게중심 → 파푸스 → 넓이
      'H-GEO-32', 'H-GEO-33',
      'H-GEO-66', 'H-GEO-28', 'H-GEO-29',
      'H-GEO-30', 'H-GEO-31',
      'H-GEO-34', 'H-GEO-35',
      'H-GEO-38',
      'H-GEO-71',
      // 직선: 점기울기 → 두 점 → 일반형 → 수직 → 교점 → 거리
      'H-GEO-55', 'H-GEO-56', 'H-GEO-57',
      'H-GEO-36', 'H-GEO-37',
      'H-GEO-58', 'H-GEO-59',
      'H-GEO-39',
      // 원: 표준형 → 접선 → 두 원
      'H-GEO-40', 'H-GEO-41', 'H-GEO-42', 'H-GEO-43', 'H-GEO-44',
      'H-GEO-45', 'H-GEO-49', 'H-GEO-72',
      'H-GEO-46', 'H-GEO-47', 'H-GEO-48',
      'H-GEO-73', 'H-GEO-74',
      // 이동
      'H-GEO-50', 'H-GEO-51', 'H-GEO-60',
    ],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.circle,
    levelIds: [
      'H-GEO-01', // 호도법
      // 일반각: 동격 → 사분면 → 사분면2 → 다른 각 → θ·nθ 응용(범위·대칭)
      'H-GEO-61', 'H-GEO-62', 'H-GEO-63', 'H-GEO-64', 'H-GEO-65',
      'H-GEO-02', // 부채꼴 호·넓이
      'H-GEO-03', // 삼각형 1/2 ab sinC
      'H-GEO-04', 'H-GEO-05',
      'H-GEO-53', // 상호관계·특수각
      // 덧셈정리·배각·합성(H-GEO-67~69)은 미적분 탭 「삼각함수의 덧셈정리」로 이동
      'H-GEO-06', 'H-GEO-07', 'H-GEO-08', 'H-GEO-09', 'H-GEO-10', 'H-GEO-11',
      'H-GEO-12', 'H-GEO-13', 'H-GEO-14', 'H-GEO-15', 'H-GEO-16', 'H-GEO-17',
      'H-GEO-18', 'H-GEO-19', 'H-GEO-20', 'H-GEO-21',
      'H-GEO-54', // 삼각방정식
      'H-GEO-70', // 삼각부등식
      'H-GEO-52', // 주기함수
    ],
  ),
];

/// 고등 도형 줄기 안 표시 레벨 (1부터). 없으면 null.
int? highGeometryDisplayLevel(String levelId) {
  for (final section in highGeometrySkillTreeSections) {
    final idx = section.levelIds.indexOf(levelId);
    if (idx >= 0) return idx + 1;
  }
  return null;
}
