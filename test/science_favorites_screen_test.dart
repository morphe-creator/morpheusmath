import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_favorites_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('다시 보기 목록은 종류 딱지를 보여 주고 종류별로 거른다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.scienceFavorites: [
        'IS2-CD-01-SC-1-1',
        'ST-IRDX-001',
        'IS2-CD-01-X1',
      ],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: ScienceFavoritesScreen()),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    }

    expect(find.text('전체 3'), findsOneWidget);
    expect(find.text('짧은 점검 1'), findsOneWidget);
    expect(find.text('O/X 지문 1'), findsOneWidget);
    expect(find.text('실전 문항 1'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('science-favorite-badge-shortCheck')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('science-favorite-filter-statement')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const ValueKey('science-favorite-item-ST-IRDX-001')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('science-favorite-item-IS2-CD-01-X1')),
      findsNothing,
    );
  });
}
