/// 문항 자기완결성 가드 (2026-12-14): 학습지 · 시험지 문항은 그 문항만 보고 풀 수 있어야 한다.
///
/// "Step 2의 그래프처럼 …", "위 그림에서 …", "그림의 절벽 …" 처럼 다른 화면 · 앞쪽 자료를 전제로 하면서
/// 정작 그 자료(그림 · 표 · 그래프 · 지문)가 문항에 붙어 있지 않은 문항은 문제 파트에서 뺀다.
/// (묶음 문항은 공통 자료를 묶음 머리에서 함께 보여 주므로 대상이 아니다.)
library;

import '../markup/inline_markup.dart';
import '../model/worksheet_model.dart';

/// 다른 자료를 가리키는 말
final RegExp kExternalRefPattern = RegExp(
  r'Step\s*\d+|스텝\s*\d+'
  r'|(?<![가-힣])(?:앞|위|아래)(?:에서|서|의|쪽)?\s*(?:본\s*|나온\s*|제시된\s*)?(?:그림|그래프|도표|표|자료|사진|화면|장면)'
  r'|(?:이전|지난|방금)\s*(?:그림|그래프|표|자료|화면|장면)'
  r'|(?:다음|이|저|해당)\s*(?:그림|그래프|도표|사진)'
  r'|(?:그림|그래프|도표|사진)(?:의|처럼|과\s*같이|와\s*같이|에서|에\s*나온|에\s*보이는|에\s*표시|을\s*보|를\s*보|을\s*참고|를\s*참고)'
  r'|(?<![가-힣])표(?:에서|를\s*보|의|처럼)',
);

/// 문항이 자료를 가리키는데 자료가 없으면 true (= 이 문항만으로는 풀 수 없음)
bool needsMissingMaterial(WorksheetProblem p) {
  if (p.materials.isNotEmpty) return false;
  if (p.groupId != null && p.groupId!.isNotEmpty) return false; // 묶음 머리에서 자료를 함께 보여 줌
  return kExternalRefPattern.hasMatch(InlineMarkup.plain(p.stem));
}

/// 단원의 고정 문항에서 자기완결이 아닌 문항을 뺀 사본 (생성기 공급원은 문항마다 자료를 직접 만들므로 그대로 둔다)
WorksheetUnitSpec filterSelfContained(WorksheetUnitSpec u) {
  final c = _filterConcept(u);
  return _filterProblems(c);
}

/// 개념 파트의 확인 물음도 같은 기준 — 그림 없이 "Step 2의 그래프처럼 …" 처럼 다른 화면을 가리키면 뺀다.
bool _conceptQuestionNeedsMissing(ConceptBlock b) =>
    b is ConceptQuestion && b.figure == null && kExternalRefPattern.hasMatch(InlineMarkup.plain(b.ask));

WorksheetUnitSpec _filterConcept(WorksheetUnitSpec u) {
  var out = u;
  for (final t in [WorksheetDocType.summary, WorksheetDocType.explanation]) {
    final blocks = out.conceptFor(t);
    if (!blocks.any(_conceptQuestionNeedsMissing)) continue;
    out = out.withConcept(t, [for (final b in blocks) if (!_conceptQuestionNeedsMissing(b)) b]);
  }
  return out;
}

WorksheetUnitSpec _filterProblems(WorksheetUnitSpec u) {
  var dropped = 0;
  final out = <ProblemSource>[];
  for (final s in u.sources) {
    if (s is FixedProblemSource) {
      final keep = [for (final p in s.problems) if (!needsMissingMaterial(p)) p];
      dropped += s.problems.length - keep.length;
      if (keep.length != s.problems.length) {
        if (keep.isEmpty) continue;
        out.add(FixedProblemSource(kind: s.kind, label: s.label, problems: keep, topic: s.topic));
        continue;
      }
    }
    out.add(s);
  }
  if (dropped == 0) return u;
  return u.withSources(out, notes: [...u.notes, '자료 없이는 풀 수 없는 문항 $dropped개는 문제 파트에서 제외 (다른 화면 · 앞쪽 그림을 가리키는 문항)']);
}
