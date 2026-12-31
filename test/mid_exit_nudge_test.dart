import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_support_dialog.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart' as mid_catalog;
import 'package:morpheusmath/features/science/high_sci_v2/units/catalog.dart' as high_catalog;
import 'package:shared_preferences/shared_preferences.dart';

const _long = Duration(seconds: 30);
const _short = Duration(seconds: 2);

Future<MidExitNudgeStore> _store(DateTime Function() now, {
  MidExitNudgePolicy policy = const MidExitNudgePolicy(),
}) async =>
    MidExitNudgeStore(await SharedPreferences.getInstance(), now: now, policy: policy);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('간헐 표시 규칙', () {
    test('완료하고 나온 경우와 8초 미만 체류는 세지 않는다', () async {
      final s = await _store(() => DateTime(2026, 12, 26, 10));
      expect(await s.registerExit(completed: true, stayed: _long), isFalse);
      expect(await s.registerExit(completed: false, stayed: _short), isFalse);
      expect(s.pendingExits, 0);
    });

    test('중도 이탈 2회마다 한 번 띄운다', () async {
      final s = await _store(() => DateTime(2026, 12, 26, 10));
      expect(await s.registerExit(completed: false, stayed: _long), isFalse);
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
      await s.markShown();
      expect(s.pendingExits, 0);
      expect(await s.registerExit(completed: false, stayed: _long), isFalse);
    });

    test('20분 쿨다운 동안은 띄우지 않고, 쌓인 횟수는 다음 이탈 때 쓴다', () async {
      var now = DateTime(2026, 12, 26, 10);
      final s = await _store(() => now, policy: const MidExitNudgePolicy(maxPerDay: 2));
      await s.registerExit(completed: false, stayed: _long);
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
      await s.markShown();

      now = now.add(const Duration(minutes: 5));
      await s.registerExit(completed: false, stayed: _long);
      expect(await s.registerExit(completed: false, stayed: _long), isFalse);
      expect(s.pendingExits, 2);

      now = now.add(const Duration(minutes: 16));
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
    });

    test('하루 최대 1번, 다음 날 다시 셀 수 있다', () async {
      var now = DateTime(2026, 12, 26, 9);
      final s = await _store(() => now);
      Future<bool> twoExits() async {
        await s.registerExit(completed: false, stayed: _long);
        return s.registerExit(completed: false, stayed: _long);
      }
      expect(await twoExits(), isTrue);
      await s.markShown();
      now = now.add(const Duration(minutes: 30));
      expect(await twoExits(), isFalse);
      expect(s.shownToday(), 1);
      expect(s.pendingExits, 2);
      now = DateTime(2026, 12, 27, 9);
      expect(s.shownToday(), 0);
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
    });

    test('이전 버전이 오늘 2회 표시한 값도 재설정하지 않고 막는다', () async {
      SharedPreferences.setMockInitialValues({
        'mid_exit_nudge_v1:shown_day': '2026-12-26',
        'mid_exit_nudge_v1:shown_count': 2,
        'mid_exit_nudge_v1:pending': 2,
      });
      var now = DateTime(2026, 12, 26, 12);
      final s = await _store(() => now);
      expect(s.shownToday(), 2);
      expect(await s.registerExit(completed: false, stayed: _long), isFalse);
      expect(s.pendingExits, 3);
      now = DateTime(2026, 12, 27, 12);
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
    });

    test('「오늘은 안 보기」를 고르면 그날은 다시 띄우지 않는다', () async {
      var now = DateTime(2026, 12, 26, 9);
      final s = await _store(() => now);
      await s.muteToday();
      for (var i = 0; i < 6; i++) {
        expect(await s.registerExit(completed: false, stayed: _long), isFalse);
      }
      now = DateTime(2026, 12, 27, 9);
      expect(s.mutedToday, isFalse);
      await s.registerExit(completed: false, stayed: _long);
      expect(await s.registerExit(completed: false, stayed: _long), isTrue);
    });
  });

  group('아랫단원 추천', () {
    test('수학: 선수 단원 지도를 먼저 쓰고 저학년 단원을 추천한다', () {
      final r = LowerContentMapper.forMath(unitId: 'm1-prime');
      expect(r, isNotEmpty);
      expect(r.first.id, 'g5-factor');
      expect(r.first.kind, LowerTargetKind.mathUnit);
      expect(r.first.label, contains('약수'));
      expect(r.first.reason, contains('초5'));
    });

    test('수학: 트리 id로도 대단원을 찾는다', () {
      final byUnit = LowerContentMapper.forMath(unitId: 'm2-pyth');
      final byTree = LowerContentMapper.forMath(treeId: 'm2-pyth');
      expect(byTree.map((e) => e.id), byUnit.map((e) => e.id));
      expect(byUnit.length, lessThanOrEqualTo(2));
    });

    test('수학: 선수 지도에 없는 첫 단원은 이전 학년 단원으로 이어 준다', () {
      final r = LowerContentMapper.forMath(unitId: 'g1-num9');
      expect(r, isEmpty); // 가장 처음 단원은 아랫단원이 없다.
      final g2 = LowerContentMapper.forMath(unitId: 'g2-sort');
      for (final t in g2) {
        expect(t.id, isNot('g2-sort'));
      }
    });

    test('중등 과학: 연관 개념 자료의 앞 단원(초등 포함)을 추천한다', () {
      final unit = mid_catalog.allUnits.firstWhere((u) => u.title == '생물의 구성과 다양성');
      final r = LowerContentMapper.forMidScience(unit);
      expect(r, isNotEmpty);
      expect(r.length, lessThanOrEqualTo(2));
      expect(r.every((t) => t.kind == LowerTargetKind.elemScienceUnit), isTrue);
      expect(r.map((t) => t.label).join(' '), contains('식물'));
    });

    test('중등 과학: 모든 단원에 추천이 있고 자기 자신은 추천하지 않는다', () {
      for (final (i, u) in mid_catalog.allUnits.indexed) {
        final r = LowerContentMapper.forMidScience(u);
        expect(r, isNotEmpty, reason: u.title);
        expect(r.length, lessThanOrEqualTo(2));
        expect(r.any((t) => t.kind == LowerTargetKind.midScienceUnit && t.id == '$i'), isFalse, reason: u.title);
      }
    });

    test('고등 과학: 연관 중등 단원을 추천한다', () {
      for (final u in high_catalog.allUnits) {
        final r = LowerContentMapper.forHighScience(u);
        expect(r, isNotEmpty, reason: u.badge);
        expect(r.first.kind, LowerTargetKind.midScienceUnit, reason: u.badge);
      }
    });
  });

  group('가로 팝업', () {
    Future<void> pumpHost(
      WidgetTester tester, {
      required bool completed,
      required Duration stayed,
      required List<LowerContentTarget> targets,
      required MidExitNudgeStore store,
    }) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const ValueKey('leave'),
                onPressed: () => maybeShowMidExitSupportDialog(
                  context,
                  completed: completed,
                  stayed: stayed,
                  recommendations: () => targets,
                  store: store,
                ),
                child: const Text('나가기'),
              ),
            ),
          ),
        ),
      ));
    }

    LowerContentTarget target(String label, {VoidCallback? onOpen}) => LowerContentTarget(
          kind: LowerTargetKind.mathUnit,
          id: label,
          label: label,
          reason: '바로 앞에서 배운 「$label」 위에 쌓는 내용이에요.',
          open: (context) async {
            onOpen?.call();
            await Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text('이동: $label'))),
            );
          },
        );

    testWidgets('두 번째 중도 이탈 때 가로 팝업이 넘침 없이 뜨고, 카드를 누르면 이동한다', (tester) async {
      final store = await _store(() => DateTime(2026, 12, 26, 10));
      var opened = 0;
      await pumpHost(
        tester,
        completed: false,
        stayed: _long,
        targets: [target('초5 약수와 배수', onOpen: () => opened++), target('초4 분수')],
        store: store,
      );
      await tester.tap(find.byKey(const ValueKey('leave')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('leave')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsOneWidget);
      expect(find.text('혹시 지금 내용이 조금 어렵게 느껴졌나요?'), findsOneWidget);
      expect(find.text('괜찮아요, 나중에 볼게요'), findsOneWidget);
      expect(find.text('오늘은 안 보기'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final dialogRect = tester.getRect(find.byKey(const ValueKey('mid-exit-nudge-dialog')));
      expect(dialogRect.bottom, lessThanOrEqualTo(390));
      expect(dialogRect.top, greaterThanOrEqualTo(0));

      await tester.tap(find.byKey(const ValueKey('mid-exit-nudge-target-0')));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(find.text('이동: 초5 약수와 배수'), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('「오늘은 안 보기」로 닫으면 그날은 다시 뜨지 않는다', (tester) async {
      final store = await _store(() => DateTime(2026, 12, 26, 10));
      await pumpHost(tester, completed: false, stayed: _long, targets: [target('초5 약수와 배수')], store: store);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const ValueKey('leave')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mid-exit-nudge-mute')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsNothing);
      expect(store.mutedToday, isTrue);

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey('leave')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsNothing);
    });

    testWidgets('「괜찮아요, 나중에 볼게요」는 닫기만 하고, 완료했거나 짧게 머물다 나온 경우는 세지 않는다', (tester) async {
      final store = await _store(() => DateTime(2026, 12, 26, 10));
      await pumpHost(tester, completed: true, stayed: _long, targets: [target('초5 약수와 배수')], store: store);
      await tester.tap(find.byKey(const ValueKey('leave')));
      await tester.pumpAndSettle();
      expect(store.pendingExits, 0);

      await pumpHost(tester, completed: false, stayed: _short, targets: [target('초5 약수와 배수')], store: store);
      await tester.tap(find.byKey(const ValueKey('leave')));
      await tester.pumpAndSettle();
      expect(store.pendingExits, 0);

      await pumpHost(tester, completed: false, stayed: _long, targets: [target('초5 약수와 배수')], store: store);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const ValueKey('leave')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mid-exit-nudge-later')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-exit-nudge-dialog')), findsNothing);
      expect(store.mutedToday, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
