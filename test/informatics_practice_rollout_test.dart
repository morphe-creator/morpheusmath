import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/data/informatics_catalog.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

const _units = 'docs/informatics_pilot/units';

class _Files extends CachingAssetBundle {
  _Files([this.extra = const {}]);

  final Map<String, String> extra;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final assets = <String>{
        InformaticsCatalog.pilotConcept,
        InformaticsCatalog.pilotPractice,
        for (final file in Directory(_units).listSync().whereType<File>())
          '$_units/${file.uri.pathSegments.last}',
        ...extra.keys,
      };
      return const StandardMessageCodec().encodeMessage({
        for (final path in assets)
          path: [
            {'asset': path},
          ],
      })!;
    }
    final text = extra[key];
    if (text != null)
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

Finder _key(String id) => find.byKey(ValueKey(id));

Future<void> _app(WidgetTester t, AssetBundle bundle) async {
  t.view.physicalSize = const Size(1280, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: const ProviderScope(
        child: MaterialApp(home: InformaticsClassroomScreen()),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String name) async {
  final find = _key(name);
  await t.ensureVisible(find);
  await t.pumpAndSettle();
  await t.tap(find.hitTestable());
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'bundled INF-31 appears automatically; broken header and bank are isolated',
    (t) async {
      final extraConcept = File('$_units/INF-02.txt')
          .readAsStringSync()
          .replaceFirst('@unit INF-02', '@unit INF-31')
          .replaceFirst('@tree 고1-정보-02', '@tree 고1-정보-31')
          .replaceFirst('@title 네트워크 구성과 정보 공유', '@title 자동 추가 장');
      final files = _Files({
        '$_units/INF-31.txt': extraConcept,
        '$_units/INF-31.practice.txt': File(
          '$_units/INF-02.practice.txt',
        ).readAsStringSync(),
        '$_units/INF-32.txt': extraConcept,
        '$_units/unrelated.txt': extraConcept,
      });
      final catalog = await InformaticsCatalog.load(files);
      expect(catalog.map((e) => e.id), [
        for (var i = 1; i <= 31; i++) 'INF-${i.toString().padLeft(2, '0')}',
      ]);
      expect(catalog.last.practice, isNull);
      expect(catalog.first.practice, isNotNull);
      await _app(t, files);
      final last = _key('informatics-map-INF-31-concept');
      final listScroll = find.descendant(
        of: find.byKey(const PageStorageKey('informatics-map-vertical')),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await t.scrollUntilVisible(last, 450, scrollable: listScroll);
      await _tap(t, 'informatics-map-INF-31-concept');
      expect(
        t
            .widget<ElemStepConceptView>(find.byType(ElemStepConceptView))
            .plan
            .unitId,
        'INF-31',
      );
      await t.tap(find.byTooltip('뒤로'));
      await t.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(
        t.widget<InkWell>(_key('informatics-map-INF-31-ox')).onTap,
        isNull,
      );
      expect(_key('informatics-unit-row-INF-32'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'actual INF-02 opens its own validated practical bank and explains only after confirming',
    (t) async {
      await _app(t, _Files());
      await _tap(t, 'informatics-map-INF-02-practicalTwo');
      expect(find.text('공연장의 예매 키오스크'), findsOneWidget);
      expect(find.text('학교 축제의 게임 부스'), findsNothing);
      expect(find.textContaining('정답:'), findsNothing);
      await _tap(t, 'assessment-choice-0');
      expect(find.textContaining('정답:'), findsNothing);
      await _tap(t, 'assessment-choice-0');
      expect(_key('assessment-feedback'), findsOneWidget);
      await _tap(t, 'assessment-next');
      expect(_key('assessment-feedback'), findsNothing);
      expect(find.textContaining('정답:'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('revised INF-27 loads the comparison tables from the unit map', (
    t,
  ) async {
    await _app(t, _Files());
    await _tap(t, 'informatics-map-INF-27-concept');
    final plan = t
        .widget<ElemStepConceptView>(find.byType(ElemStepConceptView))
        .plan;
    expect(plan.unitId, 'INF-27');
    final tables = plan.steps
        .expand((s) => s.beats)
        .map((b) => b.figure)
        .whereType<ElemTableFigure>();
    expect(tables, hasLength(2));
    expect(tables.first.header, containsAll(['정상→이상 오탐', '이상→정상 누락']));
    expect(t.takeException(), isNull);
  });

  test(
    'renaming an old source does not make it a new practical-2 material',
    () {
      final raw = File('$_units/INF-02.practice.txt').readAsStringSync();
      final alias = raw.split('@자료 U').first.split('@자료 S').last;
      final rewritten = raw
          .replaceFirst('@문항 O1', '@자료 ALIAS$alias@문항 O1')
          .replaceFirst('자료: T', '자료: ALIAS');
      final content = parseInformaticsPractice(
        rewritten,
        expectedUnit: 'INF-02',
      );
      expect(
        () => verifyInformaticsPracticePlan(content),
        throwsFormatException,
      );
    },
  );
}
