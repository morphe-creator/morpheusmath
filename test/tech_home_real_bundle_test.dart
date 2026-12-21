import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/tech_home/tech_home_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

class _PrefetchedBundle extends CachingAssetBundle {
  _PrefetchedBundle(this.assets);
  final Map<String, ByteData> assets;
  @override
  Future<ByteData> load(String key) async {
    final prefetched = assets[key];
    return prefetched ?? await rootBundle.load(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('실제 앱 에셋에서 모든 중·고 단원의 대화·요약·문항을 읽는다', () async {
    final catalog = TechHomeCatalog(rootBundle);
    final chapters = await catalog.chapters();
    expect(chapters.where((c) => c.level == TechHomeLevel.middle).length, 31);
    expect(chapters.where((c) => c.level == TechHomeLevel.high).length, 17);
    for (final chapter in chapters) {
      final unit = await catalog.load(chapter);
      expect(unit.plan.unitId, chapter.id);
      expect(unit.recap, isNotNull);
      final png = await rootBundle.load(unit.recap!.imagePath);
      expect(png.lengthInBytes, greaterThan(100));
      for (final stage in PracticeStage.values) {
        expect(
          unit.items(stage),
          isNotEmpty,
          reason: '${chapter.id} ${stage.name}',
        );
      }
    }
  });

  testWidgets('실제 에셋으로 중학교 첫 단원과 고등학교 마지막 단원을 화면에 표시한다', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final prefetched = await t.runAsync(
      () async => {
        for (final key in [
          TechHomeCatalog.catalogPath,
          'AssetManifest.bin',
          'assets/tech_home/THH-17.txt',
          'assets/tech_home/THH-17.practice.txt',
        ])
          key: await rootBundle.load(key),
      },
    );
    await t.pumpWidget(
      DefaultAssetBundle(
        bundle: _PrefetchedBundle(prefetched!),
        child: const MaterialApp(home: TechHomeClassroom()),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('THM-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('THH-01')), findsNothing);
    await t.tap(find.byKey(const ValueKey(TechHomeLevel.high)));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const ValueKey('THH-17')), 220);
    await t.ensureVisible(find.byKey(const ValueKey('THH-17')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('THH-17')));
    await t.pumpAndSettle();
    expect(find.text('호롱이와 개념 학습'), findsOneWidget);
    await t.ensureVisible(find.text('실전 2 · 새 자료'));
    await t.pumpAndSettle();
    expect(find.text('실전 2 · 새 자료'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
