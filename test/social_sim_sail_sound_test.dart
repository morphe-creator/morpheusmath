// 「대항해 모페 거상」 소리 테스트: BGM·효과음 슬롯, 켜기/끄기·음량, 안전한 무음 폴백, 이벤트 지점 연결.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_sound.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kT0 = 1798761600000;

class _Clock {
  int now = kT0;
}

/// 호출 기록만 남기는 가짜 재생기.
class _FakeBackend implements SailAudioBackend {
  final List<String> calls = [];
  bool throwAlways = false;

  Future<void> _rec(String s) async {
    calls.add(s);
    if (throwAlways) throw StateError('plugin missing');
  }

  @override
  Future<void> playBgm(String asset, double volume) => _rec('bgm:$asset:${volume.toStringAsFixed(2)}');
  @override
  Future<void> setBgmVolume(double volume) => _rec('vol:${volume.toStringAsFixed(2)}');
  @override
  Future<void> pauseBgm() => _rec('pause');
  @override
  Future<void> resumeBgm() => _rec('resume');
  @override
  Future<void> stopBgm() => _rec('stop');
  @override
  Future<void> playSfx(String asset, double volume) => _rec('sfx:$asset:${volume.toStringAsFixed(2)}');
  @override
  Future<void> dispose() => _rec('dispose');
}

Future<SharedPreferences> _prefs([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues(init);
  return SharedPreferences.getInstance();
}

Future<(SailController, _Clock, SailSoundController, _FakeBackend)> _make({int seed = 20261203, Map<String, Object> prefsInit = const {}, int unlockedLevel = 1}) async {
  final prefs = await _prefs(prefsInit);
  final clock = _Clock();
  final backend = _FakeBackend();
  final sound = SailSoundController(backend: backend, prefs: prefs);
  final c = SailController(
    repo: SailRepository(prefs),
    notifier: SailInAppNotifier(),
    isDeveloper: true,
    clock: () => clock.now,
    initial: SailEngine.newState(seed: seed, nowMs: kT0, unlockedLevel: unlockedLevel),
    autoTick: false,
    sound: sound,
  );
  return (c, clock, sound, backend);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _pump(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(1280, 800);
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, home: home));
  await _settle(t);
}

