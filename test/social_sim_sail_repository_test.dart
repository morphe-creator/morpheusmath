import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int _t0 = 1798761600000;

String _record(int atMs) => jsonEncode(
  SailBestRecord(profit: 10, grade: 'D', seasonNo: 1, atMs: atMs).toJson(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('정상 저장은 그대로 불러오고 손상 표시·백업을 남기지 않아요', () async {
    final state = SailEngine.newState(seed: 7, nowMs: _t0);
    SharedPreferences.setMockInitialValues({
      SailRepository.stateKey: jsonEncode(state.toJson()),
    });
    final repo = SailRepository(await SharedPreferences.getInstance());
    final loaded = repo.load();
    expect(loaded, isNotNull);
    expect(loaded!.seed, 7);
    expect(repo.lastLoadCorrupt, isFalse);
    expect(repo.corruptBackup(), isNull);
  });

  test('손상된 저장은 원본을 백업 키에 보존하고 손상으로 표시해요', () async {
    const broken = '{"seed": 7, "gold": ';
    SharedPreferences.setMockInitialValues({SailRepository.stateKey: broken});
    final prefs = await SharedPreferences.getInstance();
    final repo = SailRepository(prefs);
    expect(repo.load(), isNull);
    expect(repo.lastLoadCorrupt, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getString(SailRepository.corruptBackupKey), broken);
  });

  test('저장이 객체가 아니거나 필수 값이 빠져도 손상으로 처리하고 백업해요', () async {
    for (final broken in ['[1, 2, 3]', '{"seed": "x"}', '{"seed": 1}']) {
      SharedPreferences.setMockInitialValues({SailRepository.stateKey: broken});
      final prefs = await SharedPreferences.getInstance();
      final repo = SailRepository(prefs);
      expect(repo.load(), isNull, reason: broken);
      expect(repo.lastLoadCorrupt, isTrue, reason: broken);
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString(SailRepository.corruptBackupKey), broken);
    }
  });

  test('저장이 아예 없으면 손상으로 보지 않아요', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SailRepository(await SharedPreferences.getInstance());
    expect(repo.load(), isNull);
    expect(repo.lastLoadCorrupt, isFalse);
    expect(repo.corruptBackup(), isNull);
  });

  test('컨트롤러는 손상 저장을 알리고, 새 게임이 덮어써도 원본 백업은 남아요', () async {
    const broken = 'not json at all';
    SharedPreferences.setMockInitialValues({SailRepository.stateKey: broken});
    final prefs = await SharedPreferences.getInstance();
    final repo = SailRepository(prefs);
    final c = SailController(
      repo: repo,
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      clock: () => _t0,
      autoTick: false,
    );
    addTearDown(c.dispose);
    expect(c.recoveredCorruptSave, isTrue);
    expect(c.takeSaveRecoveryNotice(), isTrue);
    expect(c.takeSaveRecoveryNotice(), isFalse);
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getString(SailRepository.corruptBackupKey), broken);
    // 새 게임 저장은 정상적으로 다시 읽혀요.
    expect(SailRepository(prefs).load(), isNotNull);
    expect(prefs.getString(SailRepository.corruptBackupKey), broken);
  });

  test('정상 저장으로 시작한 컨트롤러는 복구 안내를 띄우지 않아요', () async {
    final state = SailEngine.newState(seed: 3, nowMs: _t0);
    SharedPreferences.setMockInitialValues({
      SailRepository.stateKey: jsonEncode(state.toJson()),
    });
    final c = SailController(
      repo: SailRepository(await SharedPreferences.getInstance()),
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      clock: () => _t0,
      autoTick: false,
    );
    addTearDown(c.dispose);
    expect(c.recoveredCorruptSave, isFalse);
    expect(c.takeSaveRecoveryNotice(), isFalse);
  });

  testWidgets('손상된 저장으로 게임에 들어가면 백업 후 새로 시작했다는 안내를 보여 줘요', (t) async {
    const broken = '{broken';
    SharedPreferences.setMockInitialValues({SailRepository.stateKey: broken});
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: SailGameScreen()));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('sail-save-recovered')), findsOneWidget);
    expect(
      find.text('이전 저장 데이터가 손상되어 백업해 두고 새로 시작했어요.'),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SailRepository.corruptBackupKey), broken);
    await t.tap(find.byKey(const ValueKey('sail-save-recovered-ok')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('sail-save-recovered')), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  test('시즌 기록에 손상된 줄이 있어도 나머지 기록은 읽을 수 있어요', () async {
    SharedPreferences.setMockInitialValues({
      SailRepository.historyKey: <String>[
        _record(1),
        '{broken',
        '[1]',
        '{"p": "x"}',
        _record(2),
        '',
      ],
    });
    final repo = SailRepository(await SharedPreferences.getInstance());
    expect(repo.history().map((r) => r.atMs), [1, 2]);
  });

  test('시즌 기록 키 형식이 잘못돼도 기록 조회가 멈추지 않아요', () async {
    SharedPreferences.setMockInitialValues({
      SailRepository.historyKey: 'oops',
    });
    final repo = SailRepository(await SharedPreferences.getInstance());
    expect(repo.history(), isEmpty);
  });
}
