import 'worksheet_model.dart';

/// 시험 문항 묶음: 같은 [groupId] 는 항상 함께, 연속 번호로 출제한다.
abstract final class ProblemGroup {
  static const defaultLead = '다음 자료를 보고 물음에 답하시오.';

  /// 고정 공급원에서 같은 묶음 문항을 원래 순서대로 모은다.
  static List<WorksheetProblem> collect(WorksheetProblem seed, List<ProblemSource> srcs, {int examSeed = 0}) {
    final id = seed.groupId;
    if (id == null || id.isEmpty) return [seed];
    final out = <WorksheetProblem>[];
    final seen = <String>{};
    for (final s in srcs) {
      if (s.isDynamic) continue;
      for (var i = 0; i < s.capacity; i++) {
        final p = s.problemAt(i, seed: examSeed);
        if (p.groupId == id && seen.add(p.dedupeKey)) out.add(p);
      }
    }
    return out.isEmpty ? [seed] : out;
  }

  static String banner(int fromNo, int toNo, [String? lead]) => '[$fromNo~$toNo] ${(lead == null || lead.isEmpty) ? defaultLead : lead}';

  /// 1부터 세는 시작·끝 번호와 머리말. 묶음이 아니면 null.
  static (int, int, String)? rangeOf(List<WorksheetProblem> all, int index) {
    final id = all[index].groupId;
    if (id == null || id.isEmpty) return null;
    var a = index, b = index;
    while (a > 0 && all[a - 1].groupId == id) {
      a--;
    }
    while (b + 1 < all.length && all[b + 1].groupId == id) {
      b++;
    }
    if (a == b) return null;
    return (a + 1, b + 1, all[a].groupLead ?? defaultLead);
  }

  static String? bannerFor(List<WorksheetProblem> all, int index) {
    final r = rangeOf(all, index);
    return r == null ? null : banner(r.$1, r.$2, r.$3);
  }

  static bool isLead(List<WorksheetProblem> all, int index) {
    final id = all[index].groupId;
    if (id == null || id.isEmpty) return false;
    return index == 0 || all[index - 1].groupId != id;
  }

  /// [repeatShared] 이면 묶음의 모든 문항에 공통 자료를 붙인다 (앱 시험 한 화면용).
  static List<ProblemMaterial> materialsFor(List<WorksheetProblem> all, int index, {required bool repeatShared}) {
    final r = rangeOf(all, index);
    if (r == null) return all[index].materials;
    final shared = all[r.$1 - 1].materials;
    if (repeatShared) return shared;
    return const [];
  }
}