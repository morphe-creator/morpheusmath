/// 중등 과학(새 23단원) 보상 훅. 앱 재화 규약(2026-12-03)을 그대로 따른다.
///
/// - Step 1 ~ 3(변형 풀이 = 기본 문제)을 처음 마치면 **별빛 파편** 랜덤 드롭
///   (`StarlightShardController.claimDropForScore`, dedupe `mid-sci-v2-step:<단원 id>:<step>`).
/// - 단원 노드를 모두 마치면 **호롱의 구슬 +2** (`HorongOrbController.earn`, dedupe `mid-sci-v2-unit-complete:<단원 id>`).
///   기존 중등 과학의 단원 완료 보상(+2)과 같은 크기, 키는 따로.
/// - 학습소 입장에는 파란별을 쓰지 않는다(기존 중등 과학 학습소와 같음).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';

import '../quiz_bank.dart';
import '../template/spec.dart';
import '../units/catalog.dart';
import 'mid_sci_v2_progress.dart';

typedef MidSciV2OrbEarn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});
typedef MidSciV2ShardDrop = Future<int> Function({required int correct, required int total, String? dedupeKey});

abstract final class MidSciV2Rewards {
  static const int unitOrbs = 2;
  static const String unitReason = 'mid_sci_v2_unit_complete';

  static String unitKey(String unitId) => 'mid-sci-v2-unit-complete:$unitId';
  static String stepKey(String unitId, int step) => 'mid-sci-v2-step:$unitId:$step';
}

/// 별빛 파편을 주는 연습 노드의 번호(1부터, 예전 Step 1~3과 같은 키). 해당 없으면 null.
int? _shardStepNo(UnitSpec u, int node) {
  final ms = u.mathStyle;
  if (ms != null) {
    if (node < 0 || node >= ms.nodes.length) return null;
    final n = ms.nodes[node];
    if ((n.kind != MathNodeKind.problem && n.kind != MathNodeKind.drill) || n.step == null) return null;
    return n.step! + 1;
  }
  if (node >= 2 && node <= u.steps.length + 1) return node - 1;
  return null;
}

class MidSciV2RewardHook {
  const MidSciV2RewardHook({required this.earnOrb, required this.dropShard});

  final MidSciV2OrbEarn earnOrb;
  final MidSciV2ShardDrop dropShard;

  /// 단원 [index]에서 마친 노드 수가 [done]이 되었을 때. 받은 보상 글(없으면 null).
  Future<String?> onNodeDone(int index, int done) async {
    final id = sciUnitId(index);
    final u = allUnits[index];
    final n = MidSciV2ProgressStore.nodeCountOf(index);
    final node = done - 1; // 방금 마친 노드
    final out = <String>[];
    final stepNo = _shardStepNo(u, node);
    if (stepNo != null) {
      final got = await dropShard(correct: 1, total: 1, dedupeKey: MidSciV2Rewards.stepKey(id, stepNo));
      if (got > 0) out.add('별빛 파편 +$got');
    }
    if (done == n) {
      final ok = await earnOrb(MidSciV2Rewards.unitOrbs, reason: MidSciV2Rewards.unitReason, dedupeKey: MidSciV2Rewards.unitKey(id));
      if (ok) out.add('호롱의 구슬 +${MidSciV2Rewards.unitOrbs}');
    }
    return out.isEmpty ? null : out.join(' · ');
  }
}

/// 기본: 앱 지갑에 연결. 시험에서는 덮어쓴다.
final midSciV2RewardHookProvider = Provider<MidSciV2RewardHook>((ref) {
  return MidSciV2RewardHook(
    earnOrb: (amount, {required reason, dedupeKey}) =>
        ref.read(horongOrbControllerProvider.notifier).earn(amount, reason: reason, dedupeKey: dedupeKey),
    dropShard: ({required correct, required total, dedupeKey}) => ref
        .read(starlightShardControllerProvider.notifier)
        .claimDropForScore(correct: correct, total: total, dedupeKey: dedupeKey),
  );
});
