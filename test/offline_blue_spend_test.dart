import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NetworkCheck.debugOverride = () async => false; // 오프라인
  });
  tearDown(() => NetworkCheck.debugOverride = null);

  test('오프라인에서도 하늘 별을 바로 쓰고 사용 기록을 대기열에 남긴다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = GamificationRepository(prefs);
    expect(await NetworkCheck.isOnline(), isFalse);
    final before = repo.blueStars;
    expect(before, greaterThanOrEqualTo(StarEconomy.lessonAttemptCost));

    final ok = await repo.spendStars(
      StarKind.blue,
      StarEconomy.lessonAttemptCost,
      category: StarLedgerCategory.mathLesson,
      labelKo: '연산 레슨 도전',
    );

    expect(ok, isTrue);
    expect(repo.blueStars, before - StarEconomy.lessonAttemptCost);
    final pending = repo.pendingStarSyncEvents();
    expect(pending, hasLength(1));
    expect(pending.single['type'], 'spend');
    expect(pending.single['kind'], 'blue');
    expect(pending.single['eventId'].toString(), startsWith('spend_'));
  });

  test('환급은 사용 기록에 묶여 사용 다음 순서로 대기한다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = GamificationRepository(prefs);
    await repo.spendStars(StarKind.blue, 1, category: StarLedgerCategory.mathLesson);
    await repo.addStars(StarKind.blue, 1, category: StarLedgerCategory.refund);
    final pending = repo.pendingStarSyncEvents();
    expect(pending.map((e) => e['type']), ['spend', 'grant']);
    expect(pending[1]['spendEventId'], pending[0]['eventId']);
  });

  test('처음 설치하면 노랑 별은 30개다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = GamificationRepository(prefs);
    expect(StarEconomy.initialYellowStars, 30);
    expect(repo.yellowStars, 30);
  });

  test('대기열은 앱을 다시 켜도 남아 있다', () async {
    final prefs = await SharedPreferences.getInstance();
    await GamificationRepository(prefs)
        .spendStars(StarKind.yellow, 1, category: StarLedgerCategory.enExam);
    final reopened = GamificationRepository(prefs);
    expect(reopened.pendingStarSyncEvents(), hasLength(1));
  });
}
