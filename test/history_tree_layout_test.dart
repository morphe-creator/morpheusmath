import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';
import 'package:morpheusmath/features/history/presentation/history_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1.0,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final p = await _prefs(prefs);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HistoryTrainingScreen(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(p)],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

String _firstLevelIdOf(HistoryTree tree, HistoryMapEra era) {
  final ids = tree.zoneIdsForMapEra(era);
  final zone = HistoryForest.zones.firstWhere((z) => ids.contains(z.id));
  return zone.levels.first.id;
}

void main() {
  test('모든 단원이 여섯 시대 중 하나에 들어간다', () {
    for (final tree in HistoryTree.values) {
      for (final id in tree.zoneIds) {
        expect(historyMapEraOfZone(id), isNotNull, reason: id);
      }
      expect(tree.mapEras, HistoryMapEra.values);
    }
    expect(historyMapEraOfZone('h2-212'), HistoryMapEra.threeKingdoms);
    expect(HistoryMapEra.values.map((e) => e.titleKo).toList(), [
      '선사',
      '삼국',
      '고려',
      '조선',
      '근대',
      '일제',
      '현대',
    ]);
    expect(historyMapEraOfZone('h2-611'), HistoryMapEra.modern);
    expect(historyMapEraOfZone('h2-614'), HistoryMapEra.modern);
    expect(historyMapEraOfZone('h2-615'), HistoryMapEra.modern);
    expect(historyMapEraOfZone('h2-616'), HistoryMapEra.colonial);
    expect(HistoryTree.foundation.zoneIdsForMapEra(HistoryMapEra.modern), [
      'h2-611',
      'h2-614',
      'h2-615',
    ]);
    expect(HistoryTree.foundation.zoneIdsForMapEra(HistoryMapEra.colonial), [
      'h2-616',
      'h2-612',
      'h2-621',
    ]);
    expect(historyMapEraOfZone('h2-642'), HistoryMapEra.contemporary);
    expect(historyMapEraOfZone('h2-612'), HistoryMapEra.colonial);
    expect(historyMapEraOfZone('h2-621'), HistoryMapEra.colonial);
    expect(historyMapEraOfZone('hs-261'), HistoryMapEra.modern);
    expect(historyMapEraOfZone('hs-362'), HistoryMapEra.colonial);
    expect(historyMapEraOfZone('h2-613'), HistoryMapEra.contemporary);
    expect(historyMapEraOfZone('hs-311'), HistoryMapEra.colonial);
    expect(historyMapEraOfZone('hs-411'), HistoryMapEra.contemporary);
  });

  for (final size in const [Size(320, 568), Size(360, 640)]) {
    for (final scale in const [1.0, 1.4]) {
      testWidgets('넘침 없음 ${size.width.toInt()}x${size.height.toInt()} '
          '글자 $scale', (tester) async {
        await _pump(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        for (final tree in HistoryTree.values) {
          await tester.tap(find.byKey(ValueKey('history-tree-${tree.name}')));
          await tester.pump(const Duration(milliseconds: 300));
          for (final era in tree.mapEras) {
            final chip = find.byKey(ValueKey('history-era-${era.name}'));
            await tester.ensureVisible(chip);
            await tester.pump();
            await tester.tap(chip);
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester.takeException(),
              isNull,
              reason: '${tree.name} ${era.name}',
            );
          }
        }
      });
    }
  }

  testWidgets('시대 탭을 바꾸면 그 시대 단원만 보인다', (tester) async {
    await _pump(tester, size: const Size(360, 640));
    const tree = HistoryTree.foundation;
    final prehistoryId = _firstLevelIdOf(tree, HistoryMapEra.prehistory);
    final goryeoId = _firstLevelIdOf(tree, HistoryMapEra.goryeo);
    expect(find.byKey(ValueKey('history-node-$prehistoryId')), findsOneWidget);
    expect(find.byKey(ValueKey('history-node-$goryeoId')), findsNothing);
    expect(
      find.byKey(const ValueKey('history-map-backdrop-prehistory')),
      findsOneWidget,
    );

    final chip = find.byKey(const ValueKey('history-era-goryeo'));
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(ValueKey('history-node-$goryeoId')), findsOneWidget);
    expect(find.byKey(ValueKey('history-node-$prehistoryId')), findsNothing);
    expect(
      find.byKey(const ValueKey('history-map-backdrop-goryeo')),
      findsOneWidget,
    );
  });

  testWidgets('저장값이 잘못되면 다음 단원 시대로 연다', (tester) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      prefs: {'history_map_era_foundation': 'modern_old_value'},
    );
    expect(tester.takeException(), isNull);
    final id = _firstLevelIdOf(
      HistoryTree.foundation,
      HistoryMapEra.prehistory,
    );
    expect(find.byKey(ValueKey('history-node-$id')), findsOneWidget);
  });

  testWidgets('일제 탭: 노드와 배경이 바뀐다', (tester) async {
    await _pump(tester, size: const Size(320, 568), textScale: 1.4);
    for (final tree in HistoryTree.values) {
      await tester.tap(find.byKey(ValueKey('history-tree-${tree.name}')));
      await tester.pump(const Duration(milliseconds: 300));
      final chip = find.byKey(const ValueKey('history-era-colonial'));
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await tester.pump(const Duration(milliseconds: 300));
      final id = _firstLevelIdOf(tree, HistoryMapEra.colonial);
      expect(find.byKey(ValueKey('history-node-$id')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('history-map-backdrop-colonial')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('저장된 시대를 다시 연다', (tester) async {
    await _pump(
      tester,
      size: const Size(360, 640),
      prefs: {'history_map_era_foundation': 'joseon'},
    );
    final id = _firstLevelIdOf(HistoryTree.foundation, HistoryMapEra.joseon);
    expect(find.byKey(ValueKey('history-node-$id')), findsOneWidget);
  });

  testWidgets('노드는 별 → 개념·연습 버튼 → 단원명 순서', (tester) async {
    await _pump(tester, size: const Size(360, 640), textScale: 1.4);
    final level = HistoryForest.zones
        .firstWhere((z) => z.id == 'h2-111')
        .levels
        .first;
    final stars = tester.getRect(
      find.byKey(ValueKey('history-node-stars-${level.id}')),
    );
    final button = tester.getRect(
      find.byKey(ValueKey('history-node-button-${level.id}')),
    );
    final title = tester.getRect(
      find.byKey(ValueKey('history-node-title-${level.id}')),
    );
    expect(stars.bottom, lessThanOrEqualTo(button.top));
    expect(button.bottom, lessThanOrEqualTo(title.top));

    // 이웃 노드(개념 → 연습)끼리 겹치지 않는다.
    final second = HistoryForest.zones
        .firstWhere((z) => z.id == 'h2-111')
        .levels[1];
    final a = tester.getRect(find.byKey(ValueKey('history-node-${level.id}')));
    final b = tester.getRect(find.byKey(ValueKey('history-node-${second.id}')));
    expect(a.right, lessThanOrEqualTo(b.left));
  });

  testWidgets('역사 다음 단원은 이전 단원 별 2개 전에는 잠긴다', (tester) async {
    await _pump(tester, size: const Size(360, 640));
    final zone = HistoryForest.zones.firstWhere((z) => z.id == 'h2-111');
    final second = zone.levels[1];

    await tester.tap(find.byKey(ValueKey('history-node-button-${second.id}')));
    await tester.pump();

    expect(
      find.text('이전 단원을 별 2개 이상으로 클리어하면 이 단원이 열려요.'),
      findsOneWidget,
    );
    expect(find.text('잠겨 있음'), findsOneWidget);
  });
}
