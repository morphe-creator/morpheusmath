/// 대전모드 입장 규칙과 서버 선택.
///
/// - 일반전: 호롱의 구슬 1개(블록게임 무한 모드와 같은 값, [HorongOrbCosts.loungePlay]).
/// - 친선전·AI 연습·친구 토너먼트(친선): 무료.
/// - 개발자 계정([horongOrbAdminBypassProvider])은 언제나 무료.
/// - 무한 모드의 「초기 무료 3회」는 대전에서 쓰지 않는다(무한 모드 전용).
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

enum PvpEntryCharge { adminFree, free, orb, insufficient }

/// 경기 종류별 구슬 값.
int pvpEntryCost(PvpMatchMode mode) => mode == PvpMatchMode.ranked ? HorongOrbCosts.loungePlay : 0;

/// 입장 버튼 옆 안내.
String pvpEntryLabel(PvpMatchMode mode, {required bool adminFree}) {
  if (adminFree) return '개발자 무료';
  final cost = pvpEntryCost(mode);
  return cost == 0 ? '무료' : '구슬 $cost개';
}

Future<PvpEntryCharge> chargePvpEntry({
  required PvpMatchMode mode,
  required bool adminFree,
  required HorongOrbController orbs,
}) async {
  if (adminFree) return PvpEntryCharge.adminFree;
  final cost = pvpEntryCost(mode);
  if (cost == 0) return PvpEntryCharge.free;
  final ok = await orbs.spend(cost, reason: 'lounge_block_pvp', contentId: mode.id);
  return ok ? PvpEntryCharge.orb : PvpEntryCharge.insufficient;
}

/// 이 기기에서만 쓰는 인메모리 서버(오프라인·AI 연습).
final pvpLocalServerProvider = Provider<PvpMemoryServer>((ref) {
  final s = PvpMemoryServer();
  ref.onDispose(s.dispose);
  return s;
});

/// 친구와 하는 온라인 대전 서버. 로그인·Firebase 준비가 되면 Firestore, 아니면 null(온라인 방 비활성).
final pvpOnlineRoomServiceProvider = Provider<PvpRoomService?>((ref) {
  final uid = ref.watch(loungeBlockSignedInUidProvider);
  if (uid == null || uid.isEmpty) return null;
  return FirestorePvpRoomService.cloud(FirebaseFirestore.instance, uid);
});

/// AI 연습에서 내 쪽이 쓰는 인메모리 서버 클라이언트.
final pvpLocalRoomServiceProvider = Provider<PvpRoomService>((ref) {
  return InMemoryPvpRoomService(ref.watch(pvpLocalServerProvider), 'me');
});
