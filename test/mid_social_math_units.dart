// 중등 사회: 수학학습소 흐름으로 바꾼 단원 id(시험끼리 함께 쓰는 목록 — 새 단원을 넣으면 여기 한 줄만 고친다).
/// 옛 번호 키(math<n>) 시절부터 있던 단원(진도 이전 대상).
const kMidSocLegacyMathUnitIds = <String>{'ms1-05', 'ms1-06', 'ms1-10', 'ms2-01', 'ms2-02', 'ms2-06', 'ms1-01', 'ms1-02', 'ms1-03'};

/// 노드 id 키로 처음부터 만든 새 단원(옛 번호 키 없음 → 이전 대상 아님).
const kMidSocNewMathUnitIds = <String>{'ms1-07', 'ms1-09', 'ms2-10', 'ms2-03', 'ms2-04', 'ms1-04', 'ms2-08', 'ms2-05', 'ms1-08', 'ms2-09', 'ms2-07'};

const kMidSocMathUnitIds = <String>{...kMidSocLegacyMathUnitIds, ...kMidSocNewMathUnitIds};
