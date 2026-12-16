import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';

/// 스킬 트리 노드가 대응하는 교육과정 위치 (터치 시 팝업).
///
/// 2022 개정 교육과정 기준의 **대략적** 대응입니다.
/// 학교·출판사 교과서 단원 번호는 다를 수 있어 안내 문구로 씁니다.
///
/// 2022 개정 고등 수학 편제(2026-12-11 정리):
/// - 공통수학1: 다항식 · 방정식과 부등식(복소수 포함) · 경우의 수(합·곱의 법칙, 순열과 조합) · 행렬(덧셈 · 뺄셈 · 실수배 · 곱셈)
/// - 공통수학2: 도형의 방정식 · 집합과 명제 · 함수와 그래프(함수, 유리함수와 무리함수)
/// - 대수: 지수함수와 로그함수 · 삼각함수 · 수열 / 미적분Ⅰ · 미적분Ⅱ · 확률과 통계는 각 과목명으로 쓴다.
class CurriculumPlacement {
  const CurriculumPlacement({
    required this.course,
    required this.unit,
    this.topic,
    this.note,
    this.legacyCourse,
  });

  /// 예: 중1 수학, 공통수학1, 미적분Ⅰ, 확률과 통계
  final String course;

  /// 대단원·중단원 요약
  final String unit;

  /// 소주제 (선택)
  final String? topic;

  /// 추가 안내 (선택 과목, 2022 비고 등)
  final String? note;

  /// 2015 개정 교육과정에서 대응하는 과목명. 현재 기준 배지에는 노출하지 않는다.
  final String? legacyCourse;

  String get titleLine => course;

  String get bodyLine {
    final buf = StringBuffer(unit);
    if (topic != null && topic!.trim().isNotEmpty) {
      buf.write('\n· $topic');
    }
    if (note != null && note!.trim().isNotEmpty) {
      buf.write('\n\n$note');
    }
    if (legacyCourse != null && legacyCourse!.trim().isNotEmpty) {
      buf.write('\n\n2015 개정 대응: $legacyCourse');
    }
    return buf.toString();
  }

  /// 한 줄 요약 (배지용)
  String get badgeLabel {
    final t = topic;
    if (t != null && t.isNotEmpty) {
      return '$course · $unit ($t)';
    }
    return '$course · $unit';
  }
}

/// [levelId] → 교육과정 위치. 없으면 null.
CurriculumPlacement? curriculumPlacementFor(String levelId) {
  final placementId = findSkillLevel(levelId)?.advancedOf ?? levelId;
  final explicit = _explicit[placementId];
  if (explicit != null) return explicit;
  return _fromPrefix(placementId);
}

// ── 명시 매핑 (신규·예외) ────────────────────────────────────

