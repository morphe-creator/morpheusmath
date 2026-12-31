import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('debug dump', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: SecondLanguageHubScreen()),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? t.textSpan?.toPlainText()).toList();
    // ignore: avoid_print
    print('TEXTS: ' + texts.join(' || '));
    // ignore: avoid_print
    print('SCROLLABLES: ' + find.byType(Scrollable).evaluate().length.toString());
    for (final s in find.byType(Scrollable).evaluate()) {
      final st = (s as StatefulElement).state as ScrollableState;
      // ignore: avoid_print
      print('  axis=' + st.position.axis.toString() + ' max=' + st.position.maxScrollExtent.toString() + ' viewport=' + st.position.viewportDimension.toString());
    }
  });
}
