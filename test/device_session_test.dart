import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:morpheusmath/core/services/device_session_service.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('DeviceIdentity', () {
    test('설치 ID를 한 번 만들고 같은 prefs에서는 재사용한다', () async {
      final prefs = await _prefs();
      final first = await DeviceIdentity.getOrCreate(prefs);
      final second = await DeviceIdentity.getOrCreate(prefs);
      expect(second, first);
      expect(
        first,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('서로 다른 설치는 서로 다른 ID를 만든다', () async {
      final firstPrefs = await _prefs();
      final first = await DeviceIdentity.getOrCreate(firstPrefs);
      final secondPrefs = await _prefs();
      final second = await DeviceIdentity.getOrCreate(secondPrefs);
      expect(second, isNot(first));
    });

    test('이용권 가드의 로그아웃·계정 전환에도 설치 ID가 유지된다', () async {
      final prefs = await _prefs();
      final id = await DeviceIdentity.getOrCreate(prefs);
      await AccountEntitlementGuard.bindTo(prefs, 'A');
      await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');
      await AccountEntitlementGuard.bindTo(prefs, 'B');
      expect(prefs.getString(StorageKeys.deviceInstallId), id);
      expect(
        AccountEntitlementGuard.keys,
        isNot(contains(StorageKeys.deviceInstallId)),
      );
    });
  });

  group('활성 기기 판정', () {
    const local = 'local-device';
    const uid = 'user-a';

    test('오프라인이나 읽기 실패는 무시한다', () {
      expect(
        decideDeviceSession(
          serverId: 'other',
          localId: local,
          claimPendingForUid: null,
          uid: uid,
          reachable: false,
        ),
        DeviceSessionDecision.ignore,
      );
    });

    test('서버 ID가 없으면 이 기기가 선점한다', () {
      expect(
        decideDeviceSession(
          serverId: null,
          localId: local,
          claimPendingForUid: null,
          uid: uid,
          reachable: true,
        ),
        DeviceSessionDecision.claim,
      );
    });

    test('서버와 로컬 ID가 같으면 정상이다', () {
      expect(
        decideDeviceSession(
          serverId: local,
          localId: local,
          claimPendingForUid: null,
          uid: uid,
          reachable: true,
        ),
        DeviceSessionDecision.ok,
      );
    });

    test('이 계정의 선점이 보류 중이면 쫓아내지 않고 재시도한다', () {
      expect(
        decideDeviceSession(
          serverId: 'other',
          localId: local,
          claimPendingForUid: uid,
          uid: uid,
          reachable: true,
        ),
        DeviceSessionDecision.retryClaim,
      );
    });

    test('선점 보류가 없는 불일치는 로그아웃 대상이다', () {
      expect(
        decideDeviceSession(
          serverId: 'other',
          localId: local,
          claimPendingForUid: null,
          uid: uid,
          reachable: true,
        ),
        DeviceSessionDecision.kick,
      );
    });

    test('A 선점 뒤 B가 선점하면 A는 kick이고 B는 ok다', () async {
      final prefs = await _prefs();
      final firestore = FakeFirebaseFirestore();
      final user = MockUser(uid: uid, email: 'user@example.com');
      final service = CloudSyncService(
        prefs: prefs,
        gamification: GamificationRepository(prefs),
        scores: TrainingScoreRepository(prefs),
        wordScores: WordScoreRepository(prefs),
        grammarScores: GrammarScoreRepository(prefs),
        firestoreOverride: firestore,
        userOverride: user,
      );
      addTearDown(service.dispose);

      await prefs.setString(StorageKeys.deviceInstallId, 'device-a');
      expect(await service.claimActiveDevice(), isTrue);
      await prefs.setString(StorageKeys.deviceInstallId, 'device-b');
      expect(await service.claimActiveDevice(), isTrue);

      await prefs.setString(StorageKeys.deviceInstallId, 'device-a');
      expect(await service.checkActiveDevice(), DeviceSessionDecision.kick);
      await prefs.setString(StorageKeys.deviceInstallId, 'device-b');
      expect(await service.checkActiveDevice(), DeviceSessionDecision.ok);
    });
  });

  group('로그아웃 시 기기 선점 해제', () {
    const uid = 'user-a';

    Future<(CloudSyncService, FakeFirebaseFirestore, SharedPreferences)>
    makeService(String localId, Map<String, Object> server) async {
      final prefs = await _prefs({StorageKeys.deviceInstallId: localId});
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc(uid).set(server);
      final service = CloudSyncService(
        prefs: prefs,
        gamification: GamificationRepository(prefs),
        scores: TrainingScoreRepository(prefs),
        wordScores: WordScoreRepository(prefs),
        grammarScores: GrammarScoreRepository(prefs),
        firestoreOverride: firestore,
        userOverride: MockUser(uid: uid, email: 'user@example.com'),
      );
      addTearDown(service.dispose);
      return (service, firestore, prefs);
    }

    test('이 설치가 선점 중이면 활성 기기 필드를 모두 지운다', () async {
      final (service, firestore, prefs) = await makeService('device-a', {
        'activeDeviceId': 'device-a',
        'activeDeviceAt': '2026-12-17T20:00:00.000',
        'activeDevicePlatform': 'android',
        'nickname': 'keep',
      });
      await prefs.setString(StorageKeys.deviceClaimPendingUid, uid);

      expect(await service.releaseActiveDeviceIfOwned(), isTrue);

      final data = (await firestore.collection('users').doc(uid).get()).data()!;
      expect(data.containsKey('activeDeviceId'), isFalse);
      expect(data.containsKey('activeDeviceAt'), isFalse);
      expect(data.containsKey('activeDevicePlatform'), isFalse);
      expect(data['nickname'], 'keep');
      expect(prefs.getString(StorageKeys.deviceClaimPendingUid), isNull);
      expect(prefs.getString(StorageKeys.deviceInstallId), 'device-a');
    });

    test('다른 기기가 선점 중이면 그 선점을 건드리지 않는다', () async {
      final (service, firestore, _) = await makeService('device-a', {
        'activeDeviceId': 'device-b',
        'activeDevicePlatform': 'android',
      });

      expect(await service.releaseActiveDeviceIfOwned(), isFalse);

      final data = (await firestore.collection('users').doc(uid).get()).data()!;
      expect(data['activeDeviceId'], 'device-b');
      expect(data['activeDevicePlatform'], 'android');
    });

    test('선점이 비워진 뒤 로그인 상태였던 다른 기기는 확인 때 스스로 선점한다', () async {
      final (service, firestore, prefs) = await makeService('device-b', {
        'activeDeviceId': 'device-b',
      });
      expect(await service.releaseActiveDeviceIfOwned(), isTrue);

      await prefs.setString(StorageKeys.deviceInstallId, 'device-a');
      expect(await service.checkActiveDevice(), DeviceSessionDecision.ok);
      final data = (await firestore.collection('users').doc(uid).get()).data()!;
      expect(data['activeDeviceId'], 'device-a');
    });

    test('해제 뒤 새 기기가 로그인하면 선점하고 이전 기기는 kick이다', () async {
      final (service, firestore, prefs) = await makeService('device-a', {
        'activeDeviceId': 'device-a',
      });
      expect(await service.releaseActiveDeviceIfOwned(), isTrue);

      await prefs.setString(StorageKeys.deviceInstallId, 'device-c');
      expect(await service.claimActiveDevice(), isTrue);
      expect(await service.checkActiveDevice(), DeviceSessionDecision.ok);
      await prefs.setString(StorageKeys.deviceInstallId, 'device-a');
      expect(await service.checkActiveDevice(), DeviceSessionDecision.kick);
      final data = (await firestore.collection('users').doc(uid).get()).data()!;
      expect(data['activeDeviceId'], 'device-c');
    });
  });
}