const _explicit = <String, CurriculumPlacement>{
  // 행렬은 2022 개정 공통수학1 4단원으로 돌아왔지만 연산(덧셈 · 뺄셈 · 실수배 · 곱셈)까지만 다룬다.
  // 역행렬로 연립방정식을 푸는 유형은 범위 밖 심화임을 학습 화면에 알린다.
  'H-EQ-04': CurriculumPlacement(
    course: '공통수학1 · 교육과정 밖 심화',
    unit: '행렬 · 행렬로 푸는 연립방정식',
    note: '2022 개정 공통수학1 행렬은 덧셈 · 뺄셈 · 실수배 · 곱셈(2 × 2 이하)까지 다뤄요. 역행렬로 연립방정식을 푸는 건 범위 밖 심화예요.',
  ),
  // 삼각 빈출 보강
  'H-GEO-67': CurriculumPlacement(
    course: '미적분Ⅱ',
    unit: '삼각함수의 덧셈정리',
    topic: '덧셈정리',
    note: '내신 빈출. 배각·반각의 기초.',
  ),
  'H-GEO-68': CurriculumPlacement(
    course: '미적분Ⅱ',
    unit: '삼각함수의 덧셈정리',
    topic: '배각·반각 공식',
  ),
  'H-GEO-69': CurriculumPlacement(
    course: '미적분Ⅱ',
    unit: '삼각함수의 덧셈정리',
    topic: 'asinθ+bcosθ 합성 · 최대·최소',
    note: '모의·내신 초빈출 유형.',
  ),
  'H-GEO-70': CurriculumPlacement(
    course: '대수',
    unit: '삼각함수',
    topic: '삼각함수 부등식',
  ),
  'H-GEO-71': CurriculumPlacement(
    course: '공통수학2',
    unit: '도형의 방정식 · 평면좌표',
    topic: '좌표평면에서 삼각형의 넓이',
  ),
  'H-GEO-72': CurriculumPlacement(
    course: '공통수학2',
    unit: '도형의 방정식 · 원',
    topic: '접선의 길이',
  ),
  'H-GEO-73': CurriculumPlacement(
    course: '공통수학2',
    unit: '도형의 방정식 · 원',
    topic: '두 원의 공통접선',
  ),
  'H-GEO-74': CurriculumPlacement(
    course: '공통수학2',
    unit: '도형의 방정식 · 원',
    topic: '현의 방정식',
  ),
  // 수열
  'SEQ-26': CurriculumPlacement(course: '대수', unit: '수열', topic: '점화식'),
  'SEQ-27': CurriculumPlacement(
    course: '대수',
    unit: '수열',
    topic: '수학적 귀납법',
  ),
};

// ── 접두사 규칙 ─────────────────────────────────────────────

int? _idNum(String id, String prefix) {
  if (!id.startsWith(prefix)) return null;
  return int.tryParse(id.substring(prefix.length));
}

/// `H-EQ-04-H3`처럼 뒤에 꼬리가 붙어도 앞 번호만 읽는다. 없으면 0.
int _leadNum(String id, String prefix) {
  if (!id.startsWith(prefix)) return 0;
  final m = RegExp(r'^\d+').firstMatch(id.substring(prefix.length));
  return m == null ? 0 : int.parse(m.group(0)!);
}

bool _idNumIn(String id, String prefix, int lo, int hi) {
  final n = _idNum(id, prefix);
  return n != null && n >= lo && n <= hi;
}

/// 초등 수와 연산 학년군 라벨. 해당 없으면 null.
CurriculumPlacement? _elementaryOpsPlacement(String id) {
  const unit = '수와 연산';
  const g12 = '초등 수학 (1~2학년군)';
  const g34 = '초등 수학 (3~4학년군)';
  const g56 = '초등 수학 (5~6학년군)';
  const ext = '초등 수학 (심화 · 구구단 확장)';
  if (id == 'add_01' ||
      id == 'add_02' ||
      id == 'sub_01' ||
      id == 'sub_02' ||
      _idNumIn(id, 'add_', 4, 10) ||
      _idNumIn(id, 'sub_', 3, 10) ||
      _idNumIn(id, 'mul_', 2, 9) ||
      id.startsWith('E-ADD-25') ||
      id.startsWith('E-ADD-26') ||
      id.startsWith('E-ADD-27') ||
      id.startsWith('E-ADD-28') ||
      id.startsWith('E-SUB-21') ||
      id.startsWith('E-SUB-22') ||
      id.startsWith('E-SUB-23')) {
    return const CurriculumPlacement(
      course: g12,
      unit: unit,
      topic: '자연수의 덧셈·뺄셈·곱셈',
    );
  }
  if (id.startsWith('div_adv_') ||
      _idNumIn(id, 'div_', 2, 9) ||
      _idNumIn(id, 'add_', 11, 17) ||
      _idNumIn(id, 'sub_', 11, 17) ||
      id == 'E-ADD-20' ||
      id == 'E-SUB-20' ||
      id == 'E-ADD-21' ||
      id == 'E-ADD-22' ||
      id == 'E-ADD-23' ||
      id == 'E-ADD-24' ||
      id == 'E-MUL-10' ||
      id == 'E-DIV-10') {
    return const CurriculumPlacement(
      course: g34,
      unit: unit,
      topic: '자연수·소수의 사칙연산',
    );
  }
  if (id == 'E-MUL-11' || id == 'E-MUL-12') {
    return const CurriculumPlacement(course: g56, unit: unit, topic: '약수와 배수');
  }
  if (_idNumIn(id, 'mul_', 10, 20) || _idNumIn(id, 'div_', 10, 20)) {
    return const CurriculumPlacement(course: ext, unit: unit, topic: '구구단 확장');
  }
  if (_idNumIn(id, 'add_', 18, 20) ||
      _idNumIn(id, 'sub_', 18, 20) ||
      id.startsWith('E-FM-') ||
      id.startsWith('E-FD-') ||
      id.startsWith('E-DM-') ||
      id.startsWith('E-DD-') ||
      id.startsWith('E-MIX-') ||
      id.startsWith('E-RND-') ||
      id.startsWith('E-NUM-')) {
    return const CurriculumPlacement(
      course: g56,
      unit: unit,
      topic: '분수·소수와 혼합 계산',
    );
  }
  return null;
}

