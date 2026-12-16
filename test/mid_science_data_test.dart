// 중등 과학: 자료 무결성 · 보기 순서 · 진도 키 · 보상 훅.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_catalog.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_progress.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_rewards.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_flow.dart';

import 'mid_science_test_utils.dart';

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

void main() {
  final units = MidSciCatalog.allUnits;

  group('구성', () {
    test('중1~중3, 학년마다 4~6단원, 합계 15~18단원', () {
      expect(MidSciCatalog.grades.map((g) => g.grade), [1, 2, 3]);
      for (final g in MidSciCatalog.grades) {
        expect(g.units.length, inInclusiveRange(4, 6));
        for (final u in g.units) {
          expect(u.grade, g.grade);
        }
      }
      expect(units.length, inInclusiveRange(15, 18));
    });

    test('id · 코드 · 진도 키 접두', () {
      final ids = <String>{};
      for (final u in units) {
        expect(u.id, matches(RegExp('^mid_sci_g${u.grade}_u${u.number.toString().padLeft(2, '0')}\$')));
        expect(u.code, '중과${u.grade}-${u.number.toString().padLeft(2, '0')}');
        expect(ids.add(u.id), isTrue);
        for (final k in [MidSciKeys.concept(u.id), MidSciKeys.set(u.id, 1), MidSciKeys.set(u.id, 2), MidSciKeys.game(u.id)]) {
          expect(k, startsWith('mid_sci_g${u.grade}_'));
          expect(MidSciKeys.owns(k), isTrue);
        }
      }
    });

    test('WebP 그림: 있음 · 150KB 이하 · RIFF/WEBP', () {
      final all = <String>{'assets/images/mid_science/common/horong_avatar.webp'};
      for (final u in units) {
        expect(u.arts, isNotEmpty);
        all.addAll(u.arts);
        for (final s in u.steps) {
          expect(s.art, inInclusiveRange(0, u.arts.length - 1));
        }
      }
      for (final p in all) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: p);
        final b = f.readAsBytesSync();
        expect(b.length, lessThanOrEqualTo(150 * 1024), reason: p);
        expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP');
      }
      expect(all.length - 1, inInclusiveRange(18, 24));
    });
  });

  group('개념 대화', () {
    test('장면 먼저 → 공식은 3번째 스텝부터, 호롱이가 묻고 학생이 고르는 비율 높음', () {
      var interactive = 0;
      var total = 0;
      for (final u in units) {
        final s = u.steps;
        expect(s.length, inInclusiveRange(7, 9), reason: u.code);
        expect(s.first.kind, MidSciStepKind.talk);
        expect(s.last.kind, MidSciStepKind.finale);
        expect(s[0].formula, isNull, reason: u.code);
        expect(s[1].formula, isNull, reason: u.code);
        expect(s.any((e) => e.formula != null), isTrue, reason: u.code);
        expect(s.where((e) => e.kind == MidSciStepKind.check).length, greaterThanOrEqualTo(2));
        for (final st in s) {
          total++;
          if (st.replies.isNotEmpty) interactive++;
          expect(st.lines.length, inInclusiveRange(1, 3));
          expect(st.caption.length, inInclusiveRange(1, 20));
          if (st.kind == MidSciStepKind.check) {
            expect(st.replies.length, greaterThanOrEqualTo(3));
            expect(st.replies.where((r) => r.correct == true).length, 1, reason: st.id);
          }
          if (st.kind == MidSciStepKind.talk) expect(st.replies.length, 2, reason: st.id);
        }
      }
      expect(interactive / total, greaterThan(0.8));
    });
  });

  group('5지선다', () {
    test('보기 5개 · 중복 없음 · 정답 범위 · 해설', () {
      final prompts = <String>{};
      final pos = List.filled(5, 0);
      for (final u in units) {
        expect(u.sets.length, 2);
        for (final set in u.sets) {
          expect(set.problems.length, 6);
          for (final p in set.problems) {
            expect(p.choices.length, 5, reason: p.id);
            expect(p.choices.map((c) => c.replaceAll(RegExp(r'\s'), '')).toSet().length, 5, reason: p.id);
            expect(p.answer, inInclusiveRange(0, 4));
            expect(p.explain.length, greaterThanOrEqualTo(20), reason: p.id);
            expect(prompts.add(p.prompt + (p.table?.rows.toString() ?? '') + (p.graph?.series.map((s) => s.ys).toString() ?? '')), isTrue, reason: p.id);
            pos[p.answer]++;
            if (p.kind == MidSciProblemKind.graph) expect(p.graph, isNotNull, reason: p.id);
            if (p.kind == MidSciProblemKind.table) expect(p.table, isNotNull, reason: p.id);
          }
        }
      }
      final n = pos.reduce((a, b) => a + b);
      for (final c in pos) {
        expect(c / n, inInclusiveRange(0.15, 0.25));
      }
    });

    test('수 보기는 오름차순(elem_choice_order 규칙)', () {
      var numeric = 0;
      for (final u in units) {
        for (final set in u.sets) {
          for (final p in set.problems) {
            final xs = midSciNumericChoices(p.choices);
            if (xs == null) continue;
            numeric++;
            for (var i = 1; i < xs.length; i++) {
              expect(xs[i], greaterThan(xs[i - 1]), reason: '${p.id} ${p.choices}');
            }
          }
        }
      }
      expect(numeric, greaterThan(40));
    });

    test('분수 보기는 기약분수 + 발문에 (기약분수로)', () {
      final frac = RegExp(r'^(\d+)/(\d+)$');
      for (final u in units) {
        for (final set in u.sets) {
          for (final p in set.problems) {
            final fs = p.choices.map(frac.firstMatch).whereType<RegExpMatch>().toList();
            if (fs.isEmpty) continue;
            expect(p.prompt, contains('(기약분수로)'), reason: p.id);
            for (final m in fs) {
              expect(_gcd(int.parse(m.group(1)!), int.parse(m.group(2)!)), 1, reason: '${p.id} ${m.group(0)}');
            }
          }
        }
      }
    });

    test('학년마다 변인 통제·그래프·표·함정·계산·자료 비교 유형이 모두 있음, 연습 2는 4유형 이상', () {
      for (final g in MidSciCatalog.grades) {
        final kinds = {for (final u in g.units) for (final s in u.sets) for (final p in s.problems) p.kind};
        expect(kinds, containsAll(MidSciProblemKind.values.where((k) => k != MidSciProblemKind.concept)));
        for (final u in g.units) {
          expect(u.sets[1].problems.map((p) => p.kind).toSet().length, greaterThanOrEqualTo(4), reason: u.code);
        }
      }
    });

    test('표·그래프 자료 모양', () {
      for (final u in units) {
        for (final set in u.sets) {
          for (final p in set.problems) {
            final t = p.table;
            if (t != null) {
              for (final r in t.rows) {
                expect(r.length, t.headers.length, reason: p.id);
              }
            }
            final gr = p.graph;
            if (gr != null) {
              for (final s in gr.series) {
                expect(s.xs.length, s.ys.length);
                for (var i = 1; i < s.xs.length; i++) {
                  expect(s.xs[i], greaterThan(s.xs[i - 1]), reason: p.id);
                }
              }
            }
          }
        }
      }
    });
  });

  group('인터랙션', () {
    test('학년마다 3종 이상, 게임 자료 일관성', () {
      for (final g in MidSciCatalog.grades) {
        expect(g.units.map((u) => u.game.runtimeType).toSet().length, greaterThanOrEqualTo(3), reason: g.title);
      }
      for (final u in units) {
        expect(u.game.id, '${u.id}_game');
        switch (u.game) {
          case final MidSciLabGame g:
            expect(g.rounds.length, greaterThanOrEqualTo(2));
            for (final r in g.rounds) {
              final hits = g.values.where((v) => (g.model.compute(r.params, v) - r.target).abs() < 1e-6).toList();
              expect(hits, [r.answer], reason: '${g.id} ${r.prompt}');
            }
          case final MidSciSortGame g:
            expect(g.items.map((e) => e.text).toSet().length, g.items.length);
            for (var b = 0; b < g.bins.length; b++) {
              expect(g.items.where((e) => e.bin == b).length, greaterThanOrEqualTo(2), reason: g.id);
            }
          case final MidSciMatchGame g:
            expect(g.pairs.map((e) => e.$1).toSet().length, g.pairs.length);
            expect(g.pairs.map((e) => e.$2).toSet().length, g.pairs.length);
          case final MidSciOrderGame g:
            expect(g.items.toSet().length, g.items.length);
            expect(midSciShuffle(g.items, g.id), isNot(orderedEquals(g.items)));
        }
      }
    });

    test('별 규칙', () {
      expect(midSciStarsFor(0), 3);
      expect(midSciStarsFor(2), 2);
      expect(midSciStarsFor(3), 1);
    });
  });

  group('보상 훅', () {
    test('게임 별 2개 이상 첫 회만 구슬 +1, 단원 완료 구슬 +2 + 공용 아이템(한 번만)', () async {
      final env = await MidSciTestEnv.create();
      final hook = MidSciRewardHook(earnOrb: env.wallet.earn, items: env.items);
      final u = units.first;
      expect(await hook.onGameFinished(u, 1), isNull);
      expect(await hook.onGameFinished(u, 2), '호롱의 구슬 +1');
      expect(await hook.onGameFinished(u, 3), isNull);
      expect(env.wallet.balance, 1);
      final r = await hook.onUnitCompleted(u);
      expect(r, contains('호롱의 구슬 +2'));
      expect(await hook.onUnitCompleted(u), isNull);
      expect(env.wallet.balance, 3);
      expect(env.items.granted.values.single.itemId, startsWith('play_item.'));
      expect(env.wallet.keys, {'mid-sci-game:${u.id}', 'mid-sci-unit-complete:${u.id}'});
    });

    test('기본 sink는 아이템을 주지 않음(인벤토리 없음)', () async {
      final env = await MidSciTestEnv.create();
      final hook = MidSciRewardHook(earnOrb: env.wallet.earn);
      expect(await hook.onUnitCompleted(units[3]), '호롱의 구슬 +2');
    });

    test('공용 아이템 id는 블록깨기 공용 3종', () {
      final ids = {for (final u in units) MidSciRewards.dropFor(u).itemId};
      expect(ids, {'play_item.voyage_shield', 'play_item.tailwind_boost', 'play_item.lucky_compass'});
    });

    test('기본 provider는 앱 지갑(HorongOrbController.earn)에 연결 · dedupe', () async {
      final env = await MidSciTestEnv.create();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(env.prefs)]);
      addTearDown(c.dispose);
      final hook = c.read(midSciRewardHookProvider);
      final u = units.last;
      expect(await hook.onGameFinished(u, 3), isNotNull);
      expect(await hook.onUnitCompleted(u), isNotNull);
      expect(await hook.onUnitCompleted(u), isNull);
      final w = c.read(horongOrbControllerProvider);
      expect(w.balance, 3);
      expect(w.hasClaimed('mid-sci-unit-complete:${u.id}'), isTrue);
    });
  });

  group('진도', () {
    test('최고 점수만 저장 · 완료 판정 · 키 이름공간', () async {
      final env = await MidSciTestEnv.create({'science_best_scores': 'keep', 'study_ui_v1:left': 1.2});
      final u = units[7];
      final s = env.store;
      expect((await s.load(u)).doneSteps, 0);
      await s.markConcept(u);
      await s.saveSet(u, 1, 5);
      await s.saveSet(u, 1, 3);
      await s.saveGame(u, 2);
      await s.saveSet(u, 2, 3);
      var p = await s.load(u);
      expect(p.setBest, [5, 3]);
      expect(p.complete, isFalse);
      await s.saveSet(u, 2, 4);
      p = await s.load(u);
      expect(p.complete, isTrue);
      final mine = env.prefs.getKeys().where((k) => k.startsWith('mid_sci')).toList();
      expect(mine, hasLength(4));
      expect(mine.every(MidSciKeys.owns), isTrue);
      expect(env.prefs.getString('science_best_scores'), 'keep');
      expect(env.prefs.getDouble('study_ui_v1:left'), 1.2);
    });
  });
}
