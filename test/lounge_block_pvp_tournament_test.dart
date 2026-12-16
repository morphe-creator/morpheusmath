// 친구 8인 순위결정 토너먼트(3라운드 · 1~8위) 엔진·서버 테스트.
import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_tournament_service.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_tournament.dart';

final players = [for (var i = 1; i <= 8; i++) PvpTournamentPlayer(id: 'p$i', name: '친구$i')];

void main() {
  test('8명을 시드로 섞어 8강 4경기(2:2:2:2)를 만든다 · 같은 시드면 같은 대진', () {
    final t = PvpTournament.seeded(players, seed: 42);
    final r1 = t.matchesOf(1);
    expect(r1.length, 4);
    final ids = [
      for (final m in r1) ...[m.a, m.b],
    ];
    expect(ids.toSet(), players.map((p) => p.id).toSet());
    expect(t.matchesOf(2), isEmpty);
    expect(t.currentRound, 1);
    final again = PvpTournament.seeded(players, seed: 42);
    expect([for (final m in again.matchesOf(1)) '${m.a}-${m.b}'], [for (final m in r1) '${m.a}-${m.b}']);
    final orders = {
      for (var s = 0; s < 20; s++)
        PvpTournament.seeded(players, seed: s).matchesOf(1).map((m) => '${m.a}${m.b}').join(),
    };
    expect(orders.length, greaterThan(10), reason: '시드마다 대진이 달라진다(무작위)');
  });

  test('8명이 아니거나 같은 선수가 겹치면 만들 수 없다', () {
    expect(() => PvpTournament.seeded(players.take(7).toList(), seed: 1), throwsArgumentError);
    expect(() => PvpTournament.seeded([...players.take(7), players.first], seed: 1), throwsArgumentError);
  });

  test('3라운드로 1~8위가 모두 정해진다(승자조·패자조 규칙)', () {
    final t = PvpTournament.seeded(players, seed: 7);
    final r1 = {for (final m in t.matchesOf(1)) m.slot: m};
    // 1라운드: 늘 a가 이긴다.
    for (final m in t.matchesOf(1)) {
      t.report(m.slot, winner: m.a, scoreA: 1000, scoreB: 500);
    }
    expect(t.currentRound, 2);
    final ws1 = t.match(PvpTournamentSlot.winnersSemi1)!;
    final ws2 = t.match(PvpTournamentSlot.winnersSemi2)!;
    final ls1 = t.match(PvpTournamentSlot.losersSemi1)!;
    final ls2 = t.match(PvpTournamentSlot.losersSemi2)!;
    expect([ws1.a, ws1.b], [r1[PvpTournamentSlot.r1m1]!.a, r1[PvpTournamentSlot.r1m2]!.a]);
    expect([ws2.a, ws2.b], [r1[PvpTournamentSlot.r1m3]!.a, r1[PvpTournamentSlot.r1m4]!.a]);
    expect([ls1.a, ls1.b], [r1[PvpTournamentSlot.r1m1]!.b, r1[PvpTournamentSlot.r1m2]!.b]);
    expect([ls2.a, ls2.b], [r1[PvpTournamentSlot.r1m3]!.b, r1[PvpTournamentSlot.r1m4]!.b]);
    expect(t.placements, isEmpty);

    // 2라운드: 늘 b가 이긴다.
    for (final m in t.matchesOf(2)) {
      t.report(m.slot, winner: m.b);
    }
    expect(t.currentRound, 3);
    expect(t.match(PvpTournamentSlot.place1)!.involves(ws1.b), isTrue, reason: '2승 → 1·2위전');
    expect(t.match(PvpTournamentSlot.place1)!.involves(ws2.b), isTrue);
    expect(t.match(PvpTournamentSlot.place3)!.involves(ws1.a), isTrue, reason: '1승1패(승자조 패) → 3·4위전');
    expect(t.match(PvpTournamentSlot.place5)!.involves(ls1.b), isTrue, reason: '1승1패(패자조 승) → 5·6위전');
    expect(t.match(PvpTournamentSlot.place7)!.involves(ls2.a), isTrue, reason: '2패 → 7·8위전');

    for (final m in t.matchesOf(3)) {
      t.report(m.slot, winner: m.a);
    }
    expect(t.finished, isTrue);
    expect(t.currentRound, 4);
    final p = t.placements;
    expect(p.length, 8);
    expect(p.values.toSet(), {1, 2, 3, 4, 5, 6, 7, 8});
    expect(p[ws1.b], 1);
    expect(p[ws2.b], 2);
    expect(p[ws1.a], 3);
    expect(p[ws2.a], 4);
    expect(p[ls1.b], 5);
    expect(p[ls2.b], 6);
    expect(p[ls1.a], 7);
    expect(p[ls2.a], 8);
    expect(t.standings.map((x) => x.id).toList(), [ws1.b, ws2.b, ws1.a, ws2.a, ls1.b, ls2.b, ls1.a, ls2.a]);
  });

  test('잘못된 보고는 거절, 중간 상태도 그대로 저장·복원된다', () {
    final t = PvpTournament.seeded(players, seed: 3);
    final m = t.matchesOf(1).first;
    expect(() => t.report(m.slot, winner: 'nobody'), throwsArgumentError);
    expect(() => t.report(PvpTournamentSlot.place1, winner: m.a), throwsStateError);
    t.report(m.slot, winner: m.b, scoreA: 10, scoreB: 20);
    expect(() => t.report(m.slot, winner: m.a), throwsStateError, reason: '이미 끝난 경기');
    expect(t.pendingMatchOf(m.a), isNull);
    expect(t.pendingMatchOf(t.matchesOf(1)[1].a), isNotNull);
    final back = PvpTournament.fromMap(t.toMap());
    expect(back.match(m.slot)!.winner, m.b);
    expect(back.match(m.slot)!.scoreB, 20);
    expect(back.matchesOf(1).map((x) => x.a), t.matchesOf(1).map((x) => x.a));
  });

  test('동점은 최대 콤보 → 보낸 함정 → 시드 순으로 가른다', () {
    expect(PvpTournament.tieBreak(a: 'a', b: 'b', comboA: 5, comboB: 3, sentA: 0, sentB: 9, seed: 1), 'a');
    expect(PvpTournament.tieBreak(a: 'a', b: 'b', comboA: 3, comboB: 3, sentA: 2, sentB: 9, seed: 1), 'b');
    final coin = PvpTournament.tieBreak(a: 'a', b: 'b', comboA: 3, comboB: 3, sentA: 2, sentB: 2, seed: 1);
    expect(coin, PvpTournament.tieBreak(a: 'a', b: 'b', comboA: 3, comboB: 3, sentA: 2, sentB: 2, seed: 1));
  });

  test('빠른 모의 경기는 같은 시드면 같은 결과', () {
    const s = PvpMatchSettings(colors: PvpColorCount.four);
    final a = pvpQuickSim(aId: 'x', bId: 'y', settings: s, seed: 5, maxMoves: 30);
    final b = pvpQuickSim(aId: 'x', bId: 'y', settings: s, seed: 5, maxMoves: 30);
    expect(a.a.score, b.a.score);
    expect(a.b.score, b.b.score);
    expect(a.a.score + a.b.score, greaterThan(0));
  });

  for (final kind in ['인메모리', 'Firestore 문서(메모리 저장소)']) {
    test('$kind 토너먼트 서버: 8명 모으기 → 방장 시작 → 경기 보고 → 1~8위', () async {
      final store = MemoryPvpDocStore();
      final shared = PvpTournamentMemoryHub();
      PvpTournamentService svc(String uid) =>
          kind == '인메모리' ? InMemoryPvpTournamentService(uid, hub: shared) : FirestorePvpTournamentService(store, uid);
      final host = svc('p1');
      final t = await host.create(name: '친구1', settings: const PvpMatchSettings());
      expect(t.players.length, 1);
      await expectLater(host.start(t.code, seed: 1), throwsStateError, reason: '8명 전에는 시작 불가');
      for (var i = 2; i <= 8; i++) {
        await svc('p$i').join(t.code.toLowerCase(), name: '친구$i');
      }
      await expectLater(svc('p9').join(t.code, name: '친구9'), throwsStateError);
      await expectLater(svc('p2').start(t.code, seed: 1), throwsStateError, reason: '방장만 시작');
      var cur = await host.start(t.code, seed: 99);
      expect(cur.bracket!.matchesOf(1).length, 4);
      final seen = <PvpTournamentLobby>[];
      final sub = svc('p5').watch(t.code).listen(seen.add);
      for (var round = 1; round <= 3; round++) {
        for (final m in cur.bracket!.matchesOf(round)) {
          cur = await svc(m.a).report(t.code, m.slot, winner: m.a, scoreA: 100, scoreB: 50);
        }
      }
      await pumpEventQueue();
      expect(cur.bracket!.finished, isTrue);
      expect(cur.bracket!.standings.length, 8);
      expect(seen.last.bracket!.finished, isTrue, reason: '다른 친구 화면에도 실시간 반영');
      expect(pvpTournamentRoomCode(t.code, PvpTournamentSlot.place1), '${t.code}09');
      await sub.cancel();
    });
  }
}