CurriculumPlacement? _fromPrefix(String id) {
  final elemOps = _elementaryOpsPlacement(id);
  if (elemOps != null) return elemOps;

  // 초등
  if (id.startsWith('add_') ||
      id.startsWith('sub_') ||
      id.startsWith('mul_') ||
      id.startsWith('div_')) {
    return const CurriculumPlacement(
      course: '초등 수학 (3~6학년)',
      unit: '수와 연산',
      topic: '자연수·소수의 사칙연산',
    );
  }
  if (id == 'E-SHP-01' || id == 'E-CMP-01') {
    return const CurriculumPlacement(course: '초등 수학 (1~2학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-GEO-')) {
    final n = int.tryParse(id.substring(6)) ?? 0;
    if (n >= 4 && n <= 10) {
      return const CurriculumPlacement(course: '중1 미리보기(심화)', unit: '삼각형의 성질');
    }
    if (n >= 11) {
      return const CurriculumPlacement(course: '초등 수학 (3~4학년)', unit: '도형과 측정');
    }
    if (n == 3) {
      return const CurriculumPlacement(course: '초등 수학 (3~4학년)', unit: '도형과 측정');
    }
    return const CurriculumPlacement(course: '초등 수학 (1~2학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-SYM-')) {
    return const CurriculumPlacement(course: '초등 수학 (5~6학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-QUAD-')) {
    final n = int.tryParse(id.substring(7)) ?? 0;
    if (n >= 13) {
      return const CurriculumPlacement(course: '초등 수학 (5~6학년)', unit: '도형과 측정');
    }
    return const CurriculumPlacement(course: '초등 수학 (5~6학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-TRM-')) {
    return const CurriculumPlacement(course: '초등 수학 (3~6학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-CIR-')) {
    return const CurriculumPlacement(course: '초등 수학 (5~6학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-SOL-')) {
    final n = int.tryParse(id.substring(6)) ?? 0;
    if (n == 4 || n == 8) {
      return const CurriculumPlacement(course: '중1 미리보기(심화)', unit: '입체도형의 성질');
    }
    return const CurriculumPlacement(course: '초등 수학 (5~6학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-ANG-')) {
    return const CurriculumPlacement(course: '초등 수학 (3~4학년)', unit: '도형과 측정');
  }
  if (id.startsWith('E-DATA-')) {
    return const CurriculumPlacement(course: '초등 수학', unit: '자료와 가능성');
  }
  if (id.startsWith('E-')) {
    return const CurriculumPlacement(
      course: '초등 수학',
      unit: '수와 연산 · 규칙성 · 자료와 가능성',
    );
  }

  if (id.startsWith('ADV-')) {
    return CurriculumPlacement(
      course: '수학고등학습소',
      unit: '중등 고난도 · 대단원 묶음',
      topic: id,
      note: '고난도 대단원. 연산학습소 기본 트리를 읽은 뒤 다룬다.',
    );
  }

  // 중등 함수
  if (id.startsWith('M-FN-')) {
    final n = int.tryParse(id.substring(5)) ?? 0;
    if (n <= 2 || n == 29 || n == 30) {
      return const CurriculumPlacement(course: '중1 수학', unit: '좌표평면과 그래프');
    }
    if (n == 3 || n == 31 || n == 32) {
      return const CurriculumPlacement(
        course: '중1 수학',
        unit: '정비례와 반비례',
        note: '2022 개정. 중2 일차함수에서 중1로 이동.',
      );
    }
    if (n <= 11 || (n >= 33 && n <= 37) || (n >= 39 && n <= 42)) {
      return const CurriculumPlacement(course: '중2 수학', unit: '일차함수');
    }
    return const CurriculumPlacement(course: '중3 수학', unit: '이차함수');
  }

  // 중등 도형
  if (id.startsWith('M-GEO-')) {
    final n = int.tryParse(id.substring(6)) ?? 0;
    // 기본도형·작도는 앱 ID가 1~14로 이어지지만, 기존 규칙이 6까지만
    // 중1로 분류해서 M-GEO-07~14가 삼각형·피타고라스 쪽으로 잘못 표시됐어.
    if (n <= 14) {
      return const CurriculumPlacement(course: '중1 수학', unit: '기본 도형 · 작도');
    }
    // 합동 레벨은 점·선·면 줄기와 구분하려고 ID를 58~61로 옮겼지만,
    // 교육과정상 삼각형의 성질에 해당해.
    if (n >= 58 && n <= 61) {
      return const CurriculumPlacement(course: '중2 수학', unit: '삼각형의 성질 · 합동');
    }
    if (n == 34 || n == 35) {
      return const CurriculumPlacement(course: '중2 수학', unit: '피타고라스1');
    }
    if (n == 36 || n == 67) {
      return const CurriculumPlacement(course: '중3 수학', unit: '피타고라스2');
    }
    // 새 중1 도형 보수 레벨은 내용에 맞춰 학년·단원을 명시한다.
    if (n == 66) {
      return const CurriculumPlacement(course: '중1 수학', unit: '원');
    }
    if (n == 41 || n == 64 || n == 65 || n == 69 || n == 70 || n == 73) {
      return const CurriculumPlacement(course: '중1 수학', unit: '평면도형의 성질');
    }
    if ((n >= 52 && n <= 57) ||
        n == 62 ||
        n == 63 ||
        n == 68 ||
        n == 71 ||
        n == 72) {
      return const CurriculumPlacement(course: '중1 수학', unit: '입체도형의 성질');
    }
    if (n <= 40) {
      return CurriculumPlacement(
        course: n <= 21 ? '중2 수학' : '중2~중3 수학',
        unit: n <= 36 ? '삼각형의 성질 · 피타고라스' : '삼각비 · 닮음',
      );
    }
    if (n <= 46) {
      return const CurriculumPlacement(course: '중2 수학', unit: '사각형의 성질');
    }
    if (n <= 51) {
      return const CurriculumPlacement(course: '중1~중3 수학', unit: '원');
    }
    if (n == 74 || n == 75) {
      return const CurriculumPlacement(course: '중2 수학', unit: '도형의 닮음');
    }
    if (n == 76 || n == 81) {
      return const CurriculumPlacement(course: '중2 수학', unit: '삼각형의 성질');
    }
    if (n == 77 || n == 78) {
      return const CurriculumPlacement(course: '중3 수학', unit: '삼각비');
    }
    if (n == 79) {
      return const CurriculumPlacement(course: '중3 수학', unit: '원의 성질');
    }
    if (n == 80) {
      return const CurriculumPlacement(course: '중2 수학', unit: '사각형의 성질');
    }
    return const CurriculumPlacement(course: '중1~중2 수학', unit: '입체도형');
  }

  // 중등 방정식·수 — 학년과 단원을 한 묶음으로 표시하지 않는다.
  if (id.startsWith('M-EQ-')) {
    final n = int.tryParse(id.substring(5)) ?? 0;
    // 해 검산(12)·특수해(14)는 중1 일차방정식, 문장제(13)·비례식(15)은 중1 활용.
    if (n <= 7 || n == 11 || n == 12 || n == 14 || n == 18) {
      return CurriculumPlacement(
        course: '중1 수학',
        unit: '일차방정식',
        note: n == 18
            ? '절댓값 안이 0 이상일 때와 음수일 때로 나눠 푸는 유형'
            : n == 7
            ? '분모가 0이 되는 값을 먼저 빼고 푸는 분수방정식 유형'
            : null,
      );
    }
    if (n == 13 || n == 15) {
      return const CurriculumPlacement(course: '중1 수학', unit: '일차방정식의 활용');
    }
    return const CurriculumPlacement(course: '중2 수학', unit: '연립일차방정식');
  }
  if (id.startsWith('M-INEQ-')) {
    final n = int.tryParse(id.substring(7)) ?? 0;
    return CurriculumPlacement(
      course: '중2 수학',
      unit: '일차부등식',
      note: n == 18
          ? '절댓값 기호를 두 경우로 나눠 푸는 부등식'
          : n == 19
          ? '두 부등식을 함께 만족하는 범위를 찾는 유형'
          : null,
    );
  }
  if (id.startsWith('M-QUAD-')) {
    final n = int.tryParse(id.substring(7)) ?? 0;
    final application = n >= 14;
    return CurriculumPlacement(
      course: '중3 수학',
      unit: application ? '이차방정식 활용·이차함수 연계' : '이차방정식',
      note: n == 11
          ? '판별식은 고1 이차방정식과 이어지는 내용'
          : n == 13
          ? '근과 계수의 관계는 고1 이차방정식과 이어지는 내용'
          : null,
    );
  }
  if (id.startsWith('M-ADD') ||
      id.startsWith('M-SUB') ||
      id.startsWith('M-MUL') ||
      id.startsWith('M-DIV') ||
      id.startsWith('M-INT') ||
      id.startsWith('M-EXP') ||
      id.startsWith('M-DIVM') ||
      id.startsWith('M-IRR')) {
    return const CurriculumPlacement(course: '중1 수학', unit: '수와 연산 · 문자와 식');
  }
  if (id.startsWith('M-PR-')) {
    return const CurriculumPlacement(course: '중2~중3 수학', unit: '확률');
  }
  if (id.startsWith('M-ST-')) {
    // 2022: 대푯값(평균·중앙값·최빈값)과 산포도는 중3.
    if (middle3StatisticsLevelIds.contains(id)) {
      return const CurriculumPlacement(course: '중3 수학', unit: '통계');
    }
    return const CurriculumPlacement(course: '중1 수학', unit: '자료의 정리와 해석');
  }
  if (id.startsWith('M-')) {
    return const CurriculumPlacement(
      course: '중학교 수학',
      unit: '해당 학년 관련 단원',
      note: '정확한 학년은 교과서 목차를 참고하세요.',
    );
  }

  // 고등 도형
  if (id.startsWith('H-GEO-')) {
    final n = int.tryParse(id.substring(6)) ?? 0;
    // 삼각함수 줄기
    if (n == 1 ||
        (n >= 2 && n <= 21) ||
        n == 52 ||
        n == 53 ||
        n == 54 ||
        (n >= 61 && n <= 65) ||
        (n >= 67 && n <= 70)) {
      return CurriculumPlacement(
        course: '대수',
        unit: '삼각함수',
        topic: _hGeoTrigTopic(n),
        legacyCourse: '수학Ⅰ',
      );
    }
    // 도형의 방정식
    return CurriculumPlacement(
      course: '공통수학2',
      unit: '도형의 방정식',
      topic: _hGeoCoordTopic(n),
    );
  }

  // 미적분
  if (id.startsWith('H-LIM-')) {
    if (id == 'H-LIM-15') {
      return const CurriculumPlacement(
        course: '미적분Ⅱ',
        unit: '함수의 극한과 연속 · 심화',
        topic: '삼각함수의 극한',
        note: '고3 심화 경로',
        legacyCourse: '미적분',
      );
    }
    return const CurriculumPlacement(
      course: '미적분Ⅰ',
      unit: '함수의 극한과 연속',
      topic: '극한',
      legacyCourse: '수학Ⅱ',
    );
  }
  if (id.startsWith('H-CONT-')) {
    return const CurriculumPlacement(
      course: '미적분Ⅰ',
      unit: '함수의 극한과 연속',
      topic: '연속',
      legacyCourse: '수학Ⅱ',
    );
  }
  if (id.startsWith('H-DER-')) {
    if (id == 'H-DER-06-H3' || id == 'H-DER-07-H3' || id == 'H-DER-19') {
      return const CurriculumPlacement(
        course: '미적분Ⅰ',
        unit: '미분 · 고3 확장',
        note: '고3 확장은 학습 경로 구분이며 미적분Ⅱ와 자동으로 동일시하지 않습니다.',
        legacyCourse: '수학Ⅱ 미분 확장',
      );
    }
    return const CurriculumPlacement(
      course: '미적분Ⅰ',
      unit: '미분',
      legacyCourse: '수학Ⅱ',
    );
  }
  if (id.startsWith('H-INT-')) {
    return const CurriculumPlacement(
      course: '미적분Ⅰ',
      unit: '적분',
      legacyCourse: '수학Ⅱ',
    );
  }

  // 함수
  if (id.startsWith('H-FN-')) {
    final n = int.tryParse(id.substring(5)) ?? 0;
    if (n >= 23 && n <= 30) {
      return const CurriculumPlacement(
        course: '공통수학2',
        unit: '함수와 그래프',
        topic: '함수의 개념 · 합성 · 역함수',
      );
    }
    if (n == 1 || n == 2 || n == 47 || n == 48) {
      return const CurriculumPlacement(
        course: '공통수학2',
        unit: '함수와 그래프 · 유리함수와 무리함수',
        topic: '유리식',
      );
    }
    if ((n >= 3 && n <= 11) || n == 49 || n == 50 || n == 51) {
      return const CurriculumPlacement(
        course: '공통수학2',
        unit: '함수와 그래프 · 유리함수와 무리함수',
        topic: '유리함수',
      );
    }
    if (n >= 12 && n <= 22) {
      return const CurriculumPlacement(
        course: '공통수학2',
        unit: '함수와 그래프 · 유리함수와 무리함수',
        topic: '무리함수',
      );
    }
    if (n >= 31) {
      return const CurriculumPlacement(
        course: '대수',
        unit: '지수함수와 로그함수',
        legacyCourse: '수학Ⅰ',
      );
    }
  }

  // 방정식
  if (id.startsWith('H-EQ-')) {
    final n = _leadNum(id, 'H-EQ-');
    if (n == 16) {
      return const CurriculumPlacement(
        course: '공통수학1',
        unit: '다항식',
        topic: '나머지정리 · 조립제법',
      );
    }
    if (n == 3) {
      return const CurriculumPlacement(
        course: '교육과정 밖 심화',
        unit: '방정식과 부등식 · 부등식의 영역',
        note: '부등식의 영역은 2022 개정 공통수학1 · 2에서 다루지 않아요. 연립부등식 · 이차부등식을 익힌 뒤 보는 심화예요.',
      );
    }
    if (n >= 11 && n <= 13) {
      return const CurriculumPlacement(
        course: '공통수학1 · 교육과정 밖 심화',
        unit: '방정식과 부등식',
        topic: '분수부등식',
        note: '분수부등식은 2022 개정 공통수학1 성취기준에 없어요. 이차부등식을 응용하는 심화로 다뤄요.',
      );
    }
    final topic = switch (n) {
      18 || 19 => '복소수와 이차방정식',
      20 || 21 || 22 => '이차방정식과 이차함수',
      _ => '여러 가지 방정식과 부등식',
    };
    return CurriculumPlacement(
      course: '공통수학1',
      unit: '방정식과 부등식',
      topic: topic,
      note: n == 22 ? '이차함수의 최대 · 최소는 제한된 범위에서만 다뤄요.' : null,
    );
  }

  // 다항식
  if (id.startsWith('H-POLY-')) {
    return const CurriculumPlacement(course: '공통수학1', unit: '다항식', legacyCourse: '수학(상)');
  }

  // 복소수: 공통수학1 2단원 방정식과 부등식의 첫 중단원(복소수와 이차방정식).
  if (id.startsWith('H-CPX-')) {
    final n = _leadNum(id, 'H-CPX-');
    return CurriculumPlacement(
      course: '공통수학1',
      unit: '방정식과 부등식 · 복소수와 이차방정식',
      topic: n == 8 || n == 9 ? '복소수와 방정식' : '복소수',
      note: n == 15 ? '복소수의 절댓값은 공통수학1 범위 밖 확장이에요.' : null,
      legacyCourse: '수학(상)',
    );
  }
  // 행렬: 2022 개정 공통수학1 4단원(행렬과 그 연산). 역행렬 · 연립방정식은 범위 밖.
  if (id.startsWith('H-MAT-')) {
    final n = _leadNum(id, 'H-MAT-');
    if (n == 9 || n == 10) {
      return CurriculumPlacement(
        course: '공통수학1 · 교육과정 밖 심화',
        unit: '행렬',
        topic: n == 10 ? '역행렬' : '행렬과 연립방정식',
        note: '2022 개정 공통수학1은 역행렬을 다루지 않아요. 행렬 연산을 익힌 뒤 보는 심화예요.',
      );
    }
    return CurriculumPlacement(
      course: '공통수학1',
      unit: '행렬',
      topic: '행렬과 그 연산',
      note: switch (n) {
        5 => '영행렬 · 단위행렬은 용어로만 써요.',
        8 => '덧셈 · 뺄셈 · 실수배로 푸는 행렬방정식까지가 범위예요.',
        _ => '행과 열이 2 이하인 행렬의 곱셈까지 다뤄요.',
      },
    );
  }

  // 확률·경우의 수
  if (id.startsWith('H-PR-')) {
    final n = int.tryParse(id.substring(5)) ?? 0;
    if (n <= 5) {
      return const CurriculumPlacement(
        course: '공통수학1',
        unit: '경우의 수',
        topic: '합의 법칙 · 곱의 법칙',
      );
    }
    return const CurriculumPlacement(course: '확률과 통계', unit: '확률');
  }
  if (id.startsWith('H-PE-')) {
    final n = _leadNum(id, 'H-PE-');
    if (n >= 9 && n <= 11) {
      return CurriculumPlacement(
        course: '확률과 통계',
        unit: '경우의 수',
        topic: switch (n) {
          9 => '원순열',
          10 => '중복순열',
          _ => '같은 것이 있는 순열',
        },
        note: '2022 개정에서는 공통수학1 순열 다음, 확률과 통계에서 배워요.',
      );
    }
    return const CurriculumPlacement(
      course: '공통수학1',
      unit: '경우의 수',
      topic: '순열',
      note: '확률과 통계의 확률 문제와 연결해 연습할 수 있습니다.',
    );
  }
  if (id.startsWith('H-CB-')) {
    final n = _leadNum(id, 'H-CB-');
    if (n == 5 || n == 6) {
      return CurriculumPlacement(
        course: '확률과 통계',
        unit: '경우의 수',
        topic: n == 5 ? '중복조합' : '같은 것이 있는 순열',
      );
    }
    if (n == 11) {
      return const CurriculumPlacement(course: '확률과 통계', unit: '경우의 수', topic: '이항정리');
    }
    if (n == 12 || n == 13) {
      return const CurriculumPlacement(
        course: '확률과 통계',
        unit: '확률',
        topic: '조합을 이용한 확률',
        note: '조합 계산은 공통수학1, 확률은 확률과 통계에서 배워요.',
      );
    }
    return const CurriculumPlacement(
      course: '공통수학1',
      unit: '경우의 수',
      topic: '조합',
    );
  }
  if (id.startsWith('H-PD-')) {
    final n = int.tryParse(id.substring(5)) ?? 0;
    if (n <= 5) {
      return const CurriculumPlacement(
        course: '확률과 통계',
        unit: '확률분포',
        topic: '이산확률변수 · 기댓값 · 분산',
      );
    }
    return const CurriculumPlacement(
      course: '확률과 통계',
      unit: '확률분포',
      topic: '이항분포',
    );
  }
  if (id.startsWith('H-ND-')) {
    return const CurriculumPlacement(
      course: '확률과 통계',
      unit: '확률분포',
      topic: '정규분포',
    );
  }
  if (id.startsWith('H-EST-')) {
    return const CurriculumPlacement(
      course: '확률과 통계',
      unit: '통계적 추정',
      topic: '모평균의 추정',
    );
  }

  // 수열
  if (id.startsWith('SEQ-') || id.startsWith('SIG-')) {
    return const CurriculumPlacement(course: '대수', unit: '수열', legacyCourse: '수학Ⅰ');
  }

  // 집합·명제
  if (id.startsWith('H-SET-')) {
    return const CurriculumPlacement(
      course: '공통수학2',
      unit: '집합과 명제',
      topic: '집합',
    );
  }
  if (id.startsWith('H-PROP-')) {
    return const CurriculumPlacement(
      course: '공통수학2',
      unit: '집합과 명제',
      topic: '명제',
    );
  }

  if (id.startsWith('H-')) {
    return const CurriculumPlacement(
      course: '고등학교 수학',
      unit: '관련 단원',
      note: '정확한 과목명은 학교 편제를 확인하세요.',
    );
  }
  return null;
}

