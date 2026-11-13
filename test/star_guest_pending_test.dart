import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late GamificationRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repo = GamificationRepository(prefs);
    await repo.setStarsAbsolute(red: 10, blue: 10, yellow: 10);
  });

  tearDown(() {
    GamificationRepository.signedInCheck = null;
    GamificationRepository.deferServerGrants = null;
  });

  group('게스트는 별을 받지 않는다', () {
    test('하늘·노랑·만능 환급·보상 모두 무시', () async {
      GamificationRepository.signedInCheck = () => false;
      for (final kind in StarKind.values) {
        await repo.addStars(kind, 3, category: StarLedgerCategory.refund);
        await repo.addStars(kind, 3, category: StarLedgerCategory.ad);
      }
      expect(repo.redStars, 10);
      expect(repo.blueStars, 10);
      expect(repo.yellowStars, 10);
      expect(repo.pendingStarGrantEvents(), isEmpty);
    });

    test('게스트 교환 불가(만능별도 그대로)', () async {
      GamificationRepository.signedInCheck = () => false;
      expect(await repo.exchangeRedToBlue(1), isFalse);
      expect(await repo.exchangeRedToYellow(1), isFalse);
      expect(repo.redStars, 10);
    });

    test('게스트도 가진 별은 쓸 수 있다', () async {
      GamificationRepository.signedInCheck = () => false;
      expect(await repo.spendStars(StarKind.blue, 2), isTrue);
      expect(repo.blueStars, 8);
    });

    test('로그인 상태(서버 확인 전)에는 하늘별 환급은 바로 반영', () async {
      GamificationRepository.signedInCheck = () => true;
      await repo.addStars(StarKind.blue, 1, category: StarLedgerCategory.refund);
      expect(repo.blueStars, 11);
    });
  });

  group('대기열이 있으면 서버 잔액으로 덮지 않는다', () {
    test('보내지 않은 사용이 있으면 적용 안 함, 보낸 뒤엔 적용', () async {
      await repo.spendStars(StarKind.blue, 1);
      expect(repo.blueStars, 9);
      expect(await repo.applyServerBalances(blue: 50), isFalse);
      expect(repo.blueStars, 9);
      final ids = repo
          .pendingStarSpendEvents()
          .map((e) => e['eventId'].toString())
          .toSet();
      await repo.markStarSpendEventsUploaded(ids);
      expect(await repo.applyServerBalances(blue: 50), isTrue);
      expect(repo.blueStars, 50);
      expect(repo.redStars, 10);
    });

    test('사용 이벤트의 balanceAfter 는 차감 후 잔액', () async {
      await repo.spendStars(StarKind.yellow, 4);
      final e = repo.pendingStarSpendEvents().single;
      expect(e['balanceAfter'], 6);
      expect(repo.yellowStars, 6);
    });
  });

  test('대기열이 넘치면 버리지 않고 합계로 압축', () async {
    await repo.setStarsAbsolute(red: 10, blue: 5000, yellow: 10);
    const n = GamificationRepository.spendEventCap + 5;
    for (var i = 0; i < n; i++) {
      await repo.spendStars(StarKind.blue, 1, recordLedger: true);
    }
    final events = repo.pendingStarSpendEvents();
    expect(events.length, lessThanOrEqualTo(GamificationRepository.spendEventCap));
    final total = events.fold<int>(
      0,
      (s, e) => s + (e['amount'] as num).toInt(),
    );
    expect(total, n);
    expect(
      events.where((e) => e['category'] == 'compacted').length,
      greaterThanOrEqualTo(1),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
