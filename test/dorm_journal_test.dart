import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<DormRepository> makeRepo() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  return DormRepository(prefs, GamificationRepository(prefs));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('이름 저장 후 제목은 {name}의 기숙사', () async {
    final repo = await makeRepo();
    expect(repo.hasOwnerName, isFalse);
    expect(await repo.setOwnerName('  장휘  '), isTrue);
    expect(repo.ownerName, '장휘');
    expect(repo.ownerDormTitle, '장휘의 기숙사');
    expect(dormTitleFor('장휘'), '장휘의 기숙사');
    expect(await repo.setOwnerName('   '), isFalse);
    expect(repo.ownerName, '장휘');
    expect(await repo.setOwnerName('abcdefghijklm'), isFalse);
  });

  test('일기 같은 날 저장·덮어쓰기', () async {
    final repo = await makeRepo();
    final day = DateTime(2026, 9, 3, 21, 10);
    expect(repo.diaryOn(day), isNull);
    await repo.saveDiary(day, '오늘 수학을 했다.');
    expect(repo.diaryOn(day)?.body, '오늘 수학을 했다.');
    expect(repo.diaryOn(DateTime(2026, 9, 3))?.body, '오늘 수학을 했다.');
    await repo.saveDiary(day, '저녁에 다시 적음');
    expect(repo.diaryOn(day)?.body, '저녁에 다시 적음');
    expect(repo.diaryDays, [DateTime(2026, 9, 3)]);
  });

  test('학습일지 체크리스트 추가·토글', () async {
    final repo = await makeRepo();
    final day = DateTime(2026, 9, 3);
    var p = repo.plannerOn(day);
    expect(p.todayItems, isEmpty);
    p = p.copyWith(
      todayItems: const [
        DormPlannerItem(text: '수학 1단원'),
        DormPlannerItem(text: '영어 단어'),
      ],
    );
    await repo.savePlanner(p);
    var loaded = repo.plannerOn(day);
    expect(loaded.todayItems.map((e) => e.text), ['수학 1단원', '영어 단어']);
    expect(loaded.todayItems.every((e) => !e.done), isTrue);
    loaded = loaded.copyWith(
      todayItems: [
        loaded.todayItems[0].copyWith(done: true),
        loaded.todayItems[1],
      ],
    );
    await repo.savePlanner(loaded);
    final again = repo.plannerOn(day);
    expect(again.todayItems[0].done, isTrue);
    expect(again.todayItems[1].done, isFalse);
    expect(again.todayItems[0].text, '수학 1단원');
  });

  test('어제 내일 할 일과 체크 안 한 오늘 할 일이 다음날로 넘어온다', () async {
    final repo = await makeRepo();
    final day = DateTime(2026, 9, 3);
    await repo.savePlanner(
      DormPlannerDay(
        day: day,
        todayItems: const [
          DormPlannerItem(text: '끝난 수학', done: true),
          DormPlannerItem(text: '남은 영어'),
        ],
        tomorrowItems: const [
          DormPlannerItem(text: '과학 실험'),
        ],
        selfScore: 8,
      ),
    );
    final next = repo.plannerOn(DateTime(2026, 9, 4));
    expect(next.todayItems.map((e) => e.text), ['과학 실험', '남은 영어']);
    expect(next.todayItems.every((e) => !e.done), isTrue);
    expect(next.rolledIn, isTrue);

    await repo.savePlanner(
      DormPlannerDay(
        day: DateTime(2026, 9, 4),
        todayItems: const [DormPlannerItem(text: '이미 있음')],
      ),
    );
    final filled = repo.plannerOn(DateTime(2026, 9, 4));
    expect(filled.todayItems.map((e) => e.text), ['이미 있음']);
  });

  test('평가를 안 하고 체크도 안 한 오늘 할 일은 다음날로 넘어간다', () async {
    final repo = await makeRepo();
    await repo.savePlanner(
      DormPlannerDay(
        day: DateTime(2026, 9, 3),
        todayItems: const [
          DormPlannerItem(text: '복습'),
          DormPlannerItem(text: '문제 풀이'),
        ],
      ),
    );
    final next = repo.plannerOn(DateTime(2026, 9, 4));
    expect(next.todayItems.map((e) => e.text), ['복습', '문제 풀이']);
    expect(next.selfScore, isNull);
  });

  test('하루를 건너뛰어도 밀린 할 일이 따라온다', () async {
    final repo = await makeRepo();
    await repo.savePlanner(
      DormPlannerDay(
        day: DateTime(2026, 9, 1),
        tomorrowItems: const [DormPlannerItem(text: '밀린 숙제')],
      ),
    );
    final wed = repo.plannerOn(DateTime(2026, 9, 3));
    expect(wed.todayItems.map((e) => e.text), ['밀린 숙제']);
  });

  test('일기 내용이 없으면 비밀번호를 묻지 않는다', () async {
    final repo = await makeRepo();
    expect(repo.hasAnyDiaryText, isFalse);
    expect(repo.hasDiaryPassword, isFalse);
    await repo.saveDiary(DateTime(2026, 9, 4), '   ');
    expect(repo.hasAnyDiaryText, isFalse);
    await repo.saveDiary(DateTime(2026, 9, 4), '오늘 비가 왔다.');
    expect(repo.hasAnyDiaryText, isTrue);
    expect(await repo.setDiaryPassword('1234'), isTrue);
    expect(repo.hasDiaryPassword, isTrue);
    expect(repo.checkDiaryPassword('1234'), isTrue);
    expect(repo.checkDiaryPassword('0000'), isFalse);
    expect(await repo.setDiaryPassword('12'), isFalse);
    await repo.saveDiary(DateTime(2026, 9, 4), '');
    expect(repo.hasAnyDiaryText, isFalse);
  });

  test('저장 키 이름이 기숙사 일기·학습일지다', () {
    expect(StorageKeys.dormOwnerName, 'dorm_owner_name');
    expect(StorageKeys.dormDiaryJson, 'dorm_diary_json');
    expect(StorageKeys.dormDiaryPassword, 'dorm_diary_password');
    expect(StorageKeys.dormPlannerJson, 'dorm_planner_json');
  });
}