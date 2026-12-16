import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/cell_metabolism/photosynthesis_walkthrough.dart';

void main() {
  for (final size in const [Size(320, 560), Size(720, 300)]) {
    testWidgets('photosynthesis path, prediction and close at $size', (
      t,
    ) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));

      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showPhotosynthesisWalkthrough(context),
                child: const Text('읽던 수업'),
              ),
            ),
          ),
        ),
      );
      final open = find.text('읽던 수업');
      final dialog = find.byKey(const ValueKey('cm22-photosynthesis-dialog'));
      Finder byId(String id) => find.byKey(ValueKey(id));
      Future<void> tap(String id) async {
        final target = byId(id);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await t.tap(open);
      await t.pumpAndSettle();
      expect(dialog, findsOneWidget);
      expect(
        t.widget<ChoiceChip>(byId('cm22-photo-scene-2')).onSelected,
        isNull,
      );

      await tap('cm22-photo-next');
      expect(t.widget<FilledButton>(byId('cm22-photo-next')).onPressed, isNull);
      await tap('cm22-photo-answer-nadph');
      expect(find.textContaining('NADP⁺에 전달되지 않아요'), findsOneWidget);
      await tap('cm22-photo-answer-atp');
      expect(find.textContaining('맞아요'), findsOneWidget);
      await tap('cm22-photo-next');
      expect(find.textContaining('CO₂ 속 탄소가 유기물에'), findsOneWidget);
      await tap('cm22-photo-next');
      expect(find.textContaining('G3P가 나와요'), findsOneWidget);
      await tap('cm22-photo-next');
      expect(find.textContaining('RuBP가 다시 필요해요'), findsOneWidget);

      await tap('cm22-photosynthesis-summary');
      expect(byId('cm22-photo-static-summary'), findsOneWidget);
      await tap('cm22-photosynthesis-summary');
      expect(find.textContaining('RuBP가 다시 필요해요'), findsOneWidget);
      await tap('cm22-photo-next');
      expect(t.widget<ChoiceChip>(byId('cm22-photo-scene-0')).selected, isTrue);
      await t.tap(find.byTooltip('수업으로 돌아가기'));
      await t.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(open, findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
