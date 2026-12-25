/// 대전 한 판 준비(호롱이와 대결 / 온라인 방). 화면과 테스트가 같은 경로로 경기를 만든다.
library;

import 'dart:math' as math;
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

/// 방 코드에서 만든 씨앗. 두 선수가 같은 순서의 손패를 받아 공정하다.
int pvpSeedFor(String code) {
  var h = 17;
  for (final c in code.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

class PvpPracticeSetup {
  const PvpPracticeSetup(this.controller, this.ai, this.server, [this.level]);
  final PvpMatchController controller;
  final PvpAiOpponent ai;
  final PvpMemoryServer server;

  /// 「호롱이와 대결」 단계(없으면 기존 AI 연습).
  final PvpHorongLevel? level;

  /// 대전 화면에 넘길 AI 배치 간격. 단계가 없으면 기존 1.5초.
  Duration get aiInterval =>
      level?.interval ?? const Duration(milliseconds: 1500);
}

/// 「호롱이와 대결」(AI 모의 대전): 인메모리 서버에 나와 호롱이가 방을 만들고 들어가 준비까지 마친 상태로 돌려준다.
///
/// [horongLevel]을 주면 상대 이름은 「호롱 Lv.N」, 평가·속도는 그 단계 값을 쓴다.
Future<PvpPracticeSetup> createPvpPracticeMatch({
  required PvpMatchSettings settings,
  required String myName,
  String? aiName,
  PvpPlayerStats? myStats,
  int? seed,
  double aiSkill = 0.7,
  PvpHorongLevel? horongLevel,
}) async {
  final name = aiName ?? horongLevel?.displayName ?? '호롱 AI';
  final server = PvpMemoryServer(random: math.Random(seed));
  final me = InMemoryPvpRoomService(server, 'me');
  final ai = InMemoryPvpRoomService(server, 'ai');
  final room = await me.createRoom(settings: settings, displayName: myName);
  await ai.joinByCode(
    room.code,
    displayName: name,
    expectedRule: settings.rule,
  );
  await me.setReady(room.code, true);
  await ai.setReady(room.code, true);
  final s = seed ?? pvpSeedFor(room.code);
  final stats = myStats ?? PvpPlayerStats.friendlyStandard;
  final controller = PvpMatchController(
    settings: settings,
    service: me,
    roomCode: room.code,
    opponentUid: 'ai',
    board: LoungePvpBoard(
      colorCount: settings.colors.count,
      stats: stats,
      random: math.Random(s),
      skillRandom: math.Random(s + 17),
    ),
    myName: myName,
    opponentName: name,
  );
  final aiController = PvpMatchController(
    settings: settings,
    service: ai,
    roomCode: room.code,
    opponentUid: 'me',
    board: LoungePvpBoard(
      colorCount: settings.colors.count,
      stats: PvpPlayerStats.friendlyStandard,
      random: math.Random(s),
      skillRandom: math.Random(s + 17),
    ),
    myName: name,
    opponentName: myName,
  );
  return PvpPracticeSetup(
    controller,
    PvpAiOpponent(
      controller: aiController,
      random: math.Random(s + 1),
      skill: horongLevel?.skill ?? aiSkill,
      horongLevel: horongLevel,
    ),
    server,
    horongLevel,
  );
}

/// 온라인 방(Firestore 또는 오프라인 인메모리)에서 내 쪽 진행기를 만든다.
PvpMatchController createPvpRoomMatch({
  required PvpRoomService service,
  required PvpRoomState room,
  required PvpPlayerStats myStats,
  List<LoungeEquippedSkill> mySkills = const [
    LoungeEquippedSkill(LoungeSkillKind.red, 1),
  ],
}) {
  final me = room.player(service.myUid);
  final opp = room.opponentOf(service.myUid);
  return PvpMatchController(
    settings: room.settings,
    service: service,
    roomCode: room.code,
    opponentUid: opp?.uid ?? '',
    board: LoungePvpBoard(
      colorCount: room.settings.colors.count,
      stats: myStats,
      random: math.Random(pvpSeedFor(room.code)),
      skillRandom: math.Random(pvpSeedFor(room.code) + 17),
      equippedSkills: room.settings.mode == PvpMatchMode.ranked
          ? mySkills
          : PvpRules.standardSkills,
    ),
    myName: me?.name ?? '나',
    opponentName: opp?.name ?? '상대',
  );
}