void main() {
  group('파일·슬롯', () {
    test('BGM 1개 + 효과음 7개 슬롯의 파일 이름이 정해진 대로예요', () {
      expect(kSailBgmAsset, 'assets/audio/social_sim/sail_bgm.mp3');
      expect(SailSfx.values.map((s) => s.fileName).toList(), [
        'sfx_tap.mp3',
        'sfx_depart.mp3',
        'sfx_coin.mp3',
        'sfx_haggle_ok.mp3',
        'sfx_haggle_fail.mp3',
        'sfx_arrive.mp3',
        'sfx_alert.mp3',
      ]);
    });

    test('동봉한 오디오 파일이 모두 있고 비어 있지 않아요(BGM은 2MB 이하)', () {
      final bgm = File(kSailBgmAsset);
      expect(bgm.existsSync(), isTrue);
      expect(bgm.lengthSync(), inInclusiveRange(100 * 1024, 2 * 1024 * 1024));
      for (final s in SailSfx.values) {
        final f = File(s.asset);
        expect(f.existsSync(), isTrue, reason: s.asset);
        expect(f.lengthSync(), greaterThan(500), reason: s.asset);
        expect(f.lengthSync(), lessThan(100 * 1024), reason: s.asset);
      }
    });
  });

  group('SailSoundController', () {
    test('들어가면 BGM이 켜지고(설정대로 음량), 나가면 멈춰요', () async {
      final prefs = await _prefs();
      final b = _FakeBackend();
      final s = SailSoundController(backend: b, prefs: prefs);
      await s.enter();
      expect(b.calls, ['bgm:$kSailBgmAsset:0.50']);
      expect(s.bgmPlaying, isTrue);
      await s.exit();
      expect(b.calls.last, 'stop');
      expect(s.bgmPlaying, isFalse);
    });

    test('BGM 끄기/켜기·음량이 즉시 반영되고 저장돼요', () async {
      final prefs = await _prefs();
      final b = _FakeBackend();
      final s = SailSoundController(backend: b, prefs: prefs);
      await s.enter();
      await s.setBgmVolume(0.3);
      expect(b.calls.last, 'vol:0.30');
      await s.setBgmOn(false);
      expect(s.bgmPlaying, isFalse);
      expect(b.calls.last, 'pause');
      await s.setBgmOn(true);
      expect(b.calls.last, startsWith('bgm:'));
      expect(prefs.getBool(SailSoundSettings.kBgmOn), isTrue);
      expect(prefs.getDouble(SailSoundSettings.kBgmVol), 0.3);
      // 다시 열면 저장한 값으로 시작해요
      final s2 = SailSoundController(backend: _FakeBackend(), prefs: prefs);
      expect(s2.settings.bgmVolume, 0.3);
      expect(s2.settings.bgmOn, isTrue);
    });

    test('BGM이 꺼져 있으면 들어가도 틀지 않아요', () async {
      final prefs = await _prefs({SailSoundSettings.kBgmOn: false});
      final b = _FakeBackend();
      final s = SailSoundController(backend: b, prefs: prefs);
      await s.enter();
      expect(b.calls, isEmpty);
    });

    test('앱이 뒤로 가면 멈추고 돌아오면 이어서 틀어요', () async {
      final prefs = await _prefs();
      final b = _FakeBackend();
      final s = SailSoundController(backend: b, prefs: prefs);
      await s.enter();
      await s.setForeground(false);
      expect(b.calls.last, 'pause');
      await s.setForeground(true);
      expect(b.calls.last, startsWith('bgm:'));
    });

    test('효과음: 켜짐·음량 0 아님일 때만 재생, 끄면 조용해요', () async {
      final prefs = await _prefs();
      final b = _FakeBackend();
      final s = SailSoundController(backend: b, prefs: prefs);
      s.play(SailSfx.coin);
      await Future<void>.delayed(Duration.zero);
      expect(b.calls, ['sfx:${SailSfx.coin.asset}:0.80']);
      await s.setSfxVolume(0.4);
      s.play(SailSfx.tap);
      await Future<void>.delayed(Duration.zero);
      expect(b.calls.last, 'sfx:${SailSfx.tap.asset}:0.40');
      await s.setSfxOn(false);
      final n = b.calls.length;
      s.play(SailSfx.alert);
      await Future<void>.delayed(Duration.zero);
      expect(b.calls.length, n);
      expect(prefs.getBool(SailSoundSettings.kSfxOn), isFalse);
      // BGM과 효과음은 따로 움직여요
      await s.enter();
      expect(s.bgmPlaying, isTrue);
    });

    test('저장값이 없으면 앱 소리 설정을 처음 값으로 써요', () async {
      final prefs = await _prefs({
        'background_music_enabled': false,
        'background_music_volume': 0.2,
        'sound_effects_enabled': false,
      });
      final s = SailSoundController(prefs: prefs);
      expect(s.settings.bgmOn, isFalse);
      expect(s.settings.bgmVolume, 0.2);
      expect(s.settings.sfxOn, isFalse);
    });

    test('재생기가 예외를 던져도(플러그인·파일 없음) 게임은 멈추지 않아요', () async {
      final prefs = await _prefs();
      final b = _FakeBackend()..throwAlways = true;
      final s = SailSoundController(backend: b, prefs: prefs);
      await s.enter();
      s.play(SailSfx.depart);
      await s.setBgmOn(false);
      await s.setBgmOn(true);
      await s.setBgmVolume(0.9);
      await s.exit();
      s.dispose();
      expect(true, isTrue); // 여기까지 예외 없이 왔어요
    });

    test('앱 전체 배경음 연결 지점: BGM 시작 때 멈추고 끝날 때 다시 켜요(예외가 나도 안전)', () async {
      final prefs = await _prefs();
      final log = <String>[];
      final s = SailSoundController(
        backend: _FakeBackend(),
        prefs: prefs,
        onGameBgmStart: () => log.add('app-pause'),
        onGameBgmStop: () => log.add('app-resume'),
      );
      await s.enter();
      expect(log, ['app-pause']);
      await s.setBgmOn(false);
      expect(log, ['app-pause', 'app-resume']);
      await s.setBgmOn(true);
      await s.exit();
      expect(log, ['app-pause', 'app-resume', 'app-pause', 'app-resume']);
      final bad = SailSoundController(
        backend: _FakeBackend(),
        prefs: prefs,
        onGameBgmStart: () => throw StateError('boom'),
      );
      await bad.enter();
      expect(bad.bgmPlaying, isTrue);
    });

    test('아무 백엔드를 안 넣으면 무음 폴백으로 조용히 동작해요', () async {
      final s = SailSoundController();
      await s.enter();
      s.play(SailSfx.tap);
      await s.setBgmOn(false);
      await s.exit();
      expect(s.played, [SailSfx.tap]);
    });
  });

  group('이벤트 지점 연결', () {
    test('사고팔기→코인, 흥정→성공/거절음, 출항→출항음', () async {
      final (c, _, s, _) = await _make(unlockedLevel: 2);
      addTearDown(c.dispose);
      c.buy('sugar', 10);
      expect(s.played, [SailSfx.coin]);
      c.sell('sugar', 2);
      expect(s.played.last, SailSfx.coin);
      c.haggle(5);
      expect(s.played.last, anyOf(SailSfx.haggleOk, SailSfx.haggleFail));
      final ship = c.state.ships.first;
      final r = c.launch(SailPlan(
        origin: 'lisbon',
        dest: 'london',
        routeId: 'lis-lon-safe',
        shipId: ship.id,
        cargo: const {'sugar': 8},
        crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew),
      ));
      expect(r.ok, isTrue, reason: r.error);
      expect(s.played.last, SailSfx.depart);
    });

    test('판매가·차별화 판매에서 팔린 게 있으면 코인음', () async {
      final (c, _, s, _) = await _make();
      addTearDown(c.dispose);
      c.buy('sugar', 10);
      s.played.clear();
      final r = c.sellPriced('sugar', 4, SailPriceTier.market, SailDiffStrategy.none);
      expect(r.sale.ok, isTrue);
      expect(s.played, [SailSfx.coin]);
    });

    test('위험 사건(해적·폭풍 등)이 드러나면 경고음, 도착하면 도착음', () async {
      for (var seed = 1; seed < 400; seed++) {
        // At Lv1 all weather/raid dangers are deliberately disabled.
        // Search at the first level with weather hazards, with real cargo.
        final (c, clock, s, _) = await _make(seed: seed, unlockedLevel: 2);
        expect(c.buy('sugar', 4).ok, isTrue);
        final ship = c.state.ships.first;
        final r = c.engine.launch(
          SailPlan(
            origin: 'lisbon',
            dest: 'london',
            routeId: 'lis-lon-safe',
            shipId: ship.id,
            cargo: const {'sugar': 4},
            crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew),
          ),
          c.now(),
        );
        if (!r.ok) {
          c.dispose();
          continue;
        }
        final v = c.state.voyages.first;
        final danger = v.events.any(sailIsDangerEvent);
        if (!danger || v.encounter != null) {
          c.dispose();
          continue;
        }
        clock.now = v.arriveMs + 1000;
        c.tick();
        expect(s.played, contains(SailSfx.alert), reason: 'seed $seed');
        expect(s.played, contains(SailSfx.arrive));
        c.dispose();
        return;
      }
      fail('위험 사건이 있는 항해를 찾지 못했어요');
    });
  });

  group('화면: 소리 설정', () {
    testWidgets('위쪽 소리 버튼 → 팝업에서 BGM·효과음을 따로 켜고 끄고 음량을 바꿔요', (t) async {
      final (c, _, s, b) = await _make();
      addTearDown(c.dispose);
      await _pump(t, SailGameScreen(controller: c));
      expect(s.bgmPlaying, isTrue); // 화면에 들어오면 BGM 시작
      expect(b.calls.first, startsWith('bgm:'));

      await t.tap(find.byKey(const ValueKey('sail-open-sound')));
      await _settle(t);
      expect(find.byKey(const ValueKey('sail-sound-dialog')), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('sail-bgm-switch')));
      await _settle(t);
      expect(s.settings.bgmOn, isFalse);
      expect(s.bgmPlaying, isFalse);
      expect(s.settings.sfxOn, isTrue); // 효과음은 그대로

      await t.tap(find.byKey(const ValueKey('sail-sfx-switch')));
      await _settle(t);
      expect(s.settings.sfxOn, isFalse);

      await t.tap(find.byKey(const ValueKey('sail-sfx-switch')));
      await _settle(t);
      expect(s.settings.sfxOn, isTrue);
      await t.tap(find.byKey(const ValueKey('sail-sfx-test')));
      await _settle(t);
      expect(s.played.last, SailSfx.coin);

      final slider = find.byKey(const ValueKey('sail-sfx-volume'));
      await t.drag(slider, const Offset(-400, 0));
      await _settle(t);
      expect(s.settings.sfxVolume, lessThan(0.8));

      await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
      await _settle(t);
      expect(find.byKey(const ValueKey('sail-sound-dialog')), findsNothing);
    });

    testWidgets('선술집 패널에서도 같은 소리 설정을 쓸 수 있고, 나가면 BGM이 멈춰요', (t) async {
      final (c, _, s, b) = await _make();
      addTearDown(c.dispose);
      await _pump(t, SailGameScreen(controller: c));
      await t.tap(find.byKey(const ValueKey('sail-rail-tavern')));
      await _settle(t);
      expect(s.played, contains(SailSfx.tap)); // 메뉴 클릭음
      final bgmSwitch = find.byKey(const ValueKey('sail-bgm-switch'));
      final tavern = find.byType(SailTavernPanel);
      expect(tavern, findsOneWidget);
      // The panel uses a lazy ListView. Scroll until the sound controls
      // below rumors, banking and lodging are actually built.
      final scroll = find.descendant(of: tavern, matching: find.byType(Scrollable));
      expect(scroll, findsOneWidget);
      if (bgmSwitch.evaluate().isEmpty) {
        await t.scrollUntilVisible(bgmSwitch, 180, scrollable: scroll);
      }
      expect(bgmSwitch, findsOneWidget);
      await t.ensureVisible(bgmSwitch);
      await _settle(t);
      await t.tap(bgmSwitch);
      await _settle(t);
      expect(s.settings.bgmOn, isFalse);
      await t.tap(find.byKey(const ValueKey('sail-bgm-switch')));
      await _settle(t);
      expect(s.bgmPlaying, isTrue);
      // 화면에서 나가기
      await t.pumpWidget(const MaterialApp(home: SizedBox()));
      await _settle(t);
      expect(s.bgmPlaying, isFalse);
      expect(b.calls.contains('stop'), isTrue);
    });

    testWidgets('소리 컨트롤러가 없어도(테스트 환경) 화면이 문제없이 열려요', (t) async {
      final prefs = await _prefs();
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => kT0,
        initial: SailEngine.newState(seed: 7, nowMs: kT0),
        autoTick: false,
      );
      addTearDown(c.dispose);
      await _pump(t, SailGameScreen(controller: c));
      expect(find.byKey(const ValueKey('sail-open-sound')), findsNothing);
      expect(t.takeException(), isNull);
    });
  });
}
