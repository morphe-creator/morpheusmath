import 'problem_group.dart';
import 'worksheet_capacity.dart';
import 'worksheet_model.dart';

/// 학습지 한 부를 뽑는 요청 (설정 시트 결과)
class WorksheetRequest {
  WorksheetRequest({
    required this.unit,
    this.docType = WorksheetDocType.summary,
    this.composition = WorksheetComposition.conceptAndProblems,
    this.format = WorksheetFormat.docx,
    Map<WorksheetProblemKind, int>? counts,
    this.seed = 0,
    this.includeAnswers = true,
    this.examPaper = false,
  }) : counts = counts ?? WorksheetCapacity.of(unit).split(6);

  final WorksheetUnitSpec unit;
  final WorksheetDocType docType;
  final WorksheetComposition composition;
  final WorksheetFormat format;
  final Map<WorksheetProblemKind, int> counts;
  final int seed;
  final bool includeAnswers;
  final bool examPaper;

  int get total => counts.values.fold(0, (a, b) => a + b);

  /// 파일 이름 (예: `모페스쿨_통사1-08_사회정의_요약_개념+문제_6문항.docx`)
  String get fileName {
    final t = unit.title.replaceAll(RegExp(r'[\\/:*?"<>|·\s]+'), '_').replaceAll(RegExp('_+'), '_');
    final n = composition.hasProblems ? '_$total문항' : '';
    return '모페스쿨_${unit.badge}_${t}_${docType.label}_${composition.label}$n.${format.ext}';
  }
}

/// 공급원에서 요청 수만큼 문항을 고른다. 공급원을 돌아가며 뽑고(유형 고르게), 같은 문항은 건너뛴다.
class ProblemPicker {
  static List<WorksheetProblem> pick(WorksheetUnitSpec unit, Map<WorksheetProblemKind, int> counts, {int seed = 0}) {
    final cap = WorksheetCapacity.of(unit);
    final out = <WorksheetProblem>[];
    final seen = <String>{};
    var budget = WorksheetCapacity.hardCap;
    for (final kind in WorksheetProblemKind.values) {
      final want = (counts[kind] ?? 0).clamp(0, cap.maxFor(kind)).clamp(0, budget);
      if (want == 0) continue;
      final srcs = [for (final s in unit.sources) if (s.kind == kind && s.capacity > 0) s];
      final next = List.filled(srcs.length, 0);
      final order = [for (var i = 0; i < srcs.length; i++) _perm(srcs[i].capacity, seed + i * 7919, srcs[i].isDynamic)];
      var got = 0, guard = 0;
      while (got < want && guard++ < 20000) {
        var progressed = false;
        for (var i = 0; i < srcs.length && got < want; i++) {
          while (next[i] < srcs[i].capacity) {
            final idx = order[i][next[i]++];
            final p = srcs[i].problemAt(idx, seed: seed);
            if (seen.contains(p.dedupeKey)) continue;
            final bundle = ProblemGroup.collect(p, srcs, examSeed: seed);
            if (got + bundle.length > want) {
              for (final x in bundle) {
                seen.add(x.dedupeKey);
              }
              progressed = true;
              break;
            }
            for (final x in bundle) {
              seen.add(x.dedupeKey);
              out.add(x);
            }
            got += bundle.length;
            progressed = true;
            break;
          }
        }
        if (!progressed) break;
      }
      budget -= got;
    }
    return out;
  }

  /// 생성기는 변형 순서를 seed 로 섞고(같은 seed = 같은 학습지), 고정 풀은 원래 순서를 지킨다.
  static List<int> _perm(int n, int seed, bool shuffle) {
    final l = List<int>.generate(n, (i) => i);
    if (!shuffle || n < 2) return l;
    var s = (seed * 1103515245 + 12345) & 0x7fffffff;
    for (var i = n - 1; i > 0; i--) {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      final j = s % (i + 1);
      final t = l[i];
      l[i] = l[j];
      l[j] = t;
    }
    return l;
  }
}
