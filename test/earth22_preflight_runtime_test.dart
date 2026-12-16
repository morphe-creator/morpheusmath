import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_development_adapter.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_presentation_adapter.dart';

void main() {
  final fixture = Platform.environment['EARTH22_FIXTURE_DIR'];
  test(
    '지구과학 원본 16개와 보충 2개: 순서, 붙는 그림, 4종 문항, 대결 185',
    () {
      final dir = Directory(fixture!);
      final index = Earth22DevelopmentIndex.parse(
        File('${dir.path}/earth22_general_index.json').readAsStringSync(),
      );
      final delta =
          jsonDecode(
                File(
                  '${dir.path}/earth22_duel_additive_delta.json',
                ).readAsStringSync(),
              )
              as Earth22Json;
      var examItems = 0,
          checks = 0,
          supplements = 0,
          illustratedBeats = 0,
          assetOverrides = 0;
      final appIds = <String>{};
      void checkSteps(List<dynamic> steps) {
        for (final step in steps) {
          for (var i = 0; i < step.beats.length; i++) {
            final beat = step.beats[i];
            if (beat.prompt != null) {
              checks++;
              expect(
                step.fields.containsKey('beat$i'),
                isFalse,
                reason: step.title,
              );
            }
            if (step.fields.containsKey('beat$i')) {
              illustratedBeats++;
              expect(beat.prompt, isNull);
              expect(
                (step.fields['beat$i'] as String).startsWith(earth22AssetRoot),
                isTrue,
              );
            }
          }
        }
      }

      for (final entry in index.units.entries) {
        final plan = earth22LessonPlan(entry.value);
        expect(plan.unitId, entry.key);
        checkSteps(plan.steps);
        checkSteps(plan.supplements);
        final extra = (entry.value['optionalLearning'] as List)
            .cast<Earth22Json>();
        supplements += extra.length;
        for (final unit in [entry.value, ...extra]) {
          for (final phase in Earth22AssessmentPhase.values) {
            final items = earth22AssessmentItems(unit, phase);
            for (final item in items) {
              expect(appIds.add(item.id), isTrue);
              examItems++;
            }
          }
          for (final v in (unit['sourceCards'] as Earth22Json).values) {
            if (v['assessmentImage'] != null) assetOverrides++;
          }
        }
        final candidates = earth22DuelCandidates(
          index,
          delta,
          unitIds: {entry.key},
        );
        expect(candidates.length, greaterThanOrEqualTo(10), reason: entry.key);
      }
      final all = earth22DuelCandidates(
        index,
        delta,
        unitIds: index.units.keys.toSet(),
      );
      expect(all, hasLength(185));
      expect(examItems, 422);
      expect(checks, 48);
      expect(supplements, 2);
      if (Platform.environment['EARTH22_EXPECT_VARIANTS'] == '1') {
        expect(assetOverrides, 4);
      }
      expect(illustratedBeats, greaterThanOrEqualTo(50));
    },
    skip: fixture == null
        ? '실제 검수 묶음 경로를 EARTH22_FIXTURE_DIR에 지정해 주세요.'
        : false,
  );
}
