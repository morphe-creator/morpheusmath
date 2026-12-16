/// 고등 사회학습소(v2) 보상 훅. 앱 재화 규약(2026-12-03 · 12-04 점검)을 따른다.
///
/// - Step 1 · 2(수치 변형 풀이 = 기본 문제)와 실전(학력평가형)을 처음 마치면 **별빛 파편** 랜덤 드롭
///   (`StarlightShardController.claimDropForScore`, 실제 첫 시도 정답 수로 등급, contentGrade 전달)
///   dedupe `high-soc-v2-step:<배지>:<step>` · `high-soc-v2-mock:<배지>`.
/// - 심화 노드를 처음 마치면 **별빛 결정 +1** (dedupe `high-soc-v2-deep:<배지>`).
/// - 단원 지도 노드를 모두 마치면 **호롱의 구슬 +2** (dedupe `high-soc-v2-unit-complete:<배지>`).
/// - 구슬 · 결정은 「내 학년 이상 보상」 규칙([GradeRewardPolicy])을 따른다. 아래 학년이면 복습 전용.
/// - 인터랙션 게임은 학습 노드라 별도 재화가 없다(구슬은 입장 전용 규칙 — 게임 안에서 쓰지 않는다).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';

import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_progress.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';

typedef HighSocV2Earn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});
typedef HighSocV2ShardDrop = Future<int> Function({required int correct, required int total, String? dedupeKey, int? contentGrade});
typedef HighSocV2Eligible = Future<bool> Function(int contentGrade);

/// 단원 지도 노드 종류
enum HighSocV2NodeKind { concept, step, game, mock, deep }

/// 단원 지도 노드 [i]의 종류 (개념 → Step… → [게임] → [실전] → 심화)
HighSocV2NodeKind highSocV2NodeKind(UnitSpec u, int i) {
  if (i == 0) return HighSocV2NodeKind.concept;
  if (i <= u.steps.length) return HighSocV2NodeKind.step;
  var k = u.steps.length + 1;
  if (u.game != null) {
    if (i == k) return HighSocV2NodeKind.game;
    k++;
  }
  if (u.mock.isNotEmpty) {
    if (i == k) return HighSocV2NodeKind.mock;
    k++;
  }
  return HighSocV2NodeKind.deep;
}

abstract final class HighSocV2Rewards {
  static const int unitOrbs = 2;
  static const int deepCrystals = 1;
  static const String unitReason = 'high_soc_v2_unit_complete';
  static const String deepReason = 'high_soc_v2_deep_clear';

  static String stepKey(UnitSpec u, int step) => 'high-soc-v2-step:${u.badge}:$step';
  static String mockKey(UnitSpec u) => 'high-soc-v2-mock:${u.badge}';
  static String deepKey(UnitSpec u) => 'high-soc-v2-deep:${u.badge}';
  static String unitKey(UnitSpec u) => 'high-soc-v2-unit-complete:${u.badge}';
}

class HighSocV2RewardHook {
  const HighSocV2RewardHook({required this.earnOrb, required this.earnCrystal, required this.dropShard, required this.eligible});

  final HighSocV2Earn earnOrb;
  final HighSocV2Earn earnCrystal;
  final HighSocV2ShardDrop dropShard;
  final HighSocV2Eligible eligible;

  /// 단원 [u]의 노드 [node]를 마쳐 마친 노드 수가 [done]이 되었을 때. 받은 보상 글(없으면 null).
  /// [correct]/[total]: Step · 실전의 첫 시도 정답 수.
  Future<String?> onNodeDone(UnitSpec u, int node, int done, {int correct = 1, int total = 1}) async {
    final grade = highSocV2SubjectOf(u).contentGrade;
    final out = <String>[];
    switch (highSocV2NodeKind(u, node)) {
      case HighSocV2NodeKind.step:
        final got = await dropShard(correct: correct, total: total, dedupeKey: HighSocV2Rewards.stepKey(u, node), contentGrade: grade);
        if (got > 0) out.add('별빛 파편 +$got');
      case HighSocV2NodeKind.mock:
        final got = await dropShard(correct: correct, total: total, dedupeKey: HighSocV2Rewards.mockKey(u), contentGrade: grade);
        if (got > 0) out.add('별빛 파편 +$got');
      case HighSocV2NodeKind.deep:
        if (await eligible(grade)) {
          final ok = await earnCrystal(HighSocV2Rewards.deepCrystals, reason: HighSocV2Rewards.deepReason, dedupeKey: HighSocV2Rewards.deepKey(u));
          if (ok) out.add('별빛 결정 +${HighSocV2Rewards.deepCrystals}');
        }
      case HighSocV2NodeKind.concept:
      case HighSocV2NodeKind.game:
        break;
    }
    if (done == highSocV2NodeCount(u) && await eligible(grade)) {
      final ok = await earnOrb(HighSocV2Rewards.unitOrbs, reason: HighSocV2Rewards.unitReason, dedupeKey: HighSocV2Rewards.unitKey(u));
      if (ok) out.add('호롱의 구슬 +${HighSocV2Rewards.unitOrbs}');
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
final highSocV2RewardHookProvider = Provider<HighSocV2RewardHook>((ref) {
  return HighSocV2RewardHook(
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
