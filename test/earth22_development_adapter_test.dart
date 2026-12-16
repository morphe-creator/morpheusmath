import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_development_adapter.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_presentation_adapter.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Earth22Json _base(String id) => {
  'id': id,
  'title': '태풍이 지나가는 날',
  'optionalLearning': [],
  'conceptSections': [
    {'id': 'intro', 'heading': '도입', 'line': 1, 'beats': []},
    {
      'id': 'step-1',
      'heading': '자료 읽기',
      'line': 3,
      'beats': [
        {'line': 8, 'text': '북반구의 태풍은 반시계 방향으로 돌아요.', 'speaker': 'horong'},
        {'line': 12, 'text': '손으로 방향을 그려 봤어요.', 'speaker': 'student'},
      ],
    },
  ],
  'conceptChecks': [
    {
      'section': 'step-1',
      'line': 11,
      'prompt': '동쪽에서 무엇이 합쳐지나요?',
      'correctIndex': 0,
      'options': ['같은 방향', '반대 방향', '수직 방향'],
      'reactions': ['1: 두 방향이 북쪽입니다.', '반대 방향: 동쪽의 회전도 북쪽이에요.'],
    },
  ],
  'visual': [
    {
      'trigger': 'source_line_reference',
      'section': 'step-1',
      'line': 10,
      'asset': 'media/EARTH22-04/EARTH22-04-C03.webp',
    },
    {
      'trigger': 'assessment_source_card',
      'line': 10,
      'asset': 'media/EARTH22-04/EARTH22-04-C03.webp',
    },
  ],
  'assessment': {
    'ox': [
      {
        'id': 'ox1',
        'prompt': '바람은 언제나 일정하다.',
        'isTrue': false,
        'explanation': '언제나 그렇지는 않아요.',
        'correction': '언제나 일정하지는 않다.',
      },
    ],
    'dataPractice': [
      {
        'id': 'data1',
        'prompt': '중심 동쪽에서 두 성분을 합치면?',
        'sourceCard': 'C03',
        'explanation': '방향이 같아 더해요.',
        'options': ['북쪽 30', '남쪽 30', '북쪽 20', '동쪽 30', '남쪽 20'],
        'correctIndex': 0,
        'optionFeedback': [
          '맞아요.',
          '남쪽이 아니에요.',
          '더해요.',
          '동쪽이 아니에요.',
          '서쪽 지점의 결과입니다.',
        ],
      },
    ],
    'practice1': [],
    'practice2': [],
  },
  'sourceCards': {
    'C03': {
      'title': '성분과 합성 결과',
      'text': '북쪽 5 m/s, 북쪽 25 m/s',
      'image': 'media/EARTH22-04/EARTH22-04-C03.webp',
      'assessmentImage': 'media/EARTH22-04/EARTH22-04-C03-assessment.webp',
      'assessmentTitle': '북진 태풍의 이동과 회전',
      'assessmentAlt': '북쪽으로 향하는 두 성분.',
    },
  },
};

