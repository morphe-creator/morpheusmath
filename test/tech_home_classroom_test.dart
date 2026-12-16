import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/tech_home/tech_home_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

class _DraftAssets extends CachingAssetBundle {
  final bool missingRecap;
  _DraftAssets({this.missingRecap = false});

  static const draft = 'docs/tech_home_pilot/batch_02/';
  static const titles = {'THM-07': '세탁 표시', 'THH-04': '착용당 비용'};
  static final catalog = {
    for (final (prefix, size) in [('THM', 7), ('THH', 4)])
      prefix: [
        for (var n = 1; n <= size; n++)
          {
            'id': '$prefix-${n.toString().padLeft(2, '0')}',
            'title':
                titles['$prefix-${n.toString().padLeft(2, '0')}'] ??
                '검수용 항목 $n',
          },
      ],
  };

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        if (!missingRecap)
          for (final id in titles.keys)
            'assets/tech_home/${id}_F99.png': [
              {'asset': 'assets/tech_home/${id}_F99.png'},
            ],
      })!;
    }
    if (key == TechHomeCatalog.catalogPath) {
      return ByteData.sublistView(
        Uint8List.fromList(utf8.encode(jsonEncode(catalog))),
      );
    }
    if (key.startsWith(TechHomeCatalog.assetRoot)) {
      final name = key.substring(TechHomeCatalog.assetRoot.length);
      final path = name.endsWith('.png') ? key : '$draft$name';
      return ByteData.sublistView(await File(path).readAsBytes());
    }
    return rootBundle.load(key);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    // Synchronous fixture reads avoid widget-test fake clock / native I/O races.
    if (key == TechHomeCatalog.catalogPath) return jsonEncode(catalog);
    if (key.startsWith(TechHomeCatalog.assetRoot)) {
      return File(
        '$draft${key.substring(TechHomeCatalog.assetRoot.length)}',
      ).readAsStringSync();
    }
    return super.loadString(key, cache: cache);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('중·고 목록, 개념 TXT와 자료 문항을 공용 모델로 읽는다', () async {
    final catalog = TechHomeCatalog(_DraftAssets());
    final chapters = await catalog.chapters();
    expect(chapters.length, 11);
    for (final id in _DraftAssets.titles.keys) {
      final unit = await catalog.load(chapters.singleWhere((c) => c.id == id));
      expect(unit.recap, isNotNull);
      expect(unit.plan.unitId, id);
      expect(unit.items(PracticeStage.ox).length, 10);
      for (final stage in PracticeStage.values.skip(1)) {
        expect(unit.items(stage).single.material, isNotNull);
      }
    }
  });

  test('정리 이미지가 번들에서 빠진 단원을 오류 없이 열린 것처럼 처리하지 않는다', () async {
    final catalog = TechHomeCatalog(_DraftAssets(missingRecap: true));
    final chapters = await catalog.chapters();
    await expectLater(
      catalog.load(chapters.singleWhere((c) => c.id == 'THM-07')),
      throwsFormatException,
    );
  });

  testWidgets('좁은 화면에서 학급 선택 후 실제 공용 대화와 문제 화면에 진입한다', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      DefaultAssetBundle(
        bundle: _DraftAssets(),
        child: const MaterialApp(home: TechHomeClassroom()),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey(TechHomeLevel.high)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('THH-04')));
    await t.pumpAndSettle();
    await t.tap(find.text('호롱이와 개념 학습'));
    await t.pumpAndSettle();
    expect(find.byType(SocialConceptDialogueScreen), findsOneWidget);
    Navigator.of(t.element(find.byType(SocialConceptDialogueScreen))).pop();
    await t.pumpAndSettle();
    await t.tap(find.text('자료 해석'));
    await t.pumpAndSettle();
    expect(find.byType(AssessmentScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
