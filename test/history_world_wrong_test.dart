import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_world_exam.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const question = SocialQuestion(
    id: 'HST3-111-P-001',
    group: '개념 확인',
    prompt: '역사로 남기는 일의 특징으로 알맞은 것은?',
    choices: ['모든 과거', '선택된 기록', '미래의 일', '상상만의 이야기'],
    answerIndex: 1,
    explanation: '일어난 일 가운데 일부만 기록되어 역사가 됩니다.',
  );

  const shuffled = <int>[2, 1, 0, 3]; // correct display index = 1

  Future<HistoryWrongRepository> repo() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    return HistoryWrongRepository(prefs);
  }

  test('세계사 연습 문항은 섞인 보기 순서로 오답노트에 남고, 같은 id는 한 번만 저장된다', () async {
    final store = await repo();
    final item = HistoryWorldExam.facedPredictItem(question, shuffled);
    expect(item.choices, ['미래의 일', '선택된 기록', '모든 과거', '상상만의 이야기']);
    expect(item.correctIndex, 1);
    final labels = HistoryWorldExam.labelsForUnit('HST3-111');

    await store.applyOne(
      classroom: HistoryWrongClassroom.world,
      item: item,
      pickedIndex: 0,
      correct: false,
      labels: labels,
      levelId: 'HST3-111',
    );
    await store.applyOne(
      classroom: HistoryWrongClassroom.world,
      item: item,
      pickedIndex: 2,
      correct: false,
      labels: labels,
      levelId: 'HST3-111',
    );

    final list = store.listFor(HistoryWrongClassroom.world);
    expect(list, hasLength(1));
    expect(list.single.itemId, question.id);
    expect(list.single.wrongCount, 2);
    expect(list.single.lastPickedIndex, 2);
    expect(list.single.choices[list.single.lastPickedIndex], '모든 과거');
    expect(list.single.topicTitleKo, '역사의 의미와 역사 학습의 목적');
    expect(list.single.zoneTitleKo, '역사 학습의 기초');
    expect(store.countFor(HistoryWrongClassroom.foundation), 0);
  });

  test('세계사 연습을 다시 풀어 맞히면 노트에서 빠진다', () async {
    final store = await repo();
    final item = HistoryWorldExam.facedPredictItem(question, shuffled);
    final labels = HistoryWorldExam.labelsForUnit('HST3-111');
    await store.applyOne(
      classroom: HistoryWrongClassroom.world,
      item: item,
      pickedIndex: 0,
      correct: false,
      labels: labels,
    );
    expect(store.countFor(HistoryWrongClassroom.world), 1);

    await store.applyOne(
      classroom: HistoryWrongClassroom.world,
      item: item,
      pickedIndex: item.correctIndex,
      correct: true,
      labels: labels,
    );
    expect(store.listFor(HistoryWrongClassroom.world), isEmpty);
  });
}