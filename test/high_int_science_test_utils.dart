// 고등 통합과학 시험 공용 도구.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_rewards.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 지갑 흉내: dedupeKey가 같으면 두 번 주지 않는다.
class FakeOrbWallet {
  int balance = 0;
  final Set<String> keys = {};
  final List<String> reasons = [];

  Future<bool> earn(int amount, {required String reason, String? dedupeKey}) async {
    if (dedupeKey != null && !keys.add(dedupeKey)) return false;
    balance += amount;
    reasons.add(reason);
    return true;
  }
}

class FakeItemSink implements HighIntSciPlayItemSink {
  final Map<String, HighIntSciPlayItemDrop> granted = {};

  @override
  Future<bool> grant(HighIntSciPlayItemDrop drop) async {
    if (granted.containsKey(drop.dedupeKey)) return false;
    granted[drop.dedupeKey] = drop;
    return true;
  }
}

class HighIntSciTestEnv {
  HighIntSciTestEnv(this.prefs);

  final SharedPreferences prefs;
  final wallet = FakeOrbWallet();
  final items = FakeItemSink();
  late final store = HighIntSciProgressStore(prefs: prefs);

  static Future<HighIntSciTestEnv> create([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false, ...initial});
    return HighIntSciTestEnv(await SharedPreferences.getInstance());
  }

  Future<void> pump(WidgetTester tester, Widget screen, {Size size = const Size(915, 412), double scale = 1.0}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          highIntSciProgressProvider.overrideWithValue(store),
          highIntSciRewardHookProvider.overrideWithValue(HighIntSciRewardHook(earnOrb: wallet.earn, items: items)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
}

StudyTextScaleModel fixedScaleModel() => StudyTextScaleModel(autoLoad: false);

void resetView(WidgetTester tester) {
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

/// 보이는(스크롤 안쪽) 위젯을 누른다.
Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}
