import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버 seedStarBalance / recordStarSpend 규칙을 그대로 옮긴 작은 모형.
class FakeServer {
  final Map<String, int> progress = {};
  final Set<String> seedDone = {};
  final Set<String> seenEvents = {};

  void recordSpend(Map<String, dynamic> e) {
    if (!seenEvents.add(e['eventId'] as String)) return;
    final key = '${e['kind']}Stars';
    final cur = progress[key];
    if (cur == null) return; // 시드 전: 기록만
    final next = cur - (e['amount'] as int);
    progress[key] = next < 0 ? 0 : next;
  }

  void seed(Map<String, int> device) {
    for (final entry in device.entries) {
      if (progress.containsKey(entry.key) || seedDone.contains(entry.key)) continue;
      progress[entry.key] = entry.value > 9999 ? 9999 : entry.value;
      seedDone.add(entry.key);
    }
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('대기 사용을 먼저 보내고 시드하면 기기 잔액이 그대로 보존된다(이중 차감 없음)', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = GamificationRepository(prefs);
    await repo.setStarsAbsolute(red: 12, blue: 40, yellow: 55);
    await repo.spendStars(StarKind.blue, 3, category: StarLedgerCategory.mathLesson);
    await repo.spendStars(StarKind.yellow, 1, category: StarLedgerCategory.enExam);
    expect(repo.blueStars, 37);

    final server = FakeServer();
    // 1) 대기열 먼저: 서버 잔액이 없으니 기록만 된다.
    for (final e in repo.pendingStarSyncEvents()) {
      server.recordSpend(e);
    }
    await repo.markStarSpendEventsUploaded(
      repo.pendingStarSpendEvents().map((e) => e['eventId'] as String).toSet(),
    );
    expect(repo.pendingStarSyncEvents(), isEmpty);
    // 2) 대기열이 빈 뒤에 시드
    server.seed({
      'redStars': repo.redStars,
      'blueStars': repo.blueStars,
      'yellowStars': repo.yellowStars,
    });
    expect(server.progress, {'redStars': 12, 'blueStars': 37, 'yellowStars': 54});

    // 3) 시드는 다시 안 된다. 이후 사용은 서버에서 정상 차감.
    server.seed({'blueStars': 999});
    expect(server.progress['blueStars'], 37);
    await repo.spendStars(StarKind.blue, 2, category: StarLedgerCategory.mathLesson);
    for (final e in repo.pendingStarSyncEvents()) {
      server.recordSpend(e);
    }
    expect(server.progress['blueStars'], 35);
    expect(repo.blueStars, 35);
  });

  test('새 설치 사용자는 기기 시작값(노랑 30)이 시드된다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = GamificationRepository(prefs);
    final server = FakeServer()
      ..seed({
        'redStars': repo.redStars,
        'blueStars': repo.blueStars,
        'yellowStars': repo.yellowStars,
      });
    expect(server.progress['yellowStars'], StarEconomy.initialYellowStars);
  });
}
