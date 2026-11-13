import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 재연결 시 서버 잔액 정합성:
/// - 오프라인 사용은 기기에 쌓였다가 서버 잔액에서 빠진다(서버 값이 진실).
/// - 오프라인에서 기기 별이 늘어나 있으면 서버 값으로 강제 교정된다.
void main() {
  late GamificationRepository repo;
  late Map<String, int> server;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repo = GamificationRepository(prefs);
    GamificationRepository.signedInCheck = () => true;
    GamificationRepository.deferServerGrants = () => true;
    server = {'redStars': 5, 'blueStars': 20, 'yellowStars': 12};
    await repo.applyServerProgressMap(Map<String, dynamic>.from(server));
  });

  tearDown(() {
    GamificationRepository.signedInCheck = null;
    GamificationRepository.deferServerGrants = null;
  });

  /// recordStarSpend 흉내: 서버 현재 잔액에서 사용량을 뺀 뒤 확인 처리.
  Future<void> reconnectFlush(Map<StarKind, int> spentByKind) async {
    spentByKind.forEach((kind, n) {
      final key = switch (kind) {
        StarKind.red => 'redStars',
        StarKind.blue => 'blueStars',
        StarKind.yellow => 'yellowStars',
      };
      server[key] = (server[key]! - n).clamp(0, 1 << 30);
    });
    final ids = repo
        .pendingStarSyncEvents()
        .map((e) => e['eventId'].toString())
        .where((id) => id.startsWith('spend'))
        .toSet();
    await repo.markStarSpendEventsUploaded(ids);
  }

  test('오프라인 사용 → 재연결: 서버 잔액에서 차감된 값으로 맞춰진다', () async {
    expect(await repo.spendStars(StarKind.yellow, 3), isTrue);
    expect(await repo.spendStars(StarKind.blue, 4), isTrue);
    expect(repo.yellowStars, 9);
    // 아직 서버에 안 보낸 사용이 있으면 서버 값으로 덮지 않는다(되살아남 방지).
    expect(await repo.applyServerProgressMap(server), isFalse);
    expect(repo.yellowStars, 9);

    // 그 사이 다른 기기에서 서버 노랑별이 2개 줄었다고 가정.
    server['yellowStars'] = server['yellowStars']! - 2;
    await reconnectFlush({StarKind.yellow: 3, StarKind.blue: 4});
    expect(repo.pendingStarSyncEvents(), isEmpty);
    expect(await repo.applyServerProgressMap(server), isTrue);
    expect(repo.yellowStars, 7); // 12 - 2 - 3 : 기기 값(9)이 아니라 서버 기준
    expect(repo.blueStars, 16);
    expect(repo.redStars, 5);
  });

  test('기기 별을 임의로 늘려도 재연결 시 서버 값으로 강제 교정된다', () async {
    await repo.setStarsAbsolute(red: 999, blue: 999, yellow: 999);
    expect(repo.pendingStarSyncEvents(), isEmpty);
    expect(await repo.applyServerProgressMap(server), isTrue);
    expect(repo.redStars, 5);
    expect(repo.blueStars, 20);
    expect(repo.yellowStars, 12);
  });

  test('로그인 오프라인: 노랑·만능 지급은 기기 잔액을 늘리지 않고 서버 확인 대기', () async {
    await repo.addStars(StarKind.yellow, 5, category: StarLedgerCategory.refund);
    await repo.addStars(StarKind.red, 5, category: StarLedgerCategory.refund);
    expect(repo.yellowStars, 12);
    expect(repo.redStars, 5);
    expect(repo.pendingStarGrantEvents(), hasLength(2));
  });

  test('서버 맵에 없는 색은 기기 값을 유지한다', () async {
    expect(await repo.applyServerProgressMap({'yellowStars': 3}), isTrue);
    expect(repo.yellowStars, 3);
    expect(repo.blueStars, 20);
    expect(await repo.applyServerProgressMap(null), isTrue);
    expect(repo.yellowStars, 3);
  });
}