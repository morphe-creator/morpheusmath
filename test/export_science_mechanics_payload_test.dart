// ignore_for_file: avoid_print
/// 힘역학 Word용 페이로드.
/// flutter test test/export_science_mechanics_payload_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';

void main() {
  test('export science mechanics word payload', () {
    final zoneIds = PhysicsDomain.physics.zoneIds;
    final zones = [
      for (final z in PhysicsForest.zones)
        if (zoneIds.contains(z.id)) z,
    ];
    final topics = <Map<String, dynamic>>[];
    for (final zone in zones) {
      final seen = <String>{};
      for (final level in zone.levels) {
        final topicId = PhysicsForest.topicIdOf(level.id);
        if (!seen.add(topicId)) continue;
        final pages = PhysicsCurriculumPages.forTopic(topicId);
        final practice = PhysicsCurriculumPractice.forTopic(topicId);
        final advanced = PhysicsCurriculumPractice.forLevelId('$topicId-A');
        topics.add({
          'zone': zone.titleKo,
          'topicId': topicId,
          'title': level.titleKo,
          'pages': [
            for (final p in pages)
              {
                'title': p.title,
                'points': p.points,
                'story': p.story,
                'illust': p.illustAsset,
              },
          ],
          'practice': [
            for (final q in practice)
              {
                'id': q.id,
                'question': q.question,
                'choices': q.choices,
                'answer': q.correctIndex + 1,
                'why': q.why,
                'image': q.imageAsset,
                'scene': q.sceneAsset,
              },
          ],
          'advanced': [
            for (final q in advanced)
              {
                'id': q.id,
                'question': q.question,
                'choices': q.choices,
                'answer': q.correctIndex + 1,
                'why': q.why,
                'image': q.imageAsset,
                'scene': q.sceneAsset,
              },
          ],
        });
      }
    }

    final out = File('docs/science/mechanics_word_payload.json');
    out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
      'title': '과학실험실 · 힘역학',
      'topics': topics,
    }));
    expect(topics, isNotEmpty);
    print('wrote ${out.path} topics=${topics.length}');
  });
}
