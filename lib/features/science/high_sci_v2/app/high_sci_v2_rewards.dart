/// 고등 선택과학 v2 보상 훅. 고등 사회 v2와 같은 앱 재화 규약(2026-12-03 · 12-04 점검)을 따른다.
///
/// - Step(수치 변형 풀이 = 기본 문제)과 실전(학력평가형)을 처음 마치면 **별빛 파편** 랜덤 드롭
///   (`StarlightShardController.claimDropForScore`, 실제 첫 시도 정답 수로 등급, contentGrade 전달)
///   dedupe `high-sci-v2-step:<배지>:<노드>` · `high-sci-v2-mock:<배지>`.
/// - 심화 노드를 처음 마치면 **별빛 결정 +1** (dedupe `high-sci-v2-deep:<배지>`).
/// - 단원 지도 노드를 모두 마치면 **호롱의 구슬 +2** (dedupe `high-sci-v2-unit-complete:<배지>`).
/// - 구슬 · 결정은 「내 학년 이상 보상」 규칙([GradeRewardPolicy])을 따른다. 아래 학년이면 복습 전용.
/// - 실험실(역학-01 · 02)은 학습 노드라 별도 재화가 없다.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../template/spec.dart';
import 'high_sci_v2_progress.dart';
import 'high_sci_v2_subjects.dart';

typedef HighSciV2Earn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});
typedef HighSciV2ShardDrop = Future<int> Function({required int correct, required int total, String? dedupeKey, int? contentGrade});
typedef HighSciV2Eligible = Future<bool> Function(int contentGrade);

abstract final class HighSciV2Rewards {
  static const int unitOrbs = 2;
  static const int deepCrystals = 1;
  static const String unitReason = 'high_sci_v2_unit_complete';
  static const String deepReason = 'high_sci_v2_deep_clear';

  static String stepKey(UnitSpec u, int node) => 'high-sci-v2-step:${u.badge}:$node';
  static String mockKey(UnitSpec u) => 'high-sci-v2-mock:${u.badge}';
  static String deepKey(UnitSpec u) => 'high-sci-v2-deep:${u.badge}';
  static String unitKey(UnitSpec u) => 'high-sci-v2-unit-complete:${u.badge}';
}

class HighSciV2RewardHook {
  const HighSciV2RewardHook({required this.earnOrb, required this.earnCrystal, required this.dropShard, required this.eligible});

  final HighSciV2Earn earnOrb;
  final HighSciV2Earn earnCrystal;
  final HighSciV2ShardDrop dropShard;
  final HighSciV2Eligible eligible;

  /// 단원 [u]의 노드 [node]를 마쳐 마친 노드 수가 [done]이 되었을 때. 받은 보상 글(없으면 null).
  /// [correct]/[total]: Step · 실전의 첫 시도 정답 수.
  Future<String?> onNodeDone(UnitSpec u, int node, int done, {int correct = 1, int total = 1}) async {
    final grade = highSciV2SubjectOf(u).contentGrade;
    final out = <String>[];
    switch (highSciV2Nodes(u)[node].kind) {
      case HighSciV2NodeKind.step:
        final got = await dropShard(correct: correct, total: total, dedupeKey: HighSciV2Rewards.stepKey(u, node), contentGrade: grade);
        if (got > 0) out.add('별빛 파편 +$got');
      case HighSciV2NodeKind.mock:
        final got = await dropShard(correct: correct, total: total, dedupeKey: HighSciV2Rewards.mockKey(u), contentGrade: grade);
        if (got > 0) out.add('별빛 파편 +$got');
      case HighSciV2NodeKind.deep:
        if (await eligible(grade)) {
          final ok = await earnCrystal(HighSciV2Rewards.deepCrystals, reason: HighSciV2Rewards.deepReason, dedupeKey: HighSciV2Rewards.deepKey(u));
          if (ok) out.add('별빛 결정 +${HighSciV2Rewards.deepCrystals}');
        }
      case HighSciV2NodeKind.concept:
      case HighSciV2NodeKind.lab:
        break;
    }
    if (done == highSciV2NodeCount(u) && await eligible(grade)) {
      final ok = await earnOrb(HighSciV2Rewards.unitOrbs, reason: HighSciV2Rewards.unitReason, dedupeKey: HighSciV2Rewards.unitKey(u));
      if (ok) out.add('호롱의 구슬 +${HighSciV2Rewards.unitOrbs}');
    }
    return out.isEmpty ? null : out.join(' · ');
  }
}

Future<bool> _eligibleFromPrefs(int contentGrade) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return GradeRewardPolicy.eligible(prefs, contentGrade);
  } catch (_) {
    return true;
  }
}

/// 기본: 앱 지갑에 연결. 시험에서는 덮어쓴다.
final highSciV2RewardHookProvider = Provider<HighSciV2RewardHook>((ref) {
  return HighSciV2RewardHook(
    earnOrb: (amount, {required reason, dedupeKey}) =>
        ref.read(horongOrbControllerProvider.notifier).earn(amount, reason: reason, dedupeKey: dedupeKey),
    earnCrystal: (amount, {required reason, dedupeKey}) =>
        ref.read(starlightCrystalControllerProvider.notifier).earn(amount, reason: reason, dedupeKey: dedupeKey),
    dropShard: ({required correct, required total, dedupeKey, contentGrade}) => ref
        .read(starlightShardControllerProvider.notifier)
        .claimDropForScore(correct: correct, total: total, dedupeKey: dedupeKey, contentGrade: contentGrade),
    eligible: _eligibleFromPrefs,
  );
});