void main() {
  test('16차시 목록의 누락·중복·교체를 감지한다', () {
    final ids = List.generate(
      16,
      (i) => 'EARTH22-${(i + 1).toString().padLeft(2, '0')}',
    );
    final units = {for (final id in ids) id: _base(id)};
    final good = jsonEncode({'lessonOrder': ids, 'units': units});
    expect(Earth22DevelopmentIndex.parse(good).lessonOrder.length, 16);
    final reordered = jsonEncode({
      'lessonOrder': ids.reversed.toList(),
      'units': units,
    });
    expect(
      () => Earth22DevelopmentIndex.parse(reordered),
      throwsFormatException,
    );
  });

  test('자료는 해당 원문 줄에만 나타나고 물음과 분리한다', () {
    final base = _base('EARTH22-04');
    base['optionalLearning'] = [_base('EARTH22-04-SUPP')];
    final plan = earth22LessonPlan(base);
    final step = plan.steps.single;
    expect(step.beats.map((b) => b.speech), [
      '북반구의 태풍은 반시계 방향으로 돌아요.',
      '그림을 함께 살펴봐요.',
      '',
      '손으로 방향을 그려 봤어요.',
    ]);
    expect(step.fields, {
      'beat1': '${earth22AssetRoot}media/EARTH22-04/EARTH22-04-C03.webp',
    });
    expect(step.beats[2].prompt?.answer, '같은 방향');
    expect(step.beats[2].prompt?.reactions['같은 방향'], '두 방향이 북쪽입니다.');
    expect(step.beats[2].prompt?.reactions['반대 방향'], '동쪽의 회전도 북쪽이에요.');
    expect(step.beats.last.student, isTrue);
    expect(plan.supplements, hasLength(1));
  });

  test('평가 전용 자료를 우선 사용하고 5지선다 반응을 보존한다', () {
    final unit = _base('EARTH22-04');
    final q = (unit['assessment']['dataPractice'] as List).first as Earth22Json;
    final card = earth22AssessmentCard(unit, q)!;
    expect(card.title, '북진 태풍의 이동과 회전');
    expect(card.alt, '북쪽으로 향하는 두 성분.');
    expect(card.image, endsWith('EARTH22-04-C03-assessment.webp'));
    expect(earth22AssessmentCard(unit, {'sourceCard': null}), isNull);
    expect(
      () => earth22AssessmentCard(unit, {'sourceCard': 'missing'}),
      throwsFormatException,
    );
    expect(() => earth22ImagePath('../test.webp'), throwsFormatException);
    final item = earth22AssessmentItems(
      unit,
      Earth22AssessmentPhase.dataPractice,
    ).single;
    expect(item.correctOption, 0);
    expect(item.options[item.correctOption!], '북쪽 30');
    expect(item.optionFeedback.length, 5);
    expect(
      Earth22AssessmentPhase.dataPractice.screenMode,
      AssessmentMode.practice1,
    );
    final ox = earth22AssessmentItems(unit, Earth22AssessmentPhase.ox).single;
    expect(ox.wholeStatementOx, isTrue);
    expect(ox.isTrue, isFalse);
  });

  test('대결은 선택한 차시의 승인 텍스트 OX만 합산한다', () {
    final ids = List.generate(
      16,
      (i) => 'EARTH22-${(i + 1).toString().padLeft(2, '0')}',
    );
    Map<String, dynamic> record(String id, String type) => {
      'id': 'earth22-general:$id:$type',
      'sourceUnitId': id,
      'routeKey': 'earth22-general:$id',
      'phase': 'ox',
      'standaloneCandidate': true,
      'duelEligibleCandidate': true,
      'isTrue': false,
      'correctIndex': 1,
      'sourceCard': null,
      'prompt': '문장 $type',
      'explanation': '근거 $type',
    };
    final units = {for (final id in ids) id: _base(id)};
    for (final id in ids) {
      final q = record(id, 'O01');
      units[id]!['assessment']['ox'] = [q];
      units[id]!['duelCandidateIds'] = [q['id']];
    }
    final index = Earth22DevelopmentIndex.parse(
      jsonEncode({'lessonOrder': ids, 'units': units}),
    );
    final delta = {
      'records': [record(ids[0], 'NEW'), record(ids[1], 'NEW')],
    };
    final items = earth22DuelCandidates(index, delta, unitIds: {ids[0]});
    expect(items.map((q) => q.routeKey).toSet(), {
      'earth22-general:EARTH22-01',
    });
    expect(items.map((q) => q.correctIndex), [1, 1]);
    expect(items, hasLength(2));
    expect(index.units[ids[0]]!['assessment']['ox'], hasLength(1));
    expect(
      () => earth22DuelCandidates(
        index,
        {
          'records': [record(ids[0], 'O01')],
        },
        unitIds: {ids[0]},
      ),
      throwsFormatException,
    );
  });
}
