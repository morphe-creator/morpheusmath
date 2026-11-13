// ignore_for_file: avoid_print
// 밀도(P-FL-01)·부력(P-FL-03) 개념정리 Word용 페이로드.
// flutter test test/export_science_fluid_payload_test.dart
// 그다음 node docs/science/_build_fluid_docx.js
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

const _topics = ['P-FL-01', 'P-FL-03'];

String _titleOf(String topicId) {
  for (final zone in PhysicsForest.zones) {
    for (final level in zone.levels) {
      if (PhysicsForest.topicIdOf(level.id) == topicId) return level.titleKo;
    }
  }
  return topicId;
}

Map<String, dynamic> _item(SciencePredictItem item, {String? id}) => {
      'id': id ?? item.id,
      'question': item.question,
      'choices': item.choices,
      'answer': item.correctIndex + 1,
      'why': item.why,
      // 표는 글자가 아니라 구조 데이터(헤더+행)로 내보낸다. Word에서는 진짜 표로 만든다.
      'tables': [
        for (final t in item.tables)
          {'caption': t.caption, 'headers': t.headers, 'rows': t.rows},
      ],
      // 틀린 보기마다의 이유(정답 자리는 null).
      'wrongReasons': item.wrongReasons,
    };

Map<String, dynamic> _check(String id, int seed) =>
    _item(ScienceConceptChecks.registry.materialize(id, seed: seed)!.item, id: id);

void main() {
  test('export science fluid (density/buoyancy) word payload', () {
    final topics = <Map<String, dynamic>>[];
    for (final topicId in _topics) {
      final pages = PhysicsCurriculumPages.forTopic(topicId);
      topics.add({
        'topicId': topicId,
        'title': _titleOf(topicId),
        'practiceCount': PhysicsCurriculumPractice.forTopic(topicId).length,
        'practice': [
          for (final i in PhysicsCurriculumPractice.forTopic(topicId, seed: 1)) _item(i),
        ],
        'advanced': [
          for (final i in PhysicsCurriculumPractice.forLevelId('$topicId-A', seed: 1)) _item(i),
        ],
        'pages': [
          for (final p in pages)
            {
              'title': p.title,
              'points': p.points,
              'story': p.story,
              'glossary': p.glossary,
              'steps': p.steps,
              'tables': [
                for (final t in p.tables)
                  {'caption': t.caption, 'headers': t.headers, 'rows': t.rows},
              ],
              'figures': [
                for (final f in p.figures)
                  {
                    'asset': f.asset,
                    'placeholder': f.placeholder,
                    'caption': f.caption,
                    'takeaway': f.takeaway,
                    'notes': [
                      for (final n in f.notes)
                        {
                          'mark': n.mark.name,
                          'argb': n.mark.argb,
                          'label': n.label,
                          'text': n.text,
                        },
                    ],
                  },
              ],
              'checks': [for (final id in p.checkIds) _check(id, 11)],
            },
        ],
      });
    }
    final out = File('docs/science/fluid_word_payload.json');
    out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
      'title': '과학실험실 · 밀도와 부력',
      'topics': topics,
    }));
    final figures = [
      for (final t in topics)
        for (final p in t['pages'] as List)
          for (final f in (p as Map)['figures'] as List) f,
    ];
    print('wrote ${out.path} topics=${topics.length} figures=${figures.length}');
    expect(figures.length, 25);
  });
}
