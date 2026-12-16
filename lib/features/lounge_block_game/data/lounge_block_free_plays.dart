/// 4층 휴게실 블록깨기 초기 무료 입장.
///
/// 처음 [kLoungeBlockInitialFreePlays]판은 호롱의 구슬 없이 시작한다.
/// 사용 횟수는 [StorageKeys.loungeBlockFreePlaysUsed]에만 남기며,
/// 구슬 지갑·클라우드 동기화는 건드리지 않는다.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

/// 처음 받을 수 있는 무료 횟수.
const int kLoungeBlockInitialFreePlays = 3;

/// 한 판 입장의 결제 결과.
enum LoungeBlockPlayCharge {
  /// 개발자 무료 입장. 무료 횟수·구슬을 쓰지 않는다.
  adminFree,

  /// 초기 무료 횟수 1회를 쓰고 입장.
  initialFree,

  /// 호롱의 구슬 1개를 쓰고 입장.
  orb,

  /// 구슬이 모자라 입장할 수 없다.
  insufficient,
}

/// 남은 무료 횟수 안내 문구. 0이면 빈 문자열.
String loungeBlockFreePlaysLabel(int remaining) {
  if (remaining <= 0) return '';
  if (remaining == kLoungeBlockInitialFreePlays) {
    return '초기 무료 $remaining회 남음';
  }
  return '무료 $remaining회 남음';
}

/// 휴게실 시작 버튼 문구.
String loungeBlockStartButtonLabel({
  required bool adminFree,
  required int freeRemaining,
}) {
  if (adminFree) return '블록깨기 · 무한 모드 (개발자 무료)';
  if (freeRemaining > 0) {
    return '블록깨기 · 무한 모드 (${loungeBlockFreePlaysLabel(freeRemaining)})';
  }
  return '블록깨기 · 무한 모드 (구슬 1개)';
}

/// 결과 화면 「한 판 더」 버튼 문구.
String loungeBlockAgainButtonLabel({
  required bool adminFree,
  required int freeRemaining,
}) {
  if (adminFree) return '한 판 더 (개발자 무료)';
  if (freeRemaining > 0) {
    return '한 판 더 (${loungeBlockFreePlaysLabel(freeRemaining)})';
  }
  return '한 판 더 (구슬 1개)';
}

class LoungeBlockFreePlaysRepository {
  LoungeBlockFreePlaysRepository(this._prefs);

  final SharedPreferences _prefs;

  /// 이미 쓴 무료 횟수(0~[kLoungeBlockInitialFreePlays]). 키가 없으면 0.
  int get used {
    final raw = _prefs.getInt(StorageKeys.loungeBlockFreePlaysUsed) ?? 0;
    return raw.clamp(0, kLoungeBlockInitialFreePlays);
  }

  /// 아직 남은 무료 횟수.
  int get remaining => (kLoungeBlockInitialFreePlays - used).clamp(
    0,
    kLoungeBlockInitialFreePlays,
  );

  /// 무료 1회를 쓰면 true. 남은 횟수가 없으면 저장하지 않고 false.
  Future<bool> consumeOne() async {
    if (remaining <= 0) return false;
    await _prefs.setInt(StorageKeys.loungeBlockFreePlaysUsed, used + 1);
    return true;
  }
}

final loungeBlockFreePlaysRepositoryProvider =
    Provider<LoungeBlockFreePlaysRepository>((ref) {
      return LoungeBlockFreePlaysRepository(
        ref.watch(sharedPreferencesProvider),
      );
    });

/// 화면에서 쓰는 남은 무료 횟수.
class LoungeBlockFreePlaysController extends Notifier<int> {
  @override
  int build() => ref.watch(loungeBlockFreePlaysRepositoryProvider).remaining;

  /// 무료 1회를 쓰고 남은 횟수를 갱신한다.
  Future<bool> consumeOne() async {
    final repo = ref.read(loungeBlockFreePlaysRepositoryProvider);
    final ok = await repo.consumeOne();
    if (ok) {
      state = repo.remaining;
    }
    return ok;
  }
}

final loungeBlockFreePlaysRemainingProvider =
    NotifierProvider<LoungeBlockFreePlaysController, int>(
      LoungeBlockFreePlaysController.new,
    );

/// 입장·다시 하기가 같은 규칙으로 구슬/무료 횟수를 쓴다.
Future<LoungeBlockPlayCharge> chargeLoungeBlockPlay({
  required bool adminFree,
  required int freeRemaining,
  required LoungeBlockFreePlaysController freePlays,
  required HorongOrbController orbs,
}) async {
  if (adminFree) {
    return LoungeBlockPlayCharge.adminFree;
  }
  if (freeRemaining > 0) {
    final ok = await freePlays.consumeOne();
    if (ok) {
      return LoungeBlockPlayCharge.initialFree;
    }
  }
  final spent = await orbs.spend(
    HorongOrbCosts.loungePlay,
    reason: 'lounge_block_play',
    contentId: 'endless',
  );
  return spent ? LoungeBlockPlayCharge.orb : LoungeBlockPlayCharge.insufficient;
}
