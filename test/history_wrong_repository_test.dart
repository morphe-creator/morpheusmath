import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const item = SciencePredictItem(
    id: 'HST2-322-01-P-1',
    question: '다루가치는?',
    choices: ['안찰사', '병마사', '사심관', '다루가치'],
    correctIndex: 3,
    why: '몽골의 감시 관리입니다.',
    keepChoiceOrder: true,
  );

  const other = SciencePredictItem(
    id: 'HST2-322-01-P-2',
    question: '천도지는?',
    choices: ['개경', '서경', '강화도', '진도'],
    correctIndex: 2,
    why: '1232년 강화도입니다.',
    keepChoiceOrder: true,
  );

  const labels = HistoryWrongLabels(
    topicId: 'HST2-322-01',
    topicTitleKo: '몽골의 침입과 강화도 천도',
    zoneId: 'HST2-32',
    zoneTitleKo: '3-2-2 고려의 대몽 항쟁',
  );

  Future<HistoryWrongRepository> repo() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    return HistoryWrongRepository(prefs);
  }

  test('틀린 문항을 저장한다', () async {
    final store = await repo();
    await store.applyOne(
      classroom: HistoryWrongClassroom.foundation,
      item: item,
      pickedIndex: 0,
      correct: false,
      labels: labels,
    );
    final list = store.listFor(HistoryWrongClassroom.foundation);
    expect(list, hasLength(1));
    expect(list.single.itemId, item.id);
    expect(list.single.lastPickedIndex, 0);
    expect(list.single.wrongCount, 1);
    expect(list.single.question, item.question);
    expect(store.countFor(HistoryWrongClassroom.standard), 0);
  });

  test('같은 문항은 한 번만 남기고 틀린 횟수만 늘린다', () async {
    final store = await repo();
    await store.applyOne(
      classroom: HistoryWrongClassroom.foundation,
      item: item,
      pickedIndex: 0,
      correct: false,
      labels: labels,
    );
    await store.applyOne(
      classroom: HistoryWrongClassroom.foundation,
      item: item,
      pickedIndex: 1,
      correct: false,
      labels: labels,
    );
    await store.applyOne(
      classroom: HistoryWrongClassroom.foundation,
      item: other,
      pickedIndex: 0,
      correct: false,
      labels: labels,
    );
    final list = store.listFor(HistoryWrongClassroom.foundation);
    expect(list, hasLength(2));
    final first = list.firstWhere((record) => record.itemId == item.id);
    expect(first.wrongCount, 2);
    expect(first.lastPickedIndex, 1);
    expect(
      store.listFor(HistoryWrongClassroom.foundation).any(
            (record) => record.itemId == other.id && record.wrongCount == 1,
          ),
      isTrue,
    );
  });

  test('복습에서 3번 연속 맞혀야 노트에서 빠진다', () async {
    final store = await repo();
    await store.applyAnswers(
      classroom: HistoryWrongClassroom.foundation,
      items: [item, other],
      answers: const [0, 0],
      levelId: 'HST2-322-01',
    );
    // labels derived may run; ensure they were saved even without explicit labels
    expect(store.countFor(HistoryWrongClassroom.foundation), 2);

    for (var i = 0; i < 3; i++) {
      await store.applyOne(
        classroom: HistoryWrongClassroom.foundation,
        item: item, pickedIndex: item.correctIndex, correct: true, labels: labels, review: true,
      );
      expect(store.countFor(HistoryWrongClassroom.foundation), i < 2 ? 2 : 1);
    }
    final list = store.listFor(HistoryWrongClassroom.foundation);
    expect(list, hasLength(1));
    expect(list.single.itemId, other.id);

    for (var i = 0; i < 3; i++) {
      await store.applyAnswers(classroom: HistoryWrongClassroom.foundation,
        items: [other], answers: [other.correctIndex], review: true);
    }
    expect(store.listFor(HistoryWrongClassroom.foundation), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.historyWrongPool), isNull);
  });
}