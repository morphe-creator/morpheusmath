/// 개념 txt 의 교과를 가려, 수학 · 과학 · 사회 중 어느 길로 보낼지 정한다.
///
/// 우선순위: ① `@교과 …`(또는 `@교과: …`, `@과목 …`) 줄 → ② `@tree` 의 두 번째 마디(예: `고1-통합사회2-01` → 통합사회2)
/// → ③ `@unit` 의 앞머리(INT1/INT2/ETH → 사회, SCI → 과학, g·m·h+숫자 → 수학).
library;

enum ConceptSubject { math, science, social, unknown }

extension ConceptSubjectLabel on ConceptSubject {
  String get labelKo => switch (this) {
        ConceptSubject.math => '수학',
        ConceptSubject.science => '과학',
        ConceptSubject.social => '사회',
        ConceptSubject.unknown => '알 수 없음',
      };
}

class ConceptRoute {
  const ConceptRoute({
    required this.subject,
    required this.label,
    required this.unitId,
    required this.treeId,
    this.inferredFrom,
    this.headerLine = 0,
  });

  final ConceptSubject subject;

  /// 판단에 쓴 교과 이름(예: 통합사회2). 없으면 빈 문자열.
  final String label;
  final String unitId;
  final String treeId;

  /// 교과 줄이 없어 추정했으면 '@tree' 또는 '@unit', 교과 줄로 정했으면 null.
  final String? inferredFrom;

  /// `@교과` 줄 번호(1부터). 없으면 0.
  final int headerLine;

  bool get inferred => inferredFrom != null;
}

final RegExp _subjectHeader = RegExp(r'^@(교과|과목)\s*[:：]?\s*(.*)$');

/// 교과 이름 한 마디를 교과 갈래로 바꾼다. 과학을 사회보다 먼저 본다(통합과학 ≠ 통합사회).
ConceptSubject classifyConceptSubject(String name) {
  final s = name.replaceAll(' ', '');
  if (s.isEmpty) return ConceptSubject.unknown;
  const science = ['과학', '물리', '화학', '생명', '지구', '전자기와양자', '물질과에너지', '세포와물질대사', '생물의유전', '기후변화와환경생태'];
  const social = ['사회', '한국사', '역사', '세계사', '윤리', '지리', '정치', '경제', '법과', '도시의미래탐구'];
  const math = ['수학', '미적분', '기하', '확률', '통계', '대수'];
  if (science.any(s.contains)) return ConceptSubject.science;
  if (social.any(s.contains)) return ConceptSubject.social;
  if (math.any(s.contains)) return ConceptSubject.math;
  return ConceptSubject.unknown;
}

ConceptSubject _fromUnitId(String unitId) {
  if (RegExp(r'^INT\d', caseSensitive: false).hasMatch(unitId)) return ConceptSubject.social;
  if (RegExp(r'^ETH-\d{2}$', caseSensitive: false).hasMatch(unitId)) return ConceptSubject.social;
  if (RegExp(r'^SCI', caseSensitive: false).hasMatch(unitId)) return ConceptSubject.science;
  if (RegExp(r'^[gmh]\d', caseSensitive: false).hasMatch(unitId)) return ConceptSubject.math;
  return ConceptSubject.unknown;
}

ConceptRoute detectConceptRoute(String raw) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  var unitId = '';
  var treeId = '';
  String? header;
  var headerLine = 0;
  for (var i = 0; i < lines.length; i++) {
    final t = lines[i].trim().replaceFirst('\uFEFF', '');
    if (t.startsWith('## ')) break; // 머리말은 첫 Step 앞까지만 본다.
    final h = _subjectHeader.firstMatch(t);
    if (h != null && header == null) {
      header = h.group(2)!.trim();
      headerLine = i + 1;
      continue;
    }
    if (t.startsWith('@unit') && unitId.isEmpty) unitId = t.substring(5).trim();
    if (t.startsWith('@tree') && treeId.isEmpty) treeId = t.substring(5).trim();
  }
  if (header != null) {
    return ConceptRoute(
      subject: classifyConceptSubject(header),
      label: header,
      unitId: unitId,
      treeId: treeId,
      headerLine: headerLine,
    );
  }
  final parts = treeId.split('-');
  if (parts.length >= 2) {
    final fromTree = classifyConceptSubject(parts[1]);
    if (fromTree != ConceptSubject.unknown) {
      return ConceptRoute(subject: fromTree, label: parts[1], unitId: unitId, treeId: treeId, inferredFrom: '@tree');
    }
  }
  return ConceptRoute(
    subject: _fromUnitId(unitId),
    label: '',
    unitId: unitId,
    treeId: treeId,
    inferredFrom: '@unit',
  );
}
