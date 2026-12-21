import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/english/presentation/elementary_horongi_game_screen.dart';

const _target = ValueKey('horongi-target');
const _sound = ValueKey('horongi-sound');
const _motion = ValueKey('horongi-motion');
const _reset = ValueKey('horongi-reset');

Future<void> _open(
  WidgetTester tester,
  int grade, {
  bool reduce = false,
  bool dark = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: dark ? AppTheme.dark : ThemeData.light(useMaterial3: true),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: ElementaryHorongiGameScreen(grade: grade),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('waits without penalty and requires three distinct taps', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, 1);
    await tester.ensureVisible(find.byKey(_sound));
    await tester.tap(find.byKey(_sound));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(_target));
    expect(find.text('0 / 3'), findsOneWidget);
    final start = tester.getCenter(find.byKey(_target));
    await tester.pump(const Duration(minutes: 1));
    expect(tester.getCenter(find.byKey(_target)), start);
    await tester.tapAt(Offset(start.dx + 65, start.dy));
    await tester.pump();
    expect(find.text('0 / 3'), findsOneWidget);

    var previous = start;
    for (var hits = 1; hits <= 3; hits++) {
      await tester.tap(find.byKey(_target));
      await tester.pumpAndSettle();
      expect(find.text('$hits / 3'), findsOneWidget);
      if (hits < 3) {
        final next = tester.getCenter(find.byKey(_target));
        expect(next, isNot(previous));
        previous = next;
      }
    }

    expect(find.text('You found me three times!'), findsOneWidget);
    expect(find.byKey(_target), findsNothing);
    await tester.tap(find.byKey(_reset));
    await tester.pumpAndSettle();
    expect(find.text('0 / 3'), findsOneWidget);
    expect(find.byKey(_target), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(_sound)).value, isFalse);
  });

  testWidgets('short landscape can scroll to the sound switch', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, 1);
    final toggle = find.byKey(_sound);
    expect(toggle.hitTestable(), findsNothing);
    await tester.dragFrom(const Offset(570, 356), const Offset(0, -230));
    await tester.pumpAndSettle();
    expect(toggle.hitTestable(), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
  });

  testWidgets('can reduce motion locally and honors OS motion preference', (
    tester,
  ) async {
    await _open(tester, 6);
    await tester.ensureVisible(find.byKey(_motion));
    await tester.tap(find.byKey(_motion));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(find.byKey(_motion)).value, isTrue);
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byType(TweenAnimationBuilder<double>),
          )
          .duration,
      Duration.zero,
    );
    await _open(tester, 6, reduce: true);
    final toggle = tester.widget<SwitchListTile>(find.byKey(_motion));
    expect(toggle.value, isTrue);
    expect(toggle.onChanged, isNull);
    expect(
      find.byKey(const ValueKey('horongi-directions-tts')),
      findsOneWidget,
    );
  });

  testWidgets('dark theme keeps landscape instructions pinned and readable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(914, 426));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, 1, dark: true);
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    final actualTitleColor = DefaultTextStyle.of(
      tester.element(find.text('호롱이 숨바꼭질')),
    ).style.color!;
    expect(_contrast(actualTitleColor, bar.backgroundColor!), greaterThan(4.5));
    final page = tester.widget<Scaffold>(find.byType(Scaffold));
    final guide = find.text('호롱이가 보이면 눌러요. 세 번 찾으면 성공!');
    final header = tester.widget<Container>(
      find.byKey(const ValueKey('horongi-mission-header')),
    );
    final guideBackground = (header.decoration! as BoxDecoration).color!;
    expect(
      _contrast(bar.foregroundColor!, bar.backgroundColor!),
      greaterThan(4.5),
    );
    expect(
      _contrast(tester.widget<Text>(guide).style!.color!, guideBackground),
      greaterThan(4.5),
    );
    final guideBefore = tester.getTopLeft(guide);
    expect(guide.hitTestable(), findsOneWidget);
    expect(find.byKey(_target).hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(_sound),
      110,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_sound).hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(guide), guideBefore);
    expect(find.text('0 / 3').hitTestable(), findsOneWidget);
    final soundText = tester.widget<Text>(find.text('찾기 효과음'));
    expect(
      _contrast(soundText.style!.color!, page.backgroundColor!),
      greaterThan(4.5),
    );
    expect(tester.takeException(), isNull);
  });
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}
