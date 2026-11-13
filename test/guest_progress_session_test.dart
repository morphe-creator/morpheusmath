import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/guest_iap_vault.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _guestMath = '{"m1":{"score":40}}';
const _mathA = '{"m1":{"score":90}}';
const _packStars = 10;

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.redStars: StarEconomy.initialRedStars,
    StorageKeys.blueStars: StarEconomy.initialBlueStars,
    StorageKeys.yellowStars: StarEconomy.initialYellowStars,
    ...values,
  });
  return SharedPreferences.getInstance();
}

Future<bool> _buyAsGuest(
  SharedPreferences prefs, {
  required String token,
  int stars = _packStars,
  String productId = 'star_pack_10',
}) async {
  final vault = GuestIapVault(prefs);
  final recorded = await vault.recordGuestGrant(
    GuestIapRecord(
      productId: productId,
      purchaseToken: token,
      stars: stars,
    ),
  );
  if (recorded) {
    await GamificationRepository(prefs).addPurchasedStars(stars, labelKo: '별 충전');
  }
  return recorded;
}

void main() {
  group('게스트 진도·별 세션', () {
    test('로그아웃 구매 후 로그인에서 옮기면 계정에 더하고 게스트에서 뺀다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _guestMath});
      final own = ProgressOwnership(prefs);
      expect(await _buyAsGuest(prefs, token: 'tok-1'), isTrue);
      expect(prefs.getInt(StorageKeys.redStars), 15);

      await own.adoptAccount('A', isReachable: () async => true);
      expect(own.ownerUid, 'A');
      expect(prefs.getInt(StorageKeys.redStars), StarEconomy.initialRedStars);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 15);
      expect(
        prefs.getString(
          ProgressOwnership.backupKey(
            StorageKeys.mathBestScores,
            ProgressOwnership.guestSlot,
          ),
        ),
        _guestMath,
      );
      expect(prefs.containsKey(StorageKeys.mathBestScores), isFalse);

      final vault = GuestIapVault(prefs);
      expect(vault.shouldAskTransfer(), isTrue);
      var grantCalls = 0;
      final moved = await transferGuestStars(
        vault: vault,
        ownership: own,
        grantToServer: (record) async {
          grantCalls++;
          expect(record.purchaseToken, 'tok-1');
          return StarEconomy.initialRedStars + record.stars;
        },
        applyToAccount: (balance, stars) async {
          await prefs.setInt(StorageKeys.redStars, balance);
        },
      );
      expect(moved, _packStars);
      expect(grantCalls, 1);
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 5);
      expect(vault.records(), isEmpty);
      expect(vault.shouldAskTransfer(), isFalse);

      // 재호출해도 추가로 지급·차감하지 않는다.
      final again = await transferGuestStars(
        vault: vault,
        ownership: own,
        grantToServer: (_) async => 999,
        applyToAccount: (balance, stars) async {
          await prefs.setInt(StorageKeys.redStars, balance);
        },
      );
      expect(again, 0);
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 5);

      await own.releaseToGuest();
      expect(own.ownerUid, isNull);
      expect(prefs.getInt(StorageKeys.redStars), 5);
      expect(prefs.getString(StorageKeys.mathBestScores), _guestMath);
      expect(
        prefs.getInt(ProgressOwnership.backupKey(StorageKeys.redStars, 'A')),
        15,
      );
    });

    test('안 옮기면 게스트에 남고, 이후 로그인에 자동 합치기 없다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _guestMath});
      final own = ProgressOwnership(prefs);
      await _buyAsGuest(prefs, token: 'tok-decline');
      await own.adoptAccount('A', isReachable: () async => true);
      expect(prefs.getInt(StorageKeys.redStars), StarEconomy.initialRedStars);

      final vault = GuestIapVault(prefs);
      await vault.markTransferAsked();
      expect(vault.shouldAskTransfer(), isFalse);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 15);
      expect(vault.records(), isNotEmpty);

      await own.releaseToGuest();
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(
        prefs.getInt(ProgressOwnership.backupKey(StorageKeys.redStars, 'A')),
        StarEconomy.initialRedStars,
      );

      await own.adoptAccount('A', isReachable: () async => true);
      expect(vault.shouldAskTransfer(), isFalse);
      expect(prefs.getInt(StorageKeys.redStars), StarEconomy.initialRedStars);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 15);
      expect(vault.records(), isNotEmpty);
    });

    test('계정 A에서 B로 전환하면 A 백업은 유지되고 게스트 별은 합쳐지지 않는다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _guestMath});
      final own = ProgressOwnership(prefs);
      await _buyAsGuest(prefs, token: 'tok-switch');
      await own.adoptAccount('A', isReachable: () async => true);
      await GuestIapVault(prefs).markTransferAsked();
      await prefs.setString(StorageKeys.mathBestScores, _mathA);
      await prefs.setInt(StorageKeys.redStars, 20);

      await own.adoptAccount('B', isReachable: () async => true);
      expect(own.ownerUid, 'B');
      expect(prefs.getInt(StorageKeys.redStars), StarEconomy.initialRedStars);
      expect(prefs.containsKey(StorageKeys.mathBestScores), isFalse);
      expect(
        prefs.getInt(ProgressOwnership.backupKey(StorageKeys.redStars, 'A')),
        20,
      );
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')),
        _mathA,
      );
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 15);
      expect(GuestIapVault(prefs).shouldAskTransfer(), isFalse);

      await own.adoptAccount('A', isReachable: () async => true);
      expect(prefs.getInt(StorageKeys.redStars), 20);
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
      expect(own.redStarsInSlot(ProgressOwnership.guestSlot), 15);
    });

    test('같은 토큰 재전달은 두 번 지급되지 않는다', () async {
      final prefs = await _prefs();
      expect(await _buyAsGuest(prefs, token: 'tok-redeliver'), isTrue);
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(await _buyAsGuest(prefs, token: 'tok-redeliver'), isFalse);
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(GuestIapVault(prefs).records(), hasLength(1));
      expect(GuestIapVault(prefs).isTokenProcessed('tok-redeliver'), isTrue);
    });

    test('오프라인 로그인은 로컬 진도·별을 지우지 않는다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _guestMath});
      final own = ProgressOwnership(prefs);
      await _buyAsGuest(prefs, token: 'tok-offline');
      expect(
        () => own.adoptAccount('A', isReachable: () async => false),
        throwsA(isA<ProgressOfflineException>()),
      );
      expect(own.ownerUid, isNull);
      expect(prefs.getInt(StorageKeys.redStars), 15);
      expect(prefs.getString(StorageKeys.mathBestScores), _guestMath);
    });

    test('로그아웃 때 게스트 보관분이 없으면 별은 초기값이다', () async {
      // 한 번도 게스트로 쓰지 않은 기기: 로그인 전 진도 키가 없다.
      final prefs = await _prefs();
      final own = ProgressOwnership(prefs);
      await own.adoptAccount('A', isReachable: () async => true);
      await prefs.setInt(StorageKeys.redStars, 40);
      await prefs.setString(StorageKeys.mathBestScores, _mathA);

      await own.releaseToGuest();
      expect(own.ownerUid, isNull);
      expect(prefs.getInt(StorageKeys.redStars), StarEconomy.initialRedStars);
      expect(prefs.containsKey(StorageKeys.mathBestScores), isFalse);
      expect(
        prefs.getInt(ProgressOwnership.backupKey(StorageKeys.redStars, 'A')),
        40,
      );
    });
  });
}