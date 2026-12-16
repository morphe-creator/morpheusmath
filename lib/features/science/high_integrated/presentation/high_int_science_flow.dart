/// 진도 저장 뒤 단원 완료 보상을 확인하는 공용 흐름.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_rewards.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';

/// 단원 4칸이 모두 끝났으면 완료 보상을 준다(지갑 dedupe로 한 번만). 받은 보상 글 또는 null.
Future<String?> highIntSciCheckUnitReward(WidgetRef ref, HighIntSciUnit unit) async {
  final p = await ref.read(highIntSciProgressProvider).load(unit);
  if (!p.complete) return null;
  try {
    return await ref.read(highIntSciRewardHookProvider).onUnitCompleted(unit);
  } catch (_) {
    return null;
  }
}

/// 실수 수 → 별(0개 3별, 2개 이하 2별, 그 밖 1별).
int highIntSciStarsFor(int mistakes) => mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1);

/// 정해진 씨앗으로 섞기(시험에서 같은 순서). 원래 순서와 같으면 한 칸 돌린다.
List<T> highIntSciShuffle<T>(List<T> items, String seed) {
  var h = 17;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final out = [...items];
  for (var i = out.length - 1; i > 0; i--) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    final j = h % (i + 1);
    final t = out[i];
    out[i] = out[j];
    out[j] = t;
  }
  var same = true;
  for (var i = 0; i < out.length; i++) {
    if (out[i] != items[i]) same = false;
  }
  if (same && out.length > 1) out.add(out.removeAt(0));
  return out;
}

String highIntSciNum(double v) {
  if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
  final s = v.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}
