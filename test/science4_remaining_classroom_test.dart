import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 2026-12-25: 과학탐구 남은 4과목(행성우주과학·기후변화와 환경생태·과학의 역사와 문화·융합과학 탐구)
/// v3 원고 연결 검증.
const _courses = [
  (
    title: '행성우주과학',
    folder: planetSpace22Assets,
    prefix: 'PAS22',
    mapKey: 'pas22',
    units: 15,
    conceptFigures: 17,
    questionFigures: 22,
  ),
  (
    title: '기후변화와 환경생태',
    folder: climateEcology22Assets,
    prefix: 'CEE22',
    mapKey: 'cee22',
    units: 15,
    conceptFigures: 10,
    questionFigures: 10,
  ),
  (
    title: '과학의 역사와 문화',
    folder: scienceHistoryCulture22Assets,
    prefix: 'SHC22',
    mapKey: 'shc22',
    units: 17,
    conceptFigures: 6,
    questionFigures: 2,
  ),
  (
    title: '융합과학 탐구',
    folder: fusionScienceInquiry22Assets,
    prefix: 'FSI22',
    mapKey: 'fsi22',
    units: 15,
    conceptFigures: 7,
    questionFigures: 5,
  ),
];

/// 하루 검토에서 8시간 경계가 보류된 문항 그림. 원고 표만으로 풀 수 있어 연결하지 않았어요.
const _heldQuestionFigure =
    'assets/science/fusion_science_inquiry_2022/FSI22-10_R2_Q_sleep_concentration.webp';

final _assetRef = RegExp(r'assets/science/[A-Za-z0-9_./-]+\.webp');

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _settleFor(WidgetTester t, Finder target) async {
  await t.pump();
  await t.runAsync(() async {
    for (var attempt = 0; attempt < 80 && target.evaluate().isEmpty; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(target, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('science remaining four courses load every unit, figure and stage', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    for (final course in _courses) {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- ${course.folder}'), reason: course.title);
      var conceptFigures = 0;
      var questionFigures = 0;
      for (var n = 1; n <= course.units; n++) {
        final id = '${course.prefix}-${n.toString().padLeft(2, '0')}';
        expect(assets, contains('${course.folder}$id.txt'), reason: id);
        expect(assets, contains('${course.folder}$id.practice.txt'), reason: id);
        final lesson = await loadPhysics22Unit(rootBundle, id, assets);
        expect(lesson.plan.unitId, id);
        expect(
          lesson.plan.steps.where((s) => s.title.contains('마지막 정리')),
          isNotEmpty,
          reason: id,
        );

        // 개념 원고의 그림 경로가 모두 실제 파일인지 확인.
        final script = await rootBundle.loadString('${course.folder}$id.txt');
        for (final m in _assetRef.allMatches(script)) {
          final path = m[0]!;
          expect(assets, contains(path), reason: '$id 그림 없음: $path');
          expect((await rootBundle.load(path)).lengthInBytes, greaterThan(1000));
          conceptFigures++;
        }
        final figureBeats = lesson.plan.steps
            .expand((s) => s.beats)
            .where((beat) => beat.figure != null)
            .length;
        expect(
          figureBeats,
          greaterThanOrEqualTo(_assetRef.allMatches(script).length),
          reason: '$id 개념 그림이 화면에 연결되지 않았어요',
        );

        // 문항 자료 그림은 자료 ID(R1~R3)에 하나씩만 붙어요.
        for (final entry in lesson.images.entries) {
          expect(entry.key, matches(RegExp(r'^R[1-3]$')), reason: id);
          expect(entry.value, startsWith('${course.folder}${id}_${entry.key}_Q_'));
          expect(assets, contains(entry.value), reason: entry.value);
          expect(
            (await rootBundle.load(entry.value)).lengthInBytes,
            greaterThan(1000),
          );
          questionFigures++;
        }

        final counts = <PracticeStage, int>{};
        for (final stage in PracticeStage.values) {
          final items = lesson.items(stage, round: 0);
          expect(items, isNotEmpty, reason: '$id $stage');
          counts[stage] = items.length;
          if (stage == PracticeStage.ox) {
            expect(items, hasLength(10), reason: id);
            expect(items.every((item) => item.wholeStatementOx), isTrue);
          } else {
            for (final item in items) {
              expect(item.wholeStatementOx, isFalse, reason: '${item.id} OX');
              expect(item.options, hasLength(5), reason: item.id);
              expect(item.correctOption, inInclusiveRange(0, 4), reason: item.id);
            }
          }
        }
        expect(counts[PracticeStage.evidence], 2, reason: id);
        expect(counts[PracticeStage.practicalOne], 3, reason: id);
        expect(counts[PracticeStage.practicalTwo], 3, reason: id);
      }
      expect(conceptFigures, course.conceptFigures, reason: course.title);
      expect(questionFigures, course.questionFigures, reason: course.title);
      // 원고에 없는 다음 단원 파일은 없어야 지도 번호와 맞아요.
      final next = '${course.prefix}-${(course.units + 1).toString().padLeft(2, '0')}';
      expect(assets, isNot(contains('${course.folder}$next.txt')));
    }
    expect(assets, isNot(contains(_heldQuestionFigure)));
    // 원고가 아치 다리를 다루지 않아 연결하지 않은 정리그림도 파일은 보관돼 있어요.
    expect(
      assets,
      contains(
        'assets/science/science_history_culture_2022/SHC22-08_C1_arch_bridge.webp',
      ),
    );
  });

  for (final course in _courses) {
    testWidgets('${course.title} opens from the science lab into concept and OX', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.directContentUnlocksV1: [
          LearningPassIds.full('science_live.${course.mapKey}'),
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
          ),
        ),
      );
      await t.pumpAndSettle();
      final hub = _key('subject-lab-science-${course.title}');
      final scroll = find
          .descendant(
            of: _key('subject-lab-scroll-science'),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.scrollUntilVisible(hub, 200, scrollable: scroll);
      await Scrollable.ensureVisible(t.element(hub), alignment: .5);
      await t.pumpAndSettle();
      expect(
        find.descendant(of: hub, matching: find.text('${course.units}차시 학습')),
        findsOneWidget,
      );
      await t.tap(hub);
      final first = '${course.prefix}-01';
      final conceptKey = _key('${course.mapKey}-map-$first-concept');
      await _settleFor(t, conceptKey);
      final last = '${course.prefix}-${course.units.toString().padLeft(2, '0')}';
      final lastUnit = _key('${course.mapKey}-unit-$last');
      final mapScroll = find
          .descendant(
            of: _key('${course.mapKey}-unit-list'),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.scrollUntilVisible(lastUnit, 240, scrollable: mapScroll);
      expect(lastUnit, findsOneWidget);
      await t.scrollUntilVisible(conceptKey, -240, scrollable: mapScroll);
      await t.pumpAndSettle();
      await Scrollable.ensureVisible(t.element(conceptKey), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(conceptKey);
      final concept = find.byType(ElemStepConceptView);
      await _settleFor(t, concept);
      Navigator.of(t.element(concept)).pop();
      await t.pumpAndSettle();
      final oxKey = _key('${course.mapKey}-map-$first-ox');
      await Scrollable.ensureVisible(t.element(oxKey), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(oxKey);
      final assessment = find.byType(AssessmentScreen);
      await _settleFor(t, assessment);
      expect(t.widget<AssessmentScreen>(assessment).items, hasLength(10));
      expect(t.takeException(), isNull);
    });
  }
}
