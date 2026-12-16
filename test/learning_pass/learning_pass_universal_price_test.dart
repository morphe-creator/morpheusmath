// 학습 자유이용권 가격 개정(2026-12-05): 초등 150 · 중등 180 만능별 대단원 + 목록에서 단원별 구매.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  test('초 · 중 과학/사회는 만능별 대단원 150/180, 고등 · 국어는 옛 가격 그대로', () {
    final rows = <String>[];
    for (final s in LearningPassSubjects.all()) {
      final isSciSoc = s.id.startsWith('elem_sci') ||
          s.id.startsWith('elem_soc') ||
          s.id.startsWith('mid_sci') ||
          s.id.startsWith('mid_soc');
      if (isSciSoc) {
        expect(s.universal, isTrue, reason: s.id);
        expect(s.starKind, StarKind.red, reason: s.id);
        expect(s.unitPrice, s.tier == LearningPassTier.elementary ? 150 : 180, reason: s.id);
        rows.add('${s.id}\t${s.unitCount}\t${s.unitPrice}\t${s.fullPassListPrice}');
      } else {
        expect(s.universal, isFalse, reason: s.id);
        expect(s.starKind, StarKind.blue, reason: s.id);
      }
    }
    // ignore: avoid_print
    print('PRICE_TABLE\nid\tunits\tunit\tfull\n${rows.join('\n')}');
    expect(LearningPassPricing.fullPassDiscountUnits, 1);
  });

  testWidgets('중1 과학: 머리띠 → 대단원 목록에서 한 단원만 만능별 180으로 구매', (tester) async {
    final prefs = await _prefs({StorageKeys.redStars: 1000});
    final s = LearningPassSubjects.midScienceV2(1);
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: Scaffold(body: LearningPassChip(subject: s))),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(LearningPassChip));
    await tester.pumpAndSettle();
    expect(find.text('맛보기'), findsOneWidget);
    final second = s.unitIds[1];
    expect(find.byKey(ValueKey('lpBuyUnit_$second')), findsOneWidget);
    expect(find.textContaining('만능 180개'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('lpBuyUnit_$second')));
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.redStars), 820);
    expect(LearningPassStore(prefs).boughtUnit(s, second), isTrue);
    expect(find.byKey(ValueKey('lpBuyUnit_$second')), findsNothing);
    expect(find.text('보유 중'), findsOneWidget);
    expect(find.byKey(const ValueKey('learningPassSheet')), findsOneWidget);
  });

  test('옛 하늘별로 산 단원 기록은 그대로 유지되고 전체 구매 때 공제된다', () async {
    final prefs = await _prefs();
    final s = LearningPassSubjects.midScienceV2(2);
    await LearningPassStore(prefs).grantUnit(s, s.unitIds[1]);
    final store = LearningPassStore(prefs);
    expect(store.ownsUnit(s, s.unitIds[1]), isTrue);
    expect(store.fullPassPrice(s), (s.unitCount - 1) * 180 - 180);
  });
}