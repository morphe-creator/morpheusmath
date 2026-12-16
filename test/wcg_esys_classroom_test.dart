import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void useSourceAssets() {
  if (Platform.environment['MOPE_WCG_ESYS_SOURCE_ASSETS'] != '1') return;
  const codec = StandardMessageCodec();
  final entries = <String, Object?>{};
  final pubspec = File('pubspec.yaml').readAsStringSync();
  for (final dir in [
    'assets/science/earth_system_science_2022',
    'assets/social/electives_2022',
  ]) {
    expect(pubspec, contains('- $dir/'));
    for (final file in Directory(dir).listSync().whereType<File>()) {
      final key = file.path.replaceAll('\\', '/');
      entries[key] = [
        {'asset': key},
      ];
    }
  }
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
        final key = utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        );
        if (key == 'AssetManifest.bin') return codec.encodeMessage(entries);
        final source = File(key);
        final cached = File('build/unit_test_assets/$key');
        final file = source.existsSync() ? source : cached;
        return file.existsSync()
            ? ByteData.sublistView(file.readAsBytesSync())
            : null;
      });
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _settleFor(WidgetTester t, Finder target) async {
  await t.pump();
  await t.runAsync(() async {
    for (
      var attempt = 0;
      attempt < 80 && target.evaluate().isEmpty;
      attempt++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(target, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'WCG and ESYS packaged content opens in the existing four-stage learning templates',
    () async {
      useSourceAssets();
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      for (var n = 1; n <= 15; n++) {
        final id = 'ESYS22-' + n.toString().padLeft(2, '0');
        final lesson = await loadPhysics22Unit(rootBundle, id, assets);
        expect(lesson.plan.unitId, id);
        expect(
          lesson.plan.steps.where((s) => s.title.contains('마지막 정리')),
          isNotEmpty,
          reason: id,
        );
        expect(
          lesson.plan.steps
              .expand((s) => s.beats)
              .where((beat) => beat.figure != null),
          isNotEmpty,
          reason: id,
        );
        for (final stage in PracticeStage.values) {
          final items = lesson.items(stage, round: 0);
          expect(items, isNotEmpty, reason: '$id $stage');
          if (stage == PracticeStage.ox) {
            expect(items, hasLength(10), reason: id);
          }
        }
      }
      const course = socialWorldCitizensGeographyCourse;
      final chapters = await loadSocialElectiveCatalog(rootBundle, course);
      expect(chapters, hasLength(13));
      for (final chapter in chapters) {
        final lesson = await loadSocialElectiveUnit(
          rootBundle,
          course,
          chapter.id,
        );
        expect(lesson.plan.unitId, chapter.id);
        expect(
          lesson.plan.steps
              .expand((s) => s.beats)
              .where((beat) => beat.figure != null),
          isNotEmpty,
          reason: chapter.id,
        );
        for (final stage in PracticeStage.values) {
          final items = lesson.items(stage);
          expect(items, isNotEmpty, reason: '$chapter $stage');
          if (stage == PracticeStage.ox) {
            expect(items, hasLength(10), reason: chapter.id);
          }
        }
      }
    },
  );

  for (final (kind, title, first, mapPrefix, conceptType) in [
    (
      SubjectLabKind.science,
      '지구시스템과학',
      'ESYS22-01',
      'esys22',
      ElemStepConceptView,
    ),
    (
      SubjectLabKind.social,
      '세계시민과 지리',
      'WCG-01',
      'social-elective',
      SocialConceptDialogueScreen,
    ),
  ]) {
    testWidgets('$title opens from classroom into concept and OX', (t) async {
      useSourceAssets();
      SharedPreferences.setMockInitialValues({
        StorageKeys.directContentUnlocksV1: [
          LearningPassIds.full('science_live.esys22'),
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(home: SubjectLabEntryScreen(kind: kind)),
        ),
      );
      await t.pumpAndSettle();
      final hub = _key('subject-lab-' + kind.name + '-$title');
      final scroll = find
          .descendant(
            of: _key('subject-lab-scroll-' + kind.name),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.scrollUntilVisible(hub, 200, scrollable: scroll);
      await Scrollable.ensureVisible(t.element(hub), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(hub);
      final conceptKey = _key('$mapPrefix-map-$first-concept');
      await _settleFor(t, conceptKey);
      await Scrollable.ensureVisible(t.element(conceptKey), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(conceptKey);
      final concept = find.byType(conceptType);
      await _settleFor(t, concept);
      Navigator.of(t.element(concept)).pop();
      await t.pumpAndSettle();
      final oxKey = _key('$mapPrefix-map-$first-ox');
      await Scrollable.ensureVisible(t.element(oxKey), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(oxKey);
      final assessment = find.byType(AssessmentScreen);
      await _settleFor(t, assessment);
      expect(t.widget<AssessmentScreen>(assessment).items, hasLength(10));
      final screen = t.widget<AssessmentScreen>(assessment);
      screen.onCompleted!(8, 10);
      await t.pump();
      final subject = kind == SubjectLabKind.social ? 'social' : 'science';
      expect((await SharedPreferences.getInstance()).getInt('classroom_result_v1:$subject:$first:ox'), 80);
      Navigator.of(t.element(assessment)).pop();
      await t.pumpAndSettle();
      expect(find.text('최고 80점'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
