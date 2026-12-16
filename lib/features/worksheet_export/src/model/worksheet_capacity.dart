import 'worksheet_model.dart';

/// 단원별 생성 가능 문항 수 (최대 [hardCap] = 50).
///
/// - 변형 생성기 단원: 서로 다른 변형 수를 합산 → 대부분 50 상한에 닿는다.
/// - 고정 문항 풀 단원: 보유 문항 수(개념 확인 · Step · 실전 · 심화 …)를 정확히 합산한다.
class WorksheetCapacity {
  const WorksheetCapacity({
    required this.maxConceptCheck,
    required this.maxPractice,
    required this.maxEssay,
    required this.isDynamicGenerator,
    required this.fixedPool,
    required this.generatorPool,
  });

  static const int hardCap = 50;

  final int maxConceptCheck;
  final int maxPractice;
  final int maxEssay;

  /// 변형 생성기 공급원이 하나라도 있으면 true
  final bool isDynamicGenerator;

  /// 고정 풀 문항 수 · 생성기 변형 수 (상한 적용 전 원래 값)
  final int fixedPool;
  final int generatorPool;

  int get rawTotal => fixedPool + generatorPool;

  /// 한 번에 뽑을 수 있는 최대 문항 수 (≤ 50)
  int get maxTotal {
    final s = maxConceptCheck + maxPractice + maxEssay;
    return s > hardCap ? hardCap : s;
  }

  int maxFor(WorksheetProblemKind k) => switch (k) {
        WorksheetProblemKind.conceptCheck => maxConceptCheck,
        WorksheetProblemKind.practice => maxPractice,
        WorksheetProblemKind.essay => maxEssay,
      };

  static WorksheetCapacity of(WorksheetUnitSpec unit) {
    var cc = 0, pr = 0, es = 0, fixed = 0, gen = 0;
    var dyn = false;
    for (final s in unit.sources) {
      final c = s.capacity;
      if (s.isDynamic) {
        dyn = true;
        gen += c;
      } else {
        fixed += c;
      }
      switch (s.kind) {
        case WorksheetProblemKind.conceptCheck:
          cc += c;
        case WorksheetProblemKind.practice:
          pr += c;
        case WorksheetProblemKind.essay:
          es += c;
      }
    }
    int cap(int v) => v > hardCap ? hardCap : v;
    return WorksheetCapacity(
      maxConceptCheck: cap(cc),
      maxPractice: cap(pr),
      maxEssay: cap(es),
      isDynamicGenerator: dyn,
      fixedPool: fixed,
      generatorPool: gen,
    );
  }

  /// 총 [total] 문항을 세부 유형에 나눈다. 기본 비율 개념 : 실전 : 서술 = 4 : 5 : 1,
  /// 한 유형이 모자라면 남는 수를 다른 유형으로 넘긴다.
  Map<WorksheetProblemKind, int> split(int total) {
    final t = total.clamp(0, maxTotal);
    const cc = WorksheetProblemKind.conceptCheck, pr = WorksheetProblemKind.practice, es = WorksheetProblemKind.essay;
    const weight = {cc: 4, pr: 5, es: 1};
    final out = {for (final k in WorksheetProblemKind.values) k: 0};
    if (t == 0) return out;
    // 10문항 미만(가볍게 · 표준)은 개념 + 실전만. 개념 · 실전이 없거나 모자랄 때만 서술형을 쓴다.
    final useEssay = t >= 10 || maxConceptCheck + maxPractice == 0;
    final kinds = [for (final k in WorksheetProblemKind.values) if (maxFor(k) > 0 && (k != es || useEssay)) k];
    final wSum = kinds.fold<int>(0, (a, k) => a + weight[k]!);
    var given = 0;
    for (final k in kinds) {
      final v = (t * weight[k]! / wSum).floor().clamp(0, maxFor(k));
      out[k] = v;
      given += v;
    }
    for (final pass in [kinds, WorksheetProblemKind.values]) {
      var moved = true;
      while (given < t && moved) {
        moved = false;
        for (final k in [pr, cc, es]) {
          if (given >= t) break;
          if (pass.contains(k) && out[k]! < maxFor(k)) {
            out[k] = out[k]! + 1;
            given++;
            moved = true;
          }
        }
      }
    }
    return out;
  }

  /// 빠른 프리셋 (가볍게 4 · 표준 6 · 넉넉히 10 · 실전 20 · 최대) — 상한보다 큰 프리셋은 뺀다.
  List<WorksheetPreset> get presets {
    final out = <WorksheetPreset>[];
    for (final (label, n) in const [('가볍게', 4), ('표준', 6), ('넉넉히', 10), ('실전', 20)]) {
      if (n < maxTotal) out.add(WorksheetPreset(label, n));
    }
    if (maxTotal > 0) out.add(WorksheetPreset('최대', maxTotal));
    return out;
  }

  @override
  String toString() => 'WorksheetCapacity(cc $maxConceptCheck · pr $maxPractice · es $maxEssay → max $maxTotal, dynamic $isDynamicGenerator, raw $rawTotal)';
}

class WorksheetPreset {
  const WorksheetPreset(this.label, this.total);
  final String label;
  final int total;
}