String? _hGeoTrigTopic(int n) {
  return switch (n) {
    1 => '호도법',
    2 => '부채꼴의 호·넓이',
    3 => '삼각형의 넓이 (두 변과 끼인각)',
    4 => '사인법칙',
    5 => '코사인법칙',
    53 => '상호관계 · 특수각',
    54 => '삼각함수 방정식',
    52 => '주기함수',
    67 => '덧셈정리',
    68 => '배각·반각',
    69 => '합성 · 최대최소',
    70 => '삼각함수 부등식',
    _ when n >= 6 && n <= 21 => '삼각함수 그래프',
    _ when n >= 61 && n <= 65 => '일반각',
    _ => null,
  };
}

String? _hGeoCoordTopic(int n) {
  return switch (n) {
    _ when n >= 22 && n <= 27 => '두 점 사이의 거리',
    66 || 28 || 29 => '내분점',
    30 || 31 => '외분점',
    32 || 33 => '중점',
    34 || 35 => '무게중심',
    71 => '삼각형의 넓이(좌표)',
    _ when n >= 55 && n <= 59 || n == 36 || n == 37 || n == 39 => '직선의 방정식',
    _ when n >= 40 && n <= 49 || n >= 72 && n <= 74 => '원의 방정식',
    50 || 51 || 60 => '도형의 이동',
    38 => '중선정리',
    _ => null,
  };
}
