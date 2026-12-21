import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    await t.ensureVisible(find.text('자료 해석'));
    await t.pumpAndSettle();
    await t.tap(find.text('자료 해석'));
    await t.pumpAndSettle();
    expect(find.byType(AssessmentScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('가로 학습교실은 두 열로 배치하고 모든 평가로 들어간다', (t) async {
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      DefaultAssetBundle(
        bundle: _DraftAssets(),
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const TechHomeClassroom(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final bar = t.widget<AppBar>(find.byType(AppBar));
    final chrome = AppBarTheme.of(t.element(find.byWidget(bar)));
    expect(chrome.foregroundColor, isNot(Colors.white));
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('THM-07')),
      180,
      scrollable: find.descendant(
        of: find.byKey(
          const PageStorageKey('unitSelectList_TechHomeLevel.middle'),
        ),
        matching: find.byType(Scrollable),
      ),
    );
    await t.ensureVisible(find.byKey(const ValueKey('THM-07')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('THM-07')));
    await t.pumpAndSettle();
    final concept = find.text('호롱이와 개념 학습');
    final memory = find.text('기억 카드 · 가리고 떠올리기');
    expect(t.getTopLeft(concept).dy, t.getTopLeft(memory).dy);
    expect(t.getTopLeft(memory).dx, greaterThan(t.getTopLeft(concept).dx));
    for (final label in techHomeAssessmentLabels.values) {
      final target = find.text(label);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
      expect(find.byType(AssessmentScreen), findsOneWidget);
      Navigator.of(t.element(find.byType(AssessmentScreen))).pop();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('시안 B: 오답노트는 현재 학년에 맞고, 저장된 진도가 도트·칩에 보인다', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.progressOwnerUid: 'student-a',
      'classroom_result_v1:tech_home:THM-01:concept': 100,
      'classroom_result_v1:tech_home:THM-01:memory': 100,
      'classroom_result_v1:tech_home:THM-01:ox': 90,
    });
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: DefaultAssetBundle(
          bundle: _DraftAssets(),
          child: const MaterialApp(home: TechHomeClassroom()),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('기술·가정 학습실'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('studyWrongNote_tech_home_thm')),
      findsOneWidget,
    );
    expect(find.text('시험 보기'), findsNothing);
    expect(find.text('학습지 만들기'), findsNothing);
    expect(find.text('✓ 학습 완료'), findsNWidgets(2));
    expect(find.text('최고 90점'), findsOneWidget);
    expect(find.text('진행 3 / 6단계'), findsOneWidget);
    expect(find.textContaining('개념 완료 1'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey(TechHomeLevel.high)));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('studyWrongNote_tech_home_thh')),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('studyWrongNote_tech_home_thh')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  test('진도 저장 키는 기술·가정 과목도 계정 동기화 대상으로 인정한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await RevisedClassroomProgress.record(
      prefs,
      subject: 'tech_home',
      unit: 'THM-02',
      part: 'concept',
      correct: 1,
      total: 1,
    );
    expect(prefs.getInt('classroom_result_v1:tech_home:THM-02:concept'), 100);
    expect(
      RevisedClassroomProgress.export(
        prefs,
      ).containsKey('classroom_result_v1:tech_home:THM-02:concept'),
      isTrue,
    );
  });
}
