import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/presentation/redox_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/redox_lab_scene.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('금속 산화환원: 첫 석출부터 100%까지 진행하고 다시 시작한다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(900, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: RedoxLabScreen()),
      ),
    );
    final view = find.byType(RedoxLabScene);
    final start = find.text('실험 시작');
    final again = find.text('다시');
    await t.ensureVisible(start);
    await t.pump();
    await t.tap(start);
    await t.pump();
    final run = t.widget<RedoxLabScene>(view).run;
    var advancedBetween = false;
    var changedPace = false;
    for (var i = 0; i < 1300 && !run.finished; i++) {
      await t.pump(const Duration(milliseconds: 65));
      expect(t.takeException(), isNull, reason: '프레임 $i / 진행률 ${run.progress}');
      if (run.progress > 0 && run.progress < 1) {
        advancedBetween = true;
        if (!changedPace) {
          t.widget<Slider>(find.byType(Slider)).onChanged!(4);
          changedPace = true;
        }
      }
    }
    expect(advancedBetween, isTrue);
    expect(run.finished, isTrue);
    expect(run.grains.length, run.exchangeCount);
    expect(find.text('100 %'), findsOneWidget);
    await t.ensureVisible(again);
    await t.pump();
    await t.tap(again);
    await t.pump();
    expect(run.progress, 0);
    expect(run.grains, isEmpty);
    await t.ensureVisible(start);
    await t.pump();
    await t.tap(start);
    await t.pump();
    expect(run.running, isTrue);
    expect(t.takeException(), isNull);
  });
}
