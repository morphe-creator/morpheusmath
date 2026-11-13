import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_record_migration.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _newTopics = [
  'HST2-614-01',
  'HST2-614-02',
  'HST2-614-03',
  'HST2-615-01',
  'HST2-615-02',
  'HST2-615-03',
  'HST2-616-01',
  'HST2-616-02',
  'HST2-616-03',
  'HST2-642-04',
  'HST2-441-04',
  'HST2-442-04',
  'HST2-612-04',
  'HST2-612-05',
  'HST2-614-04',
  'HST2-615-04',
];

void main() {
  test('새 단원이 중등 트리에 근대·일제 순서로 들어 있다', () {
    final ids = HistoryTree.foundation.zoneIds;
    for (final id in ['h2-614', 'h2-615', 'h2-616']) {
      expect(ids, contains(id));
      expect(HistoryForest.zones.any((z) => z.id == id), isTrue, reason: id);
    }
    expect(ids.sublist(ids.indexOf('h2-611'), ids.indexOf('h2-621') + 1), [
      'h2-611',
      'h2-614',
      'h2-615',
      'h2-616',
      'h2-612',
      'h2-621',
    ]);
    final labels = [
      for (final z in HistoryForest.zones)
        if (z.id.startsWith('h2-6')) z.titleKo.split(' ').first,
    ];
    expect(labels.toSet().length, labels.length, reason: labels.join(', '));
  });

  test('새 차시마다 개념 5쪽·연습 6문항·암기 퀴즈가 있다', () {
    for (final topic in _newTopics) {
      expect(HistoryForest.byId('$topic-T'), isNotNull, reason: topic);
      expect(HistoryForest.byId('$topic-P'), isNotNull, reason: topic);
      expect(HistoryPages.forTopic(topic).length, 5, reason: topic);
      expect(HistoryPractice.forTopic(topic).length, 6, reason: topic);
      final pack = HistoryMemory.forTopic(topic);
      expect(pack, isNotNull, reason: topic);
      expect(pack!.quizzes, isNotEmpty, reason: topic);
    }
  });

  test('611 다음 차시는 새 근대 단원으로 이어진다', () {
    expect(HistoryForest.nextPlayableId('HST2-611-03-P'), 'HST2-614-01-T');
    expect(HistoryForest.nextPlayableId('HST2-614-03-P'), 'HST2-614-04-T');
    expect(HistoryForest.nextPlayableId('HST2-614-04-P'), 'HST2-615-01-T');
    expect(HistoryForest.nextPlayableId('HST2-615-03-P'), 'HST2-615-04-T');
    expect(HistoryForest.nextPlayableId('HST2-615-04-P'), 'HST2-616-01-T');
    expect(HistoryForest.nextPlayableId('HST2-441-03-P'), 'HST2-441-04-T');
    expect(HistoryForest.nextPlayableId('HST2-442-03-P'), 'HST2-442-04-T');
    expect(HistoryForest.nextPlayableId('HST2-612-03-P'), 'HST2-612-04-T');
    expect(HistoryForest.nextPlayableId('HST2-612-04-P'), 'HST2-612-05-T');
    expect(HistoryForest.nextPlayableId('HST2-616-03-P'), 'HST2-612-01-T');
    expect(HistoryForest.nextPlayableId('HST2-642-03-P'), 'HST2-642-04-T');
  });

  test('최명길 주화론 문항은 병자호란 다음 차시에서 학습한다', () {
    final earlier = HistoryMemory.forTopic('HST2-442-03')!;
    final later = HistoryMemory.forTopic('HST2-442-04')!;

    expect(
      earlier.quizzes.any(
        (item) =>
            item.question.contains('최명길') || item.choices.contains('최명길'),
      ),
      isFalse,
      reason: '최명길은 다음 차시인 주화론과 척화론에서 처음 인물 문제로 확인해야 한다.',
    );

    final choeMyeongGil = later.quizzes.singleWhere(
      (item) => item.question.contains('청과 화의해'),
    );
    expect(
      choeMyeongGil.choices[choeMyeongGil.correctIndex],
      '최명길',
    );
    expect(
      HistoryPractice.forTopic('HST2-442-04').any(
        (item) =>
            item.question.contains('청과 화의') &&
            item.choices[item.correctIndex] == '최명길',
      ),
      isTrue,
    );
  });

  test('611-02·03 기록만 한 번 지운다', () async {
    final before = {
      'history': {
        'HST2-611-01-P': {'score': 90, 'at': '2026-10-01T00:00:00'},
        'HST2-611-02-T': {'score': 80, 'at': '2026-10-01T00:00:00'},
        'HST2-611-02-P': {'score': 70, 'at': '2026-10-01T00:00:00'},
        'HST2-611-03-P': {'score': 60, 'at': '2026-10-01T00:00:00'},
        'HST2-612-01-P': {'score': 50, 'at': '2026-10-01T00:00:00'},
      },
      'korean': {
        'HST2-611-02-P': {'score': 10, 'at': '2026-10-01T00:00:00'},
      },
    };
    SharedPreferences.setMockInitialValues({
      SchoolRecordRepository.storageKey: jsonEncode(before),
    });
    final prefs = await SharedPreferences.getInstance();
    await HistoryRecordMigration.runIfNeeded(prefs);
    var data =
        jsonDecode(prefs.getString(SchoolRecordRepository.storageKey)!)
            as Map<String, dynamic>;
    expect((data['history'] as Map).keys.toSet(), {
      'HST2-611-01-P',
      'HST2-612-01-P',
    });
    expect((data['korean'] as Map).keys, ['HST2-611-02-P']);
    expect(prefs.getBool(HistoryRecordMigration.doneKey), isTrue);

    // 두 번째 실행은 새 기록을 건드리지 않는다.
    await SchoolRecordRepository(
      prefs,
    ).save(subject: 'history', stageId: 'HST2-611-02-P', score: 100);
    await HistoryRecordMigration.runIfNeeded(prefs);
    data =
        jsonDecode(prefs.getString(SchoolRecordRepository.storageKey)!)
            as Map<String, dynamic>;
    expect((data['history'] as Map).containsKey('HST2-611-02-P'), isTrue);
  });
}
