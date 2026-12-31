import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 오프라인: 서버(users/{uid})를 읽을 수 없는 상태.
class _OfflineFirestore extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('오프라인 첫 실행 + 기기에 남은 로그인 계정 → 온보딩 없이 그 계정으로 계속', () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u9', displayName: '모르페우스', email: 'm@x.y'),
    );
    final repo = ProfileRepository(prefs);
    final ok = await repo.restoreFromCloudIfNeeded(
      auth: auth,
      firestore: _OfflineFirestore(),
    );
    expect(ok, isTrue);
    expect(repo.isSetupComplete, isTrue);
    // 구글 이름은 공개 닉네임으로 저장하지 않는다(닉네임이 없으면 '학습자'로 보인다).
    expect(prefs.getString(StorageKeys.customDisplayName), isNull);
    expect(prefs.getString(StorageKeys.googleUserId), 'u9');
  });

  test('오프라인 + 기기 닉네임이 있으면 그 닉네임 유지', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.customDisplayName: '내닉',
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = ProfileRepository(prefs);
    final ok = await repo.restoreFromCloudIfNeeded(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u8')),
      firestore: _OfflineFirestore(),
    );
    expect(ok, isTrue);
    expect(prefs.getString(StorageKeys.customDisplayName), '내닉');
  });

  test('오프라인 + 로그인 계정 없음 → 온보딩 필요', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = ProfileRepository(prefs);
    final ok = await repo.restoreFromCloudIfNeeded(
      auth: MockFirebaseAuth(),
      firestore: _OfflineFirestore(),
      authWait: const Duration(milliseconds: 50),
    );
    expect(ok, isFalse);
  });
}